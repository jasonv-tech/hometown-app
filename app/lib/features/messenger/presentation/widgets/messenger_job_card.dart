import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/location/location_service.dart';
import 'package:hometown_workforce/core/maps/maps_api.dart';
import 'package:hometown_workforce/core/theme/app_colors.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/avatar_tile.dart';
import 'package:hometown_workforce/core/widgets/skeleton_loader.dart';
import 'package:hometown_workforce/features/jobs/presentation/job_status_pill.dart';

/// Stands in for a value the job doesn't have yet (an unpriced or unscheduled
/// lead), keeping the row in place instead of dropping it.
const _blank = '—';

/// A rich conversation card tied to a job — built to match Jason's mockup
/// exactly: customer name + job name at the top with a status pill, then
/// LABELED rows for the data a contractor needs to reference at a glance
/// (Estimated Price, Start Time, Last Message), plus a colored status rail down
/// the left edge. Jason: "no one will care if each job card is big. What they
/// desperately need is to easily reference all the main data points." So this
/// is intentionally a big, label-and-value card, not a compact chat row.
class MessengerJobCard extends StatelessWidget {
  const MessengerJobCard({
    required this.customerName,
    required this.job,
    required this.preview,
    required this.time,
    required this.unread,
    required this.lastMessageMine,
    required this.onTap,
    this.onLongPress,
    this.isSms = false,
    this.isAiActive = false,
    this.pinned = false,
    this.jobCount = 1,
    super.key,
  });

  final String customerName;
  final Job job;
  final String preview;
  final String time;
  final bool unread;
  final bool lastMessageMine;
  final bool isSms;
  final bool isAiActive;
  final bool pinned;

  /// How many active jobs this customer has on the thread. When >1 the card
  /// shows the soonest one (passed in `job`) plus a small "N jobs" chip so the
  /// contractor knows there's more inside, without cluttering the inbox.
  final int jobCount;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  /// The accent color for the status rail + status pill, matched to the job
  /// stage (green = scheduled/won, amber = estimate sent, blue = awaiting, etc).
  Color _statusColor(BuildContext context) {
    final portal = context.portal;
    return switch (job.status) {
      JobStatus.pending => context.colors.onSurface.withValues(alpha: 0.4),
      JobStatus.scheduled => AppColors.success,
      JobStatus.inProgress => portal.accent,
      JobStatus.completed => AppColors.success,
      JobStatus.estimated => AppColors.warning,
      JobStatus.cancelled => context.colors.onSurface.withValues(alpha: 0.4),
    };
  }

  /// A job with a time on the books is a real appointment: tint it green so it
  /// reads apart from the still-being-worked-out ones at a glance. Blended over
  /// the surface so it holds up in both light and dark.
  Color _cardColor(BuildContext context) {
    final base = context.colors.surfaceContainerHigh;
    final booked =
        job.scheduledAt != null &&
        job.status != JobStatus.cancelled &&
        job.status != JobStatus.completed;

    return booked
        ? Color.alphaBlend(AppColors.success.withValues(alpha: 0.10), base)
        : base;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final railColor = _statusColor(context);
    final price = Fmt.priceRange(job.priceMin, job.priceMax);
    final start = job.scheduledAt;
    final muted = colors.onSurface.withValues(alpha: 0.6);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Sp.s6),
      child: Material(
        color: _cardColor(context),
        borderRadius: BorderRadius.circular(Rd.large + 2),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Colored status rail down the left edge (mockup detail).
                Container(width: 5, color: railColor),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Sp.s14,
                      Sp.s14,
                      Sp.s14,
                      Sp.s12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header — avatar + (customer name / job name) + status.
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AvatarTile(label: customerName, size: 40),
                            const SizedBox(width: Sp.s12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    customerName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.textStyles.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 1),
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          job.serviceTitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: context.textStyles.bodyMedium
                                              ?.copyWith(color: muted),
                                        ),
                                      ),
                                      if (jobCount > 1) ...[
                                        const SizedBox(width: Sp.s6),
                                        _JobCountChip(count: jobCount),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: Sp.s8),
                            JobStatusPill(job.status),
                          ],
                        ),
                        const SizedBox(height: Sp.s12),
                        // Labeled data rows (the heart of Jason's mockup). A job
                        // still being worked out keeps its rows with a dash, so
                        // every card reads the same and it's obvious what's
                        // still missing rather than the row vanishing.
                        _DataRow(
                          label: context.l10n.jobCardEstimatedPrice,
                          valueWidget: Text(
                            price ?? _blank,
                            style: context.textStyles.titleSmall?.copyWith(
                              color: price != null ? AppColors.success : muted,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        // Travel time from where the contractor is now to the
                        // job (Jason's ask: know the drive before the start
                        // time). Only mounts the async lookup when there's an
                        // address; a dash keeps the row aligned otherwise.
                        if (job.address?.trim().isNotEmpty ?? false)
                          _TravelTimeRow(address: job.address!.trim())
                        else
                          _DataRow(
                            label: context.l10n.jobCardTravelTime,
                            value: _blank,
                            valueColor: muted,
                          ),
                        _DataRow(
                          label: context.l10n.jobCardStartTime,
                          value: start != null
                              ? Fmt.dayMonthTime(start)
                              : _blank,
                          valueColor: start != null
                              ? context.portal.accentStrong
                              : muted,
                          valueWeight: FontWeight.w700,
                        ),
                        const SizedBox(height: Sp.s8),
                        Divider(
                          height: 1,
                          color: colors.outline.withValues(alpha: 0.18),
                        ),
                        const SizedBox(height: Sp.s8),
                        // Last message block (label + preview + time).
                        Text(
                          context.l10n.jobCardLastMessage,
                          style: context.textStyles.labelSmall?.copyWith(
                            color: muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: Sp.s2),
                        Row(
                          children: [
                            if (lastMessageMine) ...[
                              Icon(
                                AppIcons.readChecks,
                                size: 14,
                                color: colors.onSurface.withValues(alpha: 0.45),
                              ),
                              const SizedBox(width: Sp.s4),
                            ],
                            Expanded(
                              child: Text(
                                preview,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textStyles.bodyMedium?.copyWith(
                                  color: colors.onSurface.withValues(
                                    alpha: unread ? 0.95 : 0.7,
                                  ),
                                  fontWeight: unread
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(width: Sp.s8),
                            Text(
                              time,
                              style: context.textStyles.labelSmall?.copyWith(
                                color: unread ? context.portal.accent : muted,
                                fontWeight: unread ? FontWeight.w700 : null,
                              ),
                            ),
                            if (unread) ...[
                              const SizedBox(width: Sp.s8),
                              Container(
                                width: 9,
                                height: 9,
                                decoration: BoxDecoration(
                                  color: context.portal.accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                        // Channel hint (AI replying / SMS) — quiet footer line.
                        if (isAiActive || isSms) ...[
                          const SizedBox(height: Sp.s8),
                          Row(
                            children: [
                              Icon(
                                isAiActive
                                    ? AppIcons.sparkleFill
                                    : AppIcons.messages,
                                size: 12,
                                color: isAiActive
                                    ? context.portal.accent
                                    : muted,
                              ),
                              const SizedBox(width: Sp.s4),
                              Text(
                                isAiActive
                                    ? context.l10n.threadAiActive
                                    : 'SMS',
                                style: context.textStyles.labelSmall?.copyWith(
                                  color: isAiActive
                                      ? context.portal.accent
                                      : muted,
                                  fontWeight: isAiActive
                                      ? FontWeight.w600
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The "Travel Time" data row: distance + minutes from where the contractor is
/// right now to the job address. Reuses the same cached geocode/directions
/// providers the job detail uses, so a repeated address across the inbox costs
/// one lookup. Falls back to a dash while resolving, without location
/// permission, or when Maps has no route — the row never breaks the card.
class _TravelTimeRow extends ConsumerWidget {
  const _TravelTimeRow({required this.address});

  final String address;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = context.l10n.jobCardTravelTime;
    final muted = context.colors.onSurface.withValues(alpha: 0.6);

    final geo = ref.watch(geocodeProvider(address));
    final place = geo.asData?.value;
    final grantedAsync = ref.watch(locationGrantedProvider);
    final granted = grantedAsync.asData?.value ?? true;
    final origin = ref.watch(deviceOriginProvider);

    // Resolve the route once we have both endpoints.
    AsyncValue<RouteDirections>? dir;
    if (place != null && origin.asData?.value != null) {
      dir = ref.watch(
        directionsProvider(
          DirectionsQuery(
            origin: origin.asData!.value!,
            destination: LatLng(place.lat, place.lng),
          ),
        ),
      );
    }
    final route = dir?.asData?.value;

    // 1) Ready → the drive time.
    if (route?.distanceMeters != null && route?.durationSeconds != null) {
      return _DataRow(
        label: label,
        value:
            '${Fmt.driveDistanceMiles(route!.distanceMeters!)}'
            ' · ${Fmt.driveMinutes(route.durationSeconds!)}',
        valueColor: context.portal.accentStrong,
        valueWeight: FontWeight.w700,
      );
    }

    // 2) Location is off (settled) → offer to turn it on, not a dead dash.
    if (grantedAsync.hasValue && !granted && place != null) {
      return _DataRow(
        label: label,
        valueWidget: GestureDetector(
          onTap: () =>
              unawaited(ref.read(locationServiceProvider).openSettings()),
          child: Text(
            context.l10n.jobCardLocationOff,
            style: context.textStyles.bodySmall?.copyWith(
              color: context.portal.accentStrong,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      );
    }

    // 3) Still working (address, origin, or route in flight) → a shimmer, so a
    // slow lookup reads as "loading", never a dash that looks broken.
    final loading =
        granted &&
        (geo.isLoading ||
            origin.isLoading ||
            (dir?.isLoading ?? (place != null && !origin.hasValue)));
    if (loading) {
      return _DataRow(
        label: label,
        valueWidget: Skeletonized(
          enabled: true,
          child: Text(
            '00 mi · 00 min',
            style: context.textStyles.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }

    // 4) Permission is on but we still have no fix (GPS was cold, or indoors
    // when the app first looked). The job detail screen has always offered a
    // way out of this; the card just showed a dash, which is what "the travel
    // time stopped working" looked like from the outside. Offer the retry here
    // too rather than leaving a dead end.
    if (granted && origin.hasValue && origin.asData?.value == null) {
      return _DataRow(
        label: label,
        valueWidget: GestureDetector(
          onTap: () => unawaited(resolveDeviceOrigin(ref)),
          child: Text(
            context.l10n.driveShowTime,
            style: context.textStyles.bodySmall?.copyWith(
              color: context.portal.accentStrong,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      );
    }

    // 5) Settled with no route (unroutable address) → a plain dash.
    return _DataRow(
      label: label,
      value: _blank,
      valueColor: muted,
      valueWeight: FontWeight.w700,
    );
  }
}

/// A single "Label .......... Value" row from the mockup — label muted on the
/// left, value bold on the right, baseline-aligned.
class _DataRow extends StatelessWidget {
  const _DataRow({
    required this.label,
    this.value,
    this.valueWidget,
    this.valueColor,
    this.valueWeight,
  });

  final String label;
  final String? value;
  final Widget? valueWidget;
  final Color? valueColor;
  final FontWeight? valueWeight;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.onSurface.withValues(alpha: 0.6);
    return Padding(
      padding: const EdgeInsets.only(bottom: Sp.s6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: context.textStyles.bodySmall?.copyWith(color: muted),
          ),
          const SizedBox(width: Sp.s12),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child:
                  valueWidget ??
                  Text(
                    value ?? '',
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.titleSmall?.copyWith(
                      color: valueColor ?? context.colors.onSurface,
                      fontWeight: valueWeight ?? FontWeight.w700,
                    ),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small "N jobs" pill shown on a thread card when the customer has more than
/// one active appointment — a clear cue there's more inside without crowding
/// the inbox.
class _JobCountChip extends StatelessWidget {
  const _JobCountChip({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Sp.s8, vertical: 2),
      decoration: BoxDecoration(
        color: portal.accentStrong.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(Rd.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AppIcons.job, size: 11, color: portal.accentStrong),
          const SizedBox(width: 3),
          Text(
            context.l10n.jobCardJobsCount(count),
            style: context.textStyles.labelSmall?.copyWith(
              color: portal.accentStrong,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
