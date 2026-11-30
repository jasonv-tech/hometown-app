import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/config/app_links.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/services/review_prompt.dart';
import 'package:hometown_workforce/core/widgets/app_form_sheet.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/app_text_field.dart';
import 'package:hometown_workforce/features/social/data/social_repository.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

/// Bottom-sheet form to publish a completed job to the feed. Pick a completed
/// job, before/after photos, a caption, and the price/audience visibility,
/// then publish through the social repository (Drift + multipart upload).
class NewPostSheet extends ConsumerStatefulWidget {
  const NewPostSheet({super.key});

  /// Presents the sheet. Returns `true` if a post was published.
  static Future<bool?> show(BuildContext context) => AppFormSheet.show<bool>(
    context,
    title: context.l10n.postNewTitle,
    child: const NewPostSheet(),
  );

  @override
  ConsumerState<NewPostSheet> createState() => _NewPostSheetState();
}

class _NewPostSheetState extends ConsumerState<NewPostSheet> {
  final _caption = TextEditingController();
  final _picker = ImagePicker();

  final List<String> _beforePaths = [];
  final List<String> _afterPaths = [];
  String? _videoPath;
  bool _processingVideo = false;
  // No price on a job-less photo post; keep ranged so nothing exact ever leaks.
  final PriceVisibility _priceVisibility = PriceVisibility.ranged;
  PostAudience _audience = PostAudience.local;
  bool _saving = false;
  String? _lastError; // temp debug: show the raw upload failure on screen

  /// Whether this sheet is still open to hear how the upload went.
  final _waiting = ValueNotifier<bool>(true);

  @override
  void dispose() {
    _waiting.value = false;
    _caption.dispose();
    super.dispose();
  }

  Future<void> _pickPhotos({required bool before}) async {
    final picked = await _picker.pickMultiImage();
    if (picked.isEmpty) return;
    setState(() {
      final target = before ? _beforePaths : _afterPaths;
      target.addAll(picked.map((x) => x.path));
    });
  }

  /// Pick a video (max 1 min). No on-device compression — the server re-encodes
  /// to 720p. We only reject clips bigger than the upload ceiling, with a clear
  /// message (never a silent "request failed").
  Future<void> _pickVideo() async {
    final picked = await _picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(minutes: 1),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _processingVideo = true;
      _lastError = null;
    });
    const maxUploadMb = 200;
    try {
      final file = File(picked.path);
      if (!file.existsSync()) {
        setState(() {
          _videoPath = null;
          _processingVideo = false;
          _lastError = context.l10n.postVideoCompressFailed;
        });
        return;
      }
      final sizeMb = file.lengthSync() / (1024 * 1024);
      if (sizeMb > maxUploadMb) {
        setState(() {
          _videoPath = null;
          _processingVideo = false;
          _lastError = context.l10n.postVideoTooLargeMb(sizeMb.round());
        });
        return;
      }
      setState(() {
        _videoPath = picked.path;
        _processingVideo = false;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _videoPath = null;
        _processingVideo = false;
        _lastError = context.l10n.postVideoCompressFailed;
      });
    }
  }

  Future<void> _publish() async {
    if (_saving) return;
    setState(() => _saving = true);
    final result = await ref
        .read(socialRepositoryProvider)
        .createPost(
          caption: _caption.text.trim().isEmpty ? null : _caption.text.trim(),
          beforePaths: _beforePaths,
          afterPaths: _afterPaths,
          videoPath: _videoPath,
          priceVisibility: _priceVisibility,
          audience: _audience,
          stillWaiting: _waiting,
        );
    if (!mounted) return;
    result.fold(
      (_) {
        unawaited(HapticFeedback.mediumImpact());
        AppSnackBar.success(context, context.l10n.postPublished);
        unawaited(ReviewPrompt.maybeAsk());
        Navigator.of(context).pop(true);
      },
      (f) {
        setState(() {
          _saving = false;
          _lastError = f.localized(context.l10n);
        });
        AppSnackBar.show(context, f.localized(context.l10n), isError: true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    // A feed post is just photos + a caption — it must NOT require creating a
    // scheduled job (that pulled in service date, customer and address, which
    // don't belong on a public before/after and would leak the customer's home
    // address). Linking a job is OPTIONAL. Publishing only needs media.
    final hasMedia =
        _beforePaths.isNotEmpty || _afterPaths.isNotEmpty || _videoPath != null;
    final canPublish = hasMedia && !_saving && !_processingVideo;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Media first — it's the whole point of a before/after post.
        LabelText.s(l10n.postMediaSection, uppercase: true),
        const SizedBox(height: Sp.s10),
        _PhotoPickerRow(
          beforePaths: _beforePaths,
          afterPaths: _afterPaths,
          onPickBefore: () => _pickPhotos(before: true),
          onPickAfter: () => _pickPhotos(before: false),
          onRemoveBefore: (i) => setState(() => _beforePaths.removeAt(i)),
          onRemoveAfter: (i) => setState(() => _afterPaths.removeAt(i)),
        ),
        const SizedBox(height: Sp.s12),
        Divider(
          height: 1,
          thickness: 0.5,
          color: context.colors.outline.withValues(alpha: 0.4),
        ),
        const SizedBox(height: Sp.s12),
        _VideoPicker(
          videoPath: _videoPath,
          processing: _processingVideo,
          onPick: () => unawaited(_pickVideo()),
          onRemove: () => setState(() => _videoPath = null),
        ),
        const SizedBox(height: Sp.s24),
        AppTextField(
          label: l10n.postCaption,
          controller: _caption,
          hint: l10n.postCaptionHint,
          maxLines: 3,
        ),
        const SizedBox(height: Sp.s16),
        LabelText.s(l10n.postAudience, uppercase: true),
        const SizedBox(height: Sp.s6),
        SegmentedButton<PostAudience>(
          segments: [
            ButtonSegment(
              value: PostAudience.local,
              label: Text(l10n.postAudienceLocal),
            ),
            ButtonSegment(
              value: PostAudience.followers,
              label: Text(l10n.postAudienceFollowers),
            ),
            ButtonSegment(
              value: PostAudience.private,
              label: Text(l10n.postAudiencePrivate),
            ),
          ],
          selected: {_audience},
          showSelectedIcon: false,
          onSelectionChanged: (s) => setState(() => _audience = s.first),
        ),
        const SizedBox(height: Sp.s20),
        if (_lastError != null)
          Padding(
            padding: const EdgeInsets.only(bottom: Sp.s8),
            child: BodyText.s(_lastError!, color: context.colors.error),
          ),
        FilledButton(
          onPressed: canPublish ? _publish : null,
          child: Text(l10n.postPublish),
        ),
        const SizedBox(height: Sp.s10),
        Center(
          child: GestureDetector(
            onTap: () =>
                unawaited(launchUrl(Uri.parse(AppLinks.communityGuidelines))),
            child: BodyText.s(l10n.postGuidelinesNotice, muted: true),
          ),
        ),
      ],
    );
  }
}

class _PhotoPickerRow extends StatelessWidget {
  const _PhotoPickerRow({
    required this.beforePaths,
    required this.afterPaths,
    required this.onPickBefore,
    required this.onPickAfter,
    required this.onRemoveBefore,
    required this.onRemoveAfter,
  });

  final List<String> beforePaths;
  final List<String> afterPaths;
  final VoidCallback onPickBefore;
  final VoidCallback onPickAfter;
  final ValueChanged<int> onRemoveBefore;
  final ValueChanged<int> onRemoveAfter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PhotoSlot(
          label: l10n.feedBefore,
          paths: beforePaths,
          onAdd: onPickBefore,
          onRemove: onRemoveBefore,
        ),
        const SizedBox(height: Sp.s12),
        _PhotoSlot(
          label: l10n.feedAfter,
          paths: afterPaths,
          onAdd: onPickAfter,
          onRemove: onRemoveAfter,
        ),
      ],
    );
  }
}

/// A labelled photo strip: thumbnails of picked images (each removable) plus
/// an "add" tile. Replaces the old count-only button so the pro sees what
/// they're posting.
/// Optional video attachment for a post (max 1 min, compressed on device).
class _VideoPicker extends StatelessWidget {
  const _VideoPicker({
    required this.videoPath,
    required this.processing,
    required this.onPick,
    required this.onRemove,
  });

  final String? videoPath;
  final bool processing;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (processing) {
      return Row(
        children: [
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: Sp.s10),
          BodyText.s(l10n.postVideoProcessing, muted: true),
        ],
      );
    }
    if (videoPath != null) {
      return Row(
        children: [
          Icon(AppIcons.video, size: 20, color: context.portal.accent),
          const SizedBox(width: Sp.s8),
          Expanded(child: BodyText.m(l10n.postVideoReady)),
          IconButton(
            onPressed: onRemove,
            icon: const Icon(AppIcons.close, size: 18),
            tooltip: l10n.commonCancel,
          ),
        ],
      );
    }
    return OutlinedButton.icon(
      onPressed: onPick,
      icon: const Icon(AppIcons.video, size: 18),
      label: Text(l10n.postAddVideo),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: Sp.s12),
      ),
    );
  }
}

class _PhotoSlot extends StatelessWidget {
  const _PhotoSlot({
    required this.label,
    required this.paths,
    required this.onAdd,
    required this.onRemove,
  });

  final String label;
  final List<String> paths;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabelText.s(label, uppercase: true),
        const SizedBox(height: Sp.s6),
        SizedBox(
          height: 84,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (var i = 0; i < paths.length; i++)
                Padding(
                  padding: const EdgeInsets.only(right: Sp.s8),
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(Rd.medium),
                        child: Image.file(
                          File(paths[i]),
                          width: 84,
                          height: 84,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: () => onRemove(i),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              AppIcons.close,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              GestureDetector(
                onTap: onAdd,
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: context.colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(Rd.medium),
                    border: Border.all(
                      color: context.colors.outline.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Icon(AppIcons.camera, color: context.portal.accent),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
