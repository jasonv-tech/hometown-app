import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/widgets/app_form_sheet.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/app_text_field.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/features/magic_links/data/magic_links_repository.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

/// Generates a magic link and shows copy/share controls. Opened from the
/// estimator's "Magic link" tab and from customer detail.
class MagicLinkSheet extends ConsumerStatefulWidget {
  const MagicLinkSheet({super.key, this.customerId});
  final int? customerId;

  static Future<void> show(BuildContext context, {int? customerId}) =>
      AppFormSheet.show<void>(
        context,
        title: context.l10n.magicLinkGenerate,
        child: MagicLinkSheet(customerId: customerId),
      );

  @override
  ConsumerState<MagicLinkSheet> createState() => _MagicLinkSheetState();
}

class _MagicLinkSheetState extends ConsumerState<MagicLinkSheet> {
  final _note = TextEditingController();
  bool _busy = false;
  String? _url;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    setState(() => _busy = true);
    final result = await ref
        .read(magicLinksRepositoryProvider)
        .generate(
          customerId: widget.customerId,
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
        );
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold(
      (link) => setState(() => _url = link.url),
      (f) => AppSnackBar.show(context, f.localized(context.l10n), isError: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_url != null) return _result(context, l10n, _url!);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BodyText.m(l10n.magicLinkTitle, muted: true),
        const SizedBox(height: Sp.s16),
        AppTextField(
          label: l10n.jobNotes,
          controller: _note,
          hint: l10n.magicLinkNoteHint,
          maxLines: 2,
        ),
        const SizedBox(height: Sp.s20),
        FilledButton(
          onPressed: _busy ? null : _generate,
          child: Text(
            _busy ? l10n.magicLinkGenerating : l10n.magicLinkGenerate,
          ),
        ),
      ],
    );
  }

  Widget _result(BuildContext context, AppLocalizations l10n, String url) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Scannable QR: hand the phone to the customer to scan in person.
          Center(
            child: Column(
              children: [
                LabelText.s(l10n.magicLinkScan, uppercase: true),
                const SizedBox(height: Sp.s10),
                Container(
                  padding: const EdgeInsets.all(Sp.s12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(Rd.medium),
                  ),
                  child: QrImageView(
                    data: url,
                    size: 168,
                    eyeStyle: QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: context.portal.accentStrong,
                    ),
                    dataModuleStyle: QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: context.portal.accentStrong,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Sp.s16),
          SectionCard(
            child: BodyText.s(url, maxLines: 2),
          ),
          const SizedBox(height: Sp.s16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    unawaited(Clipboard.setData(ClipboardData(text: url)));
                    AppSnackBar.success(context, l10n.magicLinkCopied);
                  },
                  icon: const Icon(AppIcons.attach, size: 18),
                  label: Text(l10n.magicLinkCopy),
                ),
              ),
              const SizedBox(width: Sp.s12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () =>
                      SharePlus.instance.share(ShareParams(text: url)),
                  icon: const Icon(AppIcons.share, size: 18),
                  label: Text(l10n.magicLinkShare),
                ),
              ),
            ],
          ),
        ],
      );
}
