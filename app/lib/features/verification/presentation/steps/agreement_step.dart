import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/features/verification/presentation/steps/verification_draft.dart';

/// Step 4: terms-of-service and 10DLC SMS consent checkboxes. Both are required
/// before the wizard enables submit.
class AgreementStep extends StatefulWidget {
  const AgreementStep({required this.draft, super.key});

  final VerificationDraft draft;

  @override
  State<AgreementStep> createState() => _AgreementStepState();
}

class _AgreementStepState extends State<AgreementStep> {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = widget.draft;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: Sp.s8),
      children: [
        TitleText.m(l10n.verifyStep4Title),
        const SizedBox(height: Sp.s20),
        _Consent(
          label: l10n.verifyAgreeTerms,
          value: draft.agreedTerms,
          onChanged: (v) {
            setState(() => draft.agreedTerms = v);
            draft.notify();
          },
        ),
        const SizedBox(height: Sp.s12),
        _Consent(
          label: l10n.verifyAgree10dlc,
          value: draft.agreed10dlc,
          onChanged: (v) {
            setState(() => draft.agreed10dlc = v);
            draft.notify();
          },
        ),
      ],
    );
  }
}

class _Consent extends StatelessWidget {
  const _Consent({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(Rd.large),
      child: Container(
        padding: const EdgeInsets.all(Sp.s12),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(Rd.large),
          border: Border.all(color: context.colors.outline),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: value,
              onChanged: (v) => onChanged(v ?? false),
            ),
            const SizedBox(width: Sp.s8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: Sp.s12),
                child: BodyText.m(label),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
