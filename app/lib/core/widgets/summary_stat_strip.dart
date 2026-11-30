import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/widgets/kpi_ticker_card.dart';

/// One stat in a [SummaryStatStrip].
class SummaryStat {
  const SummaryStat({
    required this.label,
    required this.value,
    this.delta,
    this.deltaPositive = true,
    this.sparkline,
    this.tone,
  });

  final String label;
  final String value;
  final String? delta;
  final bool deltaPositive;
  final List<double>? sparkline;

  /// Optional accent for the value (e.g. danger for "overdue"); null = default.
  final Color? tone;
}

/// A horizontal strip of KPI tiles shown above a list, so even a sparse screen
/// reads as a rich dashboard instead of an empty page. Pure composition of the
/// existing [KpiTickerCard]. Lays the stats out in an even grid (2 per row on a
/// phone) so 2–4 stats always look balanced.
class SummaryStatStrip extends StatelessWidget {
  const SummaryStatStrip({required this.stats, super.key, this.perRow = 2});

  final List<SummaryStat> stats;
  final int perRow;

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) return const SizedBox.shrink();
    // Build rows of [perRow] tiles, each tile flexing to equal width.
    final rows = <Widget>[];
    for (var i = 0; i < stats.length; i += perRow) {
      final slice = stats.sublist(
        i,
        (i + perRow > stats.length) ? stats.length : i + perRow,
      );
      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: i + perRow < stats.length ? Sp.s10 : 0),
          // IntrinsicHeight gives `stretch` a bounded reference so the equal-
          // height tiles size to the tallest sibling instead of demanding an
          // unbounded height (which renders the whole strip invisible).
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = 0; j < slice.length; j++) ...[
                  if (j > 0) const SizedBox(width: Sp.s10),
                  Expanded(child: _tile(context, slice[j])),
                ],
                // Pad a short final row so tiles keep equal width.
                for (var k = slice.length; k < perRow; k++) ...[
                  const SizedBox(width: Sp.s10),
                  const Expanded(child: SizedBox.shrink()),
                ],
              ],
            ),
          ),
        ),
      );
    }
    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }

  Widget _tile(BuildContext context, SummaryStat s) {
    final card = KpiTickerCard(
      label: s.label,
      value: s.value,
      delta: s.delta,
      deltaPositive: s.deltaPositive,
      sparkline: s.sparkline,
    );
    if (s.tone == null) return card;
    // Tint the value by overlaying a DefaultTextStyle-free approach: wrap in a
    // Theme that recolors onSurface for this subtree only.
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: Theme.of(context).colorScheme.copyWith(onSurface: s.tone),
      ),
      child: card,
    );
  }
}
