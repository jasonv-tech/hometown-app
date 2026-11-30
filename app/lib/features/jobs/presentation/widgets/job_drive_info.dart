import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/location/location_service.dart';
import 'package:hometown_workforce/core/maps/maps_api.dart';
import 'package:hometown_workforce/core/utils/contact_actions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';

/// How far and how long the drive to a job is, from where the contractor is
/// right now, with a one-tap hand-off to turn-by-turn navigation. It answers
/// "is this job worth the trip?" at a glance.
///
/// It knows nothing about live tracking — it just reads the same directions
/// proxy. The destination is resolved through [geocodeProvider], which the map
/// preview also uses, so the address is geocoded once for the whole screen.
/// Location is never requested on load: without permission it shows Navigate
/// plus an affordance to turn drive time on.
class JobDriveInfo extends ConsumerWidget {
  const JobDriveInfo({required this.address, super.key});

  final String address;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trimmed = address.trim();
    if (trimmed.isEmpty) return const SizedBox.shrink();

    return ref.watch(geocodeProvider(trimmed)).maybeWhen(
          data: (place) => place == null
              // Address didn't geocode: there's nothing to navigate to and the
              // map preview below already shows the raw address, so stay quiet.
              ? const SizedBox.shrink()
              : _DriveRow(destination: LatLng(place.lat, place.lng)),
          // While geocoding (or if it failed) the row simply isn't shown yet —
          // it appears once there's a real destination, no skeleton flicker.
          orElse: () => const SizedBox.shrink(),
        );
  }
}

class _DriveRow extends ConsumerWidget {
  const _DriveRow({required this.destination});

  final LatLng destination;

  Future<void> _enable(WidgetRef ref) async {
    final granted = await ref.read(locationServiceProvider).ensurePermission();
    if (granted) ref.invalidate(deviceOriginProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final origin = ref.watch(deviceOriginProvider);

    final left = origin.maybeWhen(
      data: (from) => from == null
          ? _Affordance(label: l10n.driveShowTime, onTap: () => _enable(ref))
          : _Metric(origin: from, destination: destination),
      orElse: () => const _MetricLoading(),
    );

    return SectionCard(
      padding: const EdgeInsets.symmetric(
        horizontal: Sp.s16,
        vertical: Sp.s12,
      ),
      child: Row(
        children: [
          Icon(AppIcons.navigation, size: 18, color: context.portal.accent),
          const SizedBox(width: Sp.s12),
          Expanded(child: left),
          _NavigateButton(destination: destination),
        ],
      ),
    );
  }
}

/// The distance·time line once we have both endpoints. An empty route (Maps
/// down, or no drivable path) leaves just Navigate rather than a broken metric.
class _Metric extends ConsumerWidget {
  const _Metric({required this.origin, required this.destination});

  final LatLng origin;
  final LatLng destination;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = DirectionsQuery(origin: origin, destination: destination);
    return ref.watch(directionsProvider(query)).maybeWhen(
          data: (route) {
            final meters = route.distanceMeters;
            final seconds = route.durationSeconds;
            if (meters == null || seconds == null) {
              return const SizedBox.shrink();
            }
            return BodyText.m(
              '${Fmt.driveDistanceMiles(meters)} · ${Fmt.driveMinutes(seconds)}',
            );
          },
          orElse: () => const _MetricLoading(),
        );
  }
}

class _MetricLoading extends StatelessWidget {
  const _MetricLoading();

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerLeft,
        child: SizedBox(
          height: 14,
          width: 14,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: context.colors.onSurfaceVariant,
          ),
        ),
      );
}

class _Affordance extends StatelessWidget {
  const _Affordance({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: BodyText.m(label, color: context.portal.accent),
      );
}

class _NavigateButton extends StatelessWidget {
  const _NavigateButton({required this.destination});

  final LatLng destination;

  @override
  Widget build(BuildContext context) {
    final accent = context.portal.accent;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(Rd.pill),
        onTap: () => unawaited(
          ContactActions.navigate(
            lat: destination.latitude,
            lng: destination.longitude,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Sp.s10,
            vertical: Sp.s6,
          ),
          child: BodyText.m(context.l10n.driveNavigate, color: accent),
        ),
      ),
    );
  }
}
