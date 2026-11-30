import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/status_pill.dart';

/// Renders an [EstimateStatus] as a localized, color-toned [StatusPill].
class EstimateStatusPill extends StatelessWidget {
  const EstimateStatusPill(this.status, {super.key});

  final EstimateStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, tone) = switch (status) {
      EstimateStatus.draft => (l10n.estimateStatusDraft, PillTone.neutral),
      EstimateStatus.sent => (l10n.estimateStatusSent, PillTone.accent),
      EstimateStatus.accepted => (
        l10n.estimateStatusAccepted,
        PillTone.success,
      ),
      EstimateStatus.expired => (l10n.estimateStatusExpired, PillTone.danger),
    };
    return StatusPill(label, tone: tone);
  }
}
