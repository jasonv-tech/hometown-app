import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/app_text_field.dart';
import 'package:hometown_workforce/core/widgets/premium_gate.dart';
import 'package:hometown_workforce/features/ai_estimator/data/estimator_repository.dart';
import 'package:hometown_workforce/features/ai_estimator/domain/estimate_draft.dart';
import 'package:hometown_workforce/features/ai_estimator/presentation/estimate_draft_page.dart';
import 'package:hometown_workforce/features/magic_links/presentation/magic_link_sheet.dart';
import 'package:hometown_workforce/features/onboarding/data/onboarding_prefs.dart';
import 'package:image_picker/image_picker.dart';

/// S-01: create an estimate from a photo, a text description, or by sending a
/// magic link for the customer to upload photos.
class NewEstimatePage extends ConsumerStatefulWidget {
  const NewEstimatePage({super.key});

  @override
  ConsumerState<NewEstimatePage> createState() => _NewEstimatePageState();
}

class _NewEstimatePageState extends ConsumerState<NewEstimatePage>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 3, vsync: this);
  final _photos = <XFile>[];
  final _note = TextEditingController();
  final _describe = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _tabs.dispose();
    _note.dispose();
    _describe.dispose();
    super.dispose();
  }

  /// Add photos from the camera (shoot one or several live) or the gallery.
  /// Everything is downscaled to ~1600px / 80% quality at capture time, so
  /// uploads stay small and fast — full-res HDR shots (10MB+) used to fail.
  Future<void> _pickPhotos() async {
    final l10n = context.l10n;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(AppIcons.camera),
              title: Text(l10n.estimatorTakePhoto),
              onTap: () => Navigator.of(sheetCtx).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(AppIcons.attach),
              title: Text(l10n.estimatorFromGallery),
              onTap: () => Navigator.of(sheetCtx).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    final picker = ImagePicker();
    try {
      if (source == ImageSource.camera) {
        // Loop so the pro can shoot several angles of the same job in a row.
        final shot = await picker.pickImage(
          source: ImageSource.camera,
          maxWidth: 1600,
          maxHeight: 1600,
          imageQuality: 80,
        );
        if (shot != null) setState(() => _photos.add(shot));
      } else {
        final picked = await picker.pickMultiImage(
          maxWidth: 1600,
          maxHeight: 1600,
          imageQuality: 80,
        );
        if (picked.isNotEmpty) setState(() => _photos.addAll(picked));
      }
    } on Object catch (_) {
      if (mounted) AppSnackBar.show(context, l10n.errorGeneric, isError: true);
    }
  }

  Future<void> _analyzePhotos() async {
    if (_photos.isEmpty) {
      AppSnackBar.show(context, context.l10n.estimatorNoPhotos, isError: true);
      return;
    }
    setState(() => _busy = true);
    final result = await ref
        .read(estimatorRepositoryProvider)
        .analyze(
          photoPaths: _photos.map((x) => x.path).toList(),
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
          hourlyRate: ref.read(defaultHourlyRateProvider),
        );
    _handle(result);
  }

  Future<void> _analyzeText() async {
    final desc = _describe.text.trim();
    if (desc.isEmpty) return;
    setState(() => _busy = true);
    final result = await ref
        .read(estimatorRepositoryProvider)
        .analyzeText(
          description: desc,
          hourlyRate: ref.read(defaultHourlyRateProvider),
        );
    _handle(result);
  }

  /// The draft to tune and save; once saved, what was made takes this page's
  /// place, so back from it goes where the pro came from.
  Future<void> _review(EstimateDraft draft) async {
    final saved = await Navigator.of(context).push(
      MaterialPageRoute<EstimateSaved>(
        builder: (_) => EstimateDraftPage(draft: draft),
      ),
    );
    if (saved == null || !mounted) return;
    context.pushReplacement(
      saved.jobId != null
          ? '/job/${saved.jobId}'
          : '/estimate/${saved.estimateId}',
    );
  }

  void _handle(Result<EstimateDraft> result) {
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold(
      (draft) => unawaited(_review(draft)),
      (f) {
        // A premium wall (403) is not an error to dead-end on — send them to
        // the paywall so there's a way to unlock it, instead of a red "you
        // don't have access" toast.
        if (f is ForbiddenFailure) {
          unawaited(context.push('${AppRoutes.paywall.path}?intent=tier1'));
          return;
        }
        AppSnackBar.show(
          context,
          f is OfflineFailure
              ? context.l10n.errorOfflineEstimate
              : f.localized(context.l10n),
          isError: true,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.estimatorTitle),
        bottom: TabBar(
          controller: _tabs,
          tabs: [
            Tab(text: l10n.estimatorTabPhoto),
            Tab(text: l10n.estimatorTabText),
            Tab(text: l10n.estimatorTabLink),
          ],
        ),
      ),
      // Tier 1 (docs/05): the photo estimator is a Productivity feature. The
      // gate gives anon → "sign in", free contractor → "upgrade", in context,
      // instead of the bare paywall redirect the router used to do.
      body: SafeArea(
        top: false,
        child: PremiumGate(
          tier: GateTier.tier1,
          next: '/estimate/new',
          child: TabBarView(
            controller: _tabs,
            children: [
              _photoTab(l10n),
              _textTab(l10n),
              _linkTab(l10n),
            ],
          ),
        ),
      ),
    );
  }

  Widget _photoTab(AppLocalizations l10n) => ListView(
    padding: const EdgeInsets.all(Sp.s20),
    children: [
      OutlinedButton.icon(
        onPressed: _pickPhotos,
        icon: const Icon(AppIcons.camera),
        label: Text(l10n.estimatorAddPhotos),
      ),
      if (_photos.isNotEmpty) ...[
        const SizedBox(height: Sp.s14),
        Wrap(
          spacing: Sp.s8,
          runSpacing: Sp.s8,
          children: _photos
              .map(
                (x) => ClipRRect(
                  borderRadius: BorderRadius.circular(Rd.medium),
                  child: Image.file(
                    File(x.path),
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 80,
                      height: 80,
                      color: context.colors.surfaceContainerHighest,
                      child: const Icon(AppIcons.camera),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
      const SizedBox(height: Sp.s14),
      AppTextField(
        label: l10n.jobNotes,
        controller: _note,
        hint: l10n.estimatorNoteHint,
        maxLines: 3,
      ),
      const SizedBox(height: Sp.s20),
      FilledButton(
        onPressed: _busy ? null : _analyzePhotos,
        child: Text(_busy ? l10n.estimatorAnalyzing : l10n.estimatorAnalyze),
      ),
    ],
  );

  Widget _textTab(AppLocalizations l10n) => ListView(
    padding: const EdgeInsets.all(Sp.s20),
    children: [
      AppTextField(
        label: l10n.estimatorTabText,
        controller: _describe,
        hint: l10n.estimatorDescribeHint,
        maxLines: 5,
        autofocus: true,
      ),
      const SizedBox(height: Sp.s20),
      FilledButton(
        onPressed: _busy ? null : _analyzeText,
        child: Text(_busy ? l10n.estimatorAnalyzing : l10n.estimatorAnalyze),
      ),
    ],
  );

  Widget _linkTab(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.all(Sp.s20),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(AppIcons.magicLink, size: 40, color: context.portal.accent),
        const SizedBox(height: Sp.s16),
        BodyText.m(l10n.magicLinkTitle, align: TextAlign.center),
        const SizedBox(height: Sp.s20),
        FilledButton(
          onPressed: () => MagicLinkSheet.show(context),
          child: Text(l10n.magicLinkGenerate),
        ),
      ],
    ),
  );
}
