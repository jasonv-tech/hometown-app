import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/features/verification/presentation/steps/verification_draft.dart';
import 'package:image_picker/image_picker.dart';

/// Step 2: capture ID front, ID back, and a selfie with the camera. Each tile
/// shows a thumbnail once captured.
class IdentityStep extends StatefulWidget {
  const IdentityStep({required this.draft, super.key});

  final VerificationDraft draft;

  @override
  State<IdentityStep> createState() => _IdentityStepState();
}

class _IdentityStepState extends State<IdentityStep> {
  Future<void> _capture(void Function(String path) assign) async {
    // A raw iPhone capture is 3-6 MB, which is slow and expensive to send from
    // a job site. Resizing cuts that by roughly an order of magnitude. Bigger
    // than the app's usual 1600/80 on purpose: an admin has to read the small
    // print on an ID, so legibility wins over the last few hundred KB.
    final picked = await ImagePicker().pickImage(
      source: ImageSource.camera,
      maxWidth: 2000,
      maxHeight: 2000,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    setState(() => assign(picked.path));
    widget.draft.notify();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = widget.draft;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: Sp.s8),
      children: [
        TitleText.m(l10n.verifyStep2Title),
        const SizedBox(height: Sp.s20),
        _CaptureTile(
          label: l10n.verifyIdFront,
          path: draft.idFrontPath,
          onTap: () => _capture((p) => draft.idFrontPath = p),
        ),
        const SizedBox(height: Sp.s12),
        _CaptureTile(
          label: l10n.verifyIdBack,
          path: draft.idBackPath,
          onTap: () => _capture((p) => draft.idBackPath = p),
        ),
        const SizedBox(height: Sp.s12),
        _CaptureTile(
          label: l10n.verifySelfie,
          path: draft.selfiePath,
          onTap: () => _capture((p) => draft.selfiePath = p),
        ),
      ],
    );
  }
}

class _CaptureTile extends StatelessWidget {
  const _CaptureTile({
    required this.label,
    required this.path,
    required this.onTap,
  });

  final String label;
  final String? path;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Rd.large),
      child: Container(
        padding: const EdgeInsets.all(Sp.s12),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(Rd.large),
          border: Border.all(color: context.colors.outline),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(Rd.medium),
              child: SizedBox(
                width: 56,
                height: 56,
                child: path == null
                    ? ColoredBox(
                        color: portal.accentSoft,
                        child: Icon(AppIcons.camera, color: portal.accent),
                      )
                    : Image.file(File(path!), fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: Sp.s12),
            Expanded(child: TitleText.s(label)),
            Icon(
              path == null ? AppIcons.camera : AppIcons.check,
              size: IconSz.base,
              color: path == null
                  ? context.colors.onSurface.withValues(alpha: 0.4)
                  : portal.accent,
            ),
          ],
        ),
      ),
    );
  }
}
