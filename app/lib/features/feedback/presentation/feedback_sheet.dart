import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/features/feedback/data/feedback_repository.dart';
import 'package:image_picker/image_picker.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Bottom sheet to report a bug or send a suggestion, with an optional
/// screenshot. Opens from Settings; posts to the backend feedback queue.
class FeedbackSheet extends ConsumerStatefulWidget {
  const FeedbackSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        useSafeArea: true,
        isScrollControlled: true,
        builder: (_) => const FeedbackSheet(),
      );

  @override
  ConsumerState<FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends ConsumerState<FeedbackSheet> {
  final _message = TextEditingController();
  String _type = 'bug';
  String? _screenshotPath;
  bool _sending = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _pickScreenshot() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null && mounted) {
      setState(() => _screenshotPath = picked.path);
    }
  }

  Future<void> _submit() async {
    final message = _message.text.trim();
    if (message.isEmpty || _sending) return;

    setState(() => _sending = true);
    final version = await PackageInfo.fromPlatform()
        .then((i) => '${i.version}+${i.buildNumber}')
        .catchError((_) => '');

    final result = await ref.read(feedbackRepositoryProvider).submit(
          type: _type,
          message: message,
          screenshotPath: _screenshotPath,
          appVersion: version.isEmpty ? null : version,
        );
    if (!mounted) return;

    if (result.isSuccess) {
      Navigator.of(context).pop();
      AppSnackBar.success(context, context.l10n.feedbackSent);
    } else {
      setState(() => _sending = false);
      AppSnackBar.show(context, context.l10n.feedbackFailed, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Sp.s20,
        Sp.s4,
        Sp.s20,
        Sp.s20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TitleText.m(l10n.feedbackTitle),
          const SizedBox(height: Sp.s16),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'bug', label: Text(l10n.feedbackTypeBug)),
              ButtonSegment(
                value: 'suggestion',
                label: Text(l10n.feedbackTypeSuggestion),
              ),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: Sp.s12),
          TextField(
            controller: _message,
            minLines: 3,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: l10n.feedbackHint),
          ),
          const SizedBox(height: Sp.s12),
          OutlinedButton.icon(
            onPressed: _sending ? null : _pickScreenshot,
            icon: const Icon(AppIcons.image, size: 18),
            label: Text(
              _screenshotPath == null
                  ? l10n.feedbackAttach
                  : l10n.feedbackAttached,
            ),
          ),
          const SizedBox(height: Sp.s16),
          FilledButton(
            onPressed: _sending ? null : _submit,
            child: _sending
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.feedbackSend),
          ),
        ],
      ),
    );
  }
}
