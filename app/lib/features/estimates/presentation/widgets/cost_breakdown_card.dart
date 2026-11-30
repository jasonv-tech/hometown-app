import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/features/estimates/data/estimate_price.dart';

/// The labor + materials + markup breakdown shared by the estimate detail
/// screen and the AI estimator draft (S-02). Materials are itemized for the
/// contractor; the consumer-facing view shows only the total.
///
/// With [total] (a saved estimate) the headline is the exact amount the
/// client's PDF shows, in cents, and the engine's range sits under it while it
/// still differs. Without it (a draft) the headline is the engine's range.
class CostBreakdownCard extends StatelessWidget {
  const CostBreakdownCard({
    required this.laborTotal,
    required this.materialsTotal,
    required this.markupPct,
    this.priceMin,
    this.priceMax,
    this.total,
    this.onEditLabor,
    this.onEditMarkup,
    super.key,
  });

  final double laborTotal;
  final double materialsTotal;
  final double markupPct;
  final double? priceMin;
  final double? priceMax;
  final double? total;

  /// Set while the estimate can still change: shows a pencil on the line.
  final VoidCallback? onEditLabor;
  final VoidCallback? onEditMarkup;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final exact = total != null;
    String money(double v) => exact ? Fmt.moneyCents(v) : Fmt.money(v);
    final range = Fmt.priceRange(priceMin, priceMax);
    final showRange =
        exact && priceMin != null && priceMax != null && priceMin != priceMax;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Line(
            label: l10n.estimateLabor,
            value: money(laborTotal),
            onEdit: onEditLabor,
            editLabel: l10n.estimateEditLabor,
          ),
          _Line(label: l10n.estimateMaterials, value: money(materialsTotal)),
          _Line(
            label: '${l10n.estimateMarkup} (${(markupPct * 100).round()}%)',
            value: money(EstimateMath.markup(materialsTotal, markupPct)),
            onEdit: onEditMarkup,
            editLabel: l10n.estimateEditMarkup,
          ),
          if (exact || range != null) ...[
            const Divider(height: Sp.s24),
            // The amount is the headline output of the whole flow, so it gets
            // weight: a small caption over a large accent figure.
            LabelText.s(l10n.estimateRange, uppercase: true),
            const SizedBox(height: Sp.s2),
            DisplayText.s(
              exact ? Fmt.moneyCents(total!) : range!,
              color: context.portal.accentStrong,
            ),
            if (showRange) ...[
              const SizedBox(height: Sp.s4),
              BodyText.s(l10n.estimateMarketRange(range!), muted: true),
            ],
          ],
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.label,
    required this.value,
    this.onEdit,
    this.editLabel,
  });
  final String label;
  final String value;
  final VoidCallback? onEdit;
  final String? editLabel;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: onEdit == null ? Sp.s4 : 0),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: BodyText.m(label, muted: true)),
        const SizedBox(width: Sp.s8),
        Flexible(child: BodyText.m(value, maxLines: 1)),
        if (onEdit != null)
          IconButton(
            onPressed: onEdit,
            tooltip: editLabel,
            icon: const Icon(AppIcons.edit, size: 18),
            visualDensity: VisualDensity.compact,
          ),
      ],
    ),
  );
}
