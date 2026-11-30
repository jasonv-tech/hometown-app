import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/features/verification/presentation/steps/verification_draft.dart';
import 'package:image_picker/image_picker.dart';

/// Step 3 (optional): pick a few portfolio photos. The wizard allows skipping.
class PortfolioStep extends StatefulWidget {
  const PortfolioStep({required this.draft, super.key});

  final VerificationDraft draft;

  @override
  State<PortfolioStep> createState() => _PortfolioStepState();
}

class _PortfolioStepState extends State<PortfolioStep> {
  Future<void> _add() async {
    final images = await ImagePicker().pickMultiImage();
    if (images.isEmpty || !mounted) return;
    setState(() {
      widget.draft.portfolioPaths.addAll(images.map((x) => x.path));
    });
    widget.draft.notify();
  }

  void _remove(String path) {
    setState(() => widget.draft.portfolioPaths.remove(path));
    widget.draft.notify();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final paths = widget.draft.portfolioPaths;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: Sp.s8),
      children: [
        TitleText.m(l10n.verifyStep3Title),
        const SizedBox(height: Sp.s8),
        BodyText.m(l10n.verifyPortfolio, muted: true),
        const SizedBox(height: Sp.s20),
        Wrap(
          spacing: Sp.s8,
          runSpacing: Sp.s8,
          children: [
            for (final path in paths)
              _Thumb(path: path, onRemove: () => _remove(path)),
            _AddTile(onTap: _add),
          ],
        ),
      ],
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.path, required this.onRemove});

  final String path;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(Rd.medium),
          child: Image.file(
            File(path),
            width: 88,
            height: 88,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          top: 2,
          right: 2,
          child: GestureDetector(
            onTap: onRemove,
            child: const CircleAvatar(
              radius: 11,
              backgroundColor: Colors.black54,
              child: Icon(AppIcons.close, size: 12, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Rd.medium),
      child: Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(
          color: portal.accentSoft,
          borderRadius: BorderRadius.circular(Rd.medium),
        ),
        child: Icon(AppIcons.add, color: portal.accent),
      ),
    );
  }
}
