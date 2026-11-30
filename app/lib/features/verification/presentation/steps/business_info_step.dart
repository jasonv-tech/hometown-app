import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/app_text_field.dart';
import 'package:hometown_workforce/features/verification/presentation/steps/verification_draft.dart';

/// Step 1: business name, optional EIN, service-area ZIP, and a radius slider.
class BusinessInfoStep extends StatefulWidget {
  const BusinessInfoStep({required this.draft, super.key});

  final VerificationDraft draft;

  @override
  State<BusinessInfoStep> createState() => _BusinessInfoStepState();
}

class _BusinessInfoStepState extends State<BusinessInfoStep> {
  late final TextEditingController _name = TextEditingController(
    text: widget.draft.businessName,
  );
  late final TextEditingController _ein = TextEditingController(
    text: widget.draft.ein,
  );
  late final TextEditingController _zip = TextEditingController(
    text: widget.draft.serviceAreaZip,
  );

  @override
  void initState() {
    super.initState();
    _name.addListener(() => widget.draft.businessName = _name.text);
    _ein.addListener(() => widget.draft.ein = _ein.text);
    _zip.addListener(() => widget.draft.serviceAreaZip = _zip.text);
  }

  @override
  void dispose() {
    _name.dispose();
    _ein.dispose();
    _zip.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = widget.draft;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: Sp.s8),
      children: [
        TitleText.m(l10n.verifyStep1Title),
        const SizedBox(height: Sp.s20),
        AppTextField(
          label: l10n.verifyBusinessName,
          controller: _name,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: Sp.s16),
        AppTextField(
          label: l10n.verifyEin,
          controller: _ein,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: Sp.s16),
        AppTextField(
          label: l10n.verifyZip,
          controller: _zip,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: Sp.s24),
        Row(
          children: [
            Expanded(child: LabelText.s(l10n.verifyRadius, uppercase: true)),
            BodyText.m(
              l10n.verifyRadiusMiles(draft.serviceRadiusMi),
              color: context.portal.accent,
            ),
          ],
        ),
        Slider(
          value: draft.serviceRadiusMi.toDouble(),
          min: 5,
          max: 100,
          divisions: 19,
          label: l10n.verifyRadiusMiles(draft.serviceRadiusMi),
          onChanged: (v) {
            setState(() => draft.serviceRadiusMi = v.round());
            draft.notify();
          },
        ),
      ],
    );
  }
}
