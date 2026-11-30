import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/status_pill.dart';

/// Renders a [JobStatus] as a localized, color-toned [StatusPill]. One place
/// owns the status -> label + tone mapping so every list/detail agrees.
///
/// Tones track jobStatusColor deliberately: the same job must not read blue on
/// the calendar and amber on its own card. See that file for the legend.
class JobStatusPill extends StatelessWidget {
  const JobStatusPill(this.status, {super.key});

  final JobStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, tone) = switch (status) {
      JobStatus.pending => (l10n.statusPending, PillTone.neutral),
      JobStatus.estimated => (l10n.statusEstimated, PillTone.neutral),
      JobStatus.scheduled => (l10n.statusScheduled, PillTone.accent),
      JobStatus.inProgress => (l10n.statusInProgress, PillTone.accent),
      JobStatus.completed => (l10n.statusCompleted, PillTone.neutral),
      JobStatus.cancelled => (l10n.statusCancelled, PillTone.danger),
    };
    return StatusPill(label, tone: tone);
  }
}
