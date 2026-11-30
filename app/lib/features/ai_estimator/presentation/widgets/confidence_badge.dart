import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/status_pill.dart';

/// A small badge conveying AI estimate confidence. High confidence shows
/// nothing (the number speaks for itself); medium/low warn the contractor.
class ConfidenceBadge extends StatelessWidget {
  const ConfidenceBadge(this.confidence, {super.key});

  final EstimateConfidence confidence;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (confidence) {
      EstimateConfidence.high => const SizedBox.shrink(),
      EstimateConfidence.medium => StatusPill(
        l10n.estimatorConfidenceMedium,
        tone: PillTone.accent,
        icon: AppIcons.sparkle,
      ),
      EstimateConfidence.low || EstimateConfidence.unsure => StatusPill(
        l10n.estimatorConfidenceLow,
        tone: PillTone.warning,
        icon: AppIcons.sparkle,
      ),
    };
  }
}
