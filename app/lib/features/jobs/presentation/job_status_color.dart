import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/theme/app_colors.dart';

/// The single source of truth for a [JobStatus]'s accent color — used by the
/// calendar timeline rail, month/week dots and the legend so a status reads the
/// same everywhere. Kept in step with JobStatusPill; if the two drift, the same
/// job reads one colour on the calendar and another on its own card.
///
/// Jason's calendar legend is four colours and no more:
///   blue   - live work (booked, or happening right now)
///   grey   - done, or not yet real work
///   orange - a personal appointment (a BusySlot, not a JobStatus)
///   red    - unavailable (derived from the work windows, not from a job)
///
/// A cancelled job is red here for the lists that still show it, but the
/// calendar drops cancelled jobs entirely rather than letting them hold a slot.
Color jobStatusColor(JobStatus status) => switch (status) {
  // A lead with no time on it isn't work yet.
  JobStatus.pending || JobStatus.estimated => AppColors.inkMutedLight,
  // On the books or under way - one colour, because to the contractor both
  // mean "this is mine to do".
  JobStatus.scheduled || JobStatus.inProgress => AppColors.info,
  JobStatus.completed => AppColors.inkMutedLight,
  JobStatus.cancelled => AppColors.danger,
};

/// A personal (non-work) appointment on the calendar: the dentist, a kid's
/// game. Orange, so it never reads as a paying job.
const Color personalEventColor = AppColors.warning;

/// Time the contractor is not available: outside work hours, on vacation, or
/// blocked off by hand.
const Color unavailableColor = AppColors.danger;
