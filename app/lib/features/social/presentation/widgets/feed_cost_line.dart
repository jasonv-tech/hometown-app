import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// The cost line for a feed post, rendered per [PriceVisibility]:
/// public -> labor + materials + total; ranged -> a price band; hidden -> none.
class FeedCostLine extends StatelessWidget {
  const FeedCostLine({required this.post, super.key});

  final Post post;

  Map<String, dynamic>? _breakdown(String? json) {
    if (json == null || json.isEmpty) return null;
    final decoded = jsonDecode(json);
    return decoded is Map<String, dynamic> ? decoded : null;
  }

  @override
  Widget build(BuildContext context) {
    if (post.priceVisibility == PriceVisibility.hidden) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final data = _breakdown(post.priceBreakdownJson);

    if (post.priceVisibility == PriceVisibility.ranged) {
      final min = (data?['price_min'] as num?)?.toDouble();
      final max = (data?['price_max'] as num?)?.toDouble();
      final range = Fmt.priceRange(min, max);
      if (range == null) return const SizedBox.shrink();
      return _CostChip(label: range);
    }

    final labor = (data?['labor_total'] as num?)?.toDouble();
    final materials = (data?['materials_total'] as num?)?.toDouble();
    final total = (data?['total'] as num?)?.toDouble();
    if (labor == null && materials == null && total == null) {
      return const SizedBox.shrink();
    }
    return Container(
      padding: const EdgeInsets.all(Sp.s12),
      decoration: BoxDecoration(
        color: context.portal.accentSoft,
        borderRadius: BorderRadius.circular(Rd.medium),
      ),
      child: Column(
        children: [
          if (labor != null)
            _CostRow(label: l10n.feedCostLabor, value: Fmt.money(labor)),
          if (materials != null)
            _CostRow(
              label: l10n.feedCostMaterials,
              value: Fmt.money(materials),
            ),
          if (total != null)
            _CostRow(
              label: l10n.feedCostTotal,
              value: Fmt.money(total),
              emphasize: true,
            ),
        ],
      ),
    );
  }
}

class _CostRow extends StatelessWidget {
  const _CostRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Sp.s2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: emphasize
                ? TitleText.s(label, maxLines: 1)
                : BodyText.s(label, muted: true, maxLines: 1),
          ),
          const SizedBox(width: Sp.s8),
          if (emphasize) TitleText.s(value) else BodyText.s(value),
        ],
      ),
    );
  }
}

class _CostChip extends StatelessWidget {
  const _CostChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Sp.s12, vertical: Sp.s6),
      decoration: BoxDecoration(
        color: context.portal.accentSoft,
        borderRadius: BorderRadius.circular(Rd.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AppIcons.price, size: 14, color: context.portal.accentStrong),
          const SizedBox(width: Sp.s6),
          Flexible(
            child: TitleText.s(label,
                color: context.portal.accentStrong, maxLines: 1),
          ),
        ],
      ),
    );
  }
}
