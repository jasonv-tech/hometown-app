import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';

/// The same job, priced the two ways a customer actually decides between.
///
/// Jason, 19 Aug 2026: "the contractor could see a detailed description of the
/// job and price. Then the consumer would just see a price minus materials and
/// another with materials plus the 10% pick up mark up."
///
/// Two views of one calculation, not two quotes. Everything above this card is
/// the contractor's — hours, rate, itemized materials — and this is the part
/// they turn around and show. The gap between the two figures is exactly what
/// the customer is being charged for materials, which is why the note under
/// them says so out loud: the second number is not a different price for the
/// work, it is the same work plus a trip to the yard.
///
/// Only worth showing when there are materials. A drain unclog has nothing to
/// pick up, and offering to pick it up is one more number to read on a screen
/// where every number is a decision.
class CustomerPriceCard extends StatelessWidget {
  const CustomerPriceCard({
    required this.laborOnlyMin,
    required this.laborOnlyMax,
    required this.withMaterialsMin,
    required this.withMaterialsMax,
    required this.markupPct,
    super.key,
  });

  final double laborOnlyMin;
  final double laborOnlyMax;
  final double withMaterialsMin;
  final double withMaterialsMax;
  final double markupPct;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabelText.s(l10n.customerViewTitle, uppercase: true),
          const SizedBox(height: Sp.s12),
          _Option(
            label: l10n.customerViewLaborOnly,
            range: Fmt.priceRange(laborOnlyMin, laborOnlyMax),
          ),
          const SizedBox(height: Sp.s10),
          _Option(
            label: l10n.customerViewWithMaterials,
            range: Fmt.priceRange(withMaterialsMin, withMaterialsMax),
            emphasised: true,
          ),
          const SizedBox(height: Sp.s10),
          BodyText.s(
            l10n.customerViewPickupNote((markupPct * 100).round()),
            muted: true,
          ),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.range,
    this.emphasised = false,
  });

  final String label;
  final String? range;
  final bool emphasised;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: BodyText.m(label, muted: !emphasised)),
      const SizedBox(width: Sp.s8),
      // Not Expanded: a long range on a narrow phone should wrap the label,
      // not clip the number the whole card exists to show.
      Flexible(
        child: TitleText.s(
          range ?? '—',
          color: emphasised ? context.portal.accentStrong : null,
        ),
      ),
    ],
  );
}
