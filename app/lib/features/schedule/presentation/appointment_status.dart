import 'package:flutter/widgets.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/status_pill.dart';

/// Maps an appointment status wire string to its localized label + pill tone,
/// shared by the schedule list and detail screens.
StatusPill apptStatusPill(BuildContext context, String status) {
  final l10n = context.l10n;
  final (label, tone) = switch (status) {
    'enRoute' || 'en_route' || 'on_route' => (
      l10n.apptStatusEnRoute,
      PillTone.accent,
    ),
    'inProgress' || 'in_progress' => (
      l10n.apptStatusInProgress,
      PillTone.accent,
    ),
    'completed' => (l10n.apptStatusCompleted, PillTone.success),
    'cancelled' || 'canceled' => (l10n.apptStatusCancelled, PillTone.danger),
    _ => (l10n.apptStatusScheduled, PillTone.neutral),
  };
  return StatusPill(label, tone: tone);
}

/// Whether live tracking makes sense for this status: the pro is heading over
/// or already working. Accepts both the backend's `on_route` and the app's
/// legacy `en_route` spellings.
bool apptIsTrackable(String status) => const {
  'on_route',
  'en_route',
  'enRoute',
  'in_progress',
  'inProgress',
}.contains(status);
