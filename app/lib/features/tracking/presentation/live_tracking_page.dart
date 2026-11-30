import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/location/location_service.dart';
import 'package:hometown_workforce/core/maps/live_map.dart';
import 'package:hometown_workforce/core/maps/maps_api.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/utils/contact_actions.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/features/tracking/data/tracking_api.dart';

/// The Uber-style live tracking screen.
/// - [asContractor] = true: streams this device's GPS and pushes it so the
///   customer can watch; shows a Stop button.
/// - [asContractor] = false: polls the pro's position and renders the live
///   map (pro → destination) with an ETA badge.
class LiveTrackingPage extends ConsumerStatefulWidget {
  const LiveTrackingPage({
    required this.appointmentId,
    this.asContractor = false,
    super.key,
  });

  final String appointmentId;
  final bool asContractor;

  @override
  ConsumerState<LiveTrackingPage> createState() => _LiveTrackingPageState();
}

class _LiveTrackingPageState extends ConsumerState<LiveTrackingPage> {
  final _location = LocationService();
  StreamSubscription<Position>? _gpsSub;
  Timer? _poll;
  TrackingState? _state;
  // Consecutive polls that found no shared position. After a handful the
  // customer view stops implying "any second now" and says the pro hasn't
  // started sharing yet (polling continues, so it self-recovers).
  int _misses = 0;
  bool _sharing = false;
  // Set synchronously the moment a start is requested, so the first-frame
  // auto-start and a manual button tap can't both kick off a second GPS stream
  // across the permission await.
  bool _startRequested = false;
  int? _lastEta;
  // The pro's own last GPS fix, used so the map shows *something* immediately
  // even before the server round-trips the shared position back. Null means
  // "no fix yet" and drives the loading state.
  Position? _myFix;

  // The decoded driving route (pro → destination) drawn on the interactive map.
  // Re-fetched as the origin moves enough to matter; empty falls back to a
  // straight line so the line never disappears.
  List<LatLng> _route = const [];
  // The origin we last fetched a route for, so we don't spam Directions on
  // every 6s poll when the pro has barely moved.
  LatLng? _routeFrom;
  bool _fetchingRoute = false;

  // True from the instant "Start route" is tapped until the first GPS fix
  // renders the live map — drives the in-button spinner + a distinct
  // "Connecting to your location…" state so the tap→map handoff is visible.
  bool _connecting = false;

  // Turn-by-turn maneuvers for the active route + the index of the step the pro
  // is currently driving toward. The guidance banner reads from these.
  List<NavigationStep> _steps = const [];
  int _stepIndex = 0;

  // The trip's destination, prefetched so the contractor sees a proper trip
  // preview (where they're going + how far) BEFORE tapping "Start route" —
  // Uber-style. Populated from the tracking show endpoint on load.
  TrackingState? _preview;

  @override
  void initState() {
    super.initState();
    if (widget.asContractor) {
      // Contractor lands on a trip PREVIEW (client/destination/ETA) and starts
      // sharing only when they tap "Start route" — no silent auto-start, so the
      // tap→share→map transition is intentional and visible.
      unawaited(_loadPreview());
    } else {
      _startPolling();
    }
  }

  /// Prefetch the destination so the pre-trip card can show where the pro is
  /// headed and the straight-line distance, before any GPS sharing begins.
  Future<void> _loadPreview() async {
    final s = await ref.read(trackingApiProvider).show(widget.appointmentId);
    if (mounted) setState(() => _preview = s);
  }

  @override
  void dispose() {
    unawaited(_gpsSub?.cancel());
    _poll?.cancel();
    super.dispose();
  }

  // --- Contractor: stream GPS → push ---------------------------------------
  Future<void> _startSharing() async {
    // Guard against double-start: the screen auto-starts sharing on first frame
    // AND shows a manual "Share" button, so both could fire across the
    // permission await. Without a synchronous flag, the second call would
    // overwrite _gpsSub and leak the first subscription (and its foreground
    // service). Set the flag before any await.
    if (_startRequested) return;
    _startRequested = true;
    // Show the connecting state immediately so the tap registers on-screen
    // (in-button spinner + "Connecting…") before the permission/GPS gap.
    if (mounted) setState(() => _connecting = true);
    // Capture l10n before the async gap so the foreground-service notification
    // copy is ready without touching context after awaiting.
    final l10n = context.l10n;
    final notification = TripNotification(
      title: l10n.trackNotificationTitle,
      text: l10n.trackNotificationText,
      channelName: l10n.trackNotificationChannel,
    );
    final ok = await _location.ensurePermission();
    // The permission dialog is a long async gap; the user may have navigated
    // away (disposing this State) before it resolved.
    if (!mounted) {
      _startRequested = false;
      _connecting = false;
      return;
    }
    if (!ok) {
      // Allow a retry (e.g. user enables location and taps the button again).
      _startRequested = false;
      setState(() => _connecting = false);
      AppSnackBar.show(context, l10n.trackLocationDenied, isError: true);
      return;
    }
    setState(() => _sharing = true);
    // Now that we're sharing, poll the server so the pro's own map gets the
    // route to the customer + the live ETA (mirrors the customer view).
    _startPolling();
    // Push an immediate fix so the server has a position right away (the route
    // + ETA need it) instead of waiting for the stream's first
    // distance-filtered update, which never fires while the device is still.
    unawaited(_location.current().then((pos) {
      if (pos != null) unawaited(_pushPosition(pos));
    }));
    _gpsSub = _location.watch(notification: notification).listen(
      (pos) => unawaited(_pushPosition(pos)),
      onError: (Object e) {
        // A stream error (location services toggled off mid-trip, plugin error)
        // would otherwise silently freeze the map. Reset so the pro can retry.
        Log.w('tracking gps stream error: $e');
        if (mounted) {
          setState(() {
            _sharing = false;
            _connecting = false;
          });
          _startRequested = false;
          AppSnackBar.show(context, l10n.trackLocationDenied, isError: true);
        }
      },
    );
  }

  /// Remember our own fix (so the map paints immediately) and push it to the
  /// server (so the customer sees us move and we get the live ETA back).
  Future<void> _pushPosition(Position pos) async {
    // An in-flight current()/stream callback can resolve after the pro tapped
    // Stop/Arrived; don't push a stale en_route position that re-opens tracking.
    if (!_sharing) return;
    if (mounted) {
      setState(() {
        _myFix = pos;
        // First fix has landed — leave the "connecting" state; the live map
        // now has a position to render.
        _connecting = false;
        _advanceStep(pos);
      });
    }
    final res = await ref.read(trackingApiProvider).push(
          widget.appointmentId,
          lat: pos.latitude,
          lng: pos.longitude,
          heading: pos.heading,
          speedMps: pos.speed,
        );
    if (mounted) setState(() => _lastEta = res.etaSeconds);
  }

  /// Advance the turn-by-turn step the pro is driving toward: when their fix is
  /// within ~30 m of the current step's end point, move to the next maneuver.
  /// Called inside setState, so it only mutates _stepIndex.
  void _advanceStep(Position pos) {
    if (_steps.isEmpty || _stepIndex >= _steps.length) return;
    final end = _steps[_stepIndex].end;
    if (end == null) return;
    final d = _metersBetween(pos.latitude, pos.longitude, end.latitude, end.longitude);
    if (d <= 30 && _stepIndex < _steps.length - 1) _stepIndex++;
  }

  /// Great-circle distance in meters (Haversine) — for step advancement.
  double _metersBetween(double lat1, double lng1, double lat2, double lng2) {
    const r = 6371000.0;
    final dLat = (lat2 - lat1) * (3.141592653589793 / 180);
    final dLng = (lng2 - lng1) * (3.141592653589793 / 180);
    final a = (math.sin(dLat / 2) * math.sin(dLat / 2)) +
        math.cos(lat1 * (3.141592653589793 / 180)) *
            math.cos(lat2 * (3.141592653589793 / 180)) *
            (math.sin(dLng / 2) * math.sin(dLng / 2));
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  Future<void> _stopSharing({bool arrived = false}) async {
    // Flip sharing off first so any in-flight _pushPosition (from the immediate
    // current() fix or a stream tick) short-circuits instead of POSTing a stale
    // en_route position that would re-open tracking server-side.
    _sharing = false;
    await _gpsSub?.cancel();
    _gpsSub = null;
    // The contractor's own poll keeps hitting show() every 6s; stop it too.
    // dispose() also cancels it, but on a deep-link entry maybePop() below is a
    // no-op and the screen stays mounted, so it would otherwise poll forever.
    _poll?.cancel();
    _poll = null;
    if (arrived) {
      final pos = await _location.current();
      if (pos != null) {
        await ref.read(trackingApiProvider).push(
              widget.appointmentId,
              lat: pos.latitude,
              lng: pos.longitude,
              status: 'arrived',
            );
      }
    }
    await ref.read(trackingApiProvider).stop(widget.appointmentId);
    _startRequested = false;
    if (mounted) {
      // _sharing was already set false synchronously above; rebuild to reflect
      // it, then leave the screen (no-op if there's nothing to pop).
      setState(() {});
      unawaited(Navigator.of(context).maybePop());
    }
  }

  // --- Customer: poll the pro's position -----------------------------------
  void _startPolling() {
    if (_poll != null) return; // never stack two pollers
    unawaited(_fetch());
    _poll = Timer.periodic(const Duration(seconds: 6), (_) => unawaited(_fetch()));
  }

  Future<void> _fetch() async {
    final s = await ref.read(trackingApiProvider).show(widget.appointmentId);
    if (mounted) {
      setState(() {
        _state = s;
        _misses = s == null ? _misses + 1 : 0;
      });
    }
    if (s != null) unawaited(_maybeFetchRoute(s));
  }

  /// Fetch the real driving route (pro → destination) to draw on the map, but
  /// only when there's a destination and the origin has moved enough since the
  /// last fetch (≈ a city block) — so we don't hit Directions on every poll.
  Future<void> _maybeFetchRoute(TrackingState s) async {
    if (s.destLat == null || s.destLng == null) return;
    if (s.lat == 0 && s.lng == 0) return;
    final from = LatLng(s.lat, s.lng);
    if (_fetchingRoute) return;
    final last = _routeFrom;
    final moved = last == null ||
        (from.latitude - last.latitude).abs() > 0.0008 ||
        (from.longitude - last.longitude).abs() > 0.0008;
    if (!moved && _route.isNotEmpty) return;
    _fetchingRoute = true;
    final dir = await ref.read(mapsApiProvider).directions(
          fromLat: s.lat,
          fromLng: s.lng,
          toLat: s.destLat!,
          toLng: s.destLng!,
        );
    _fetchingRoute = false;
    if (!mounted) return;
    if (dir.points.isNotEmpty) {
      setState(() {
        _route = dir.points;
        _routeFrom = from;
        // Adopt the fresh maneuver list and restart guidance from the top; the
        // pro's next fixes advance _stepIndex from here.
        _steps = dir.steps;
        _stepIndex = 0;
      });
    }
  }

  /// The turn-by-turn step the pro is currently driving toward (or null when
  /// there's no route guidance yet). Drives the guidance banner.
  NavigationStep? get _currentStep =>
      (_steps.isNotEmpty && _stepIndex < _steps.length) ? _steps[_stepIndex] : null;

  /// Build the interactive Uber-style map for a given live [state]. Shared by
  /// both the pro and customer views: an animated pro marker (rotated to the
  /// heading), the destination pin, the real driving route, plus pan / zoom /
  /// rotate gestures and a recenter button. [origin] overrides the pro position
  /// (the pro view falls back to its own GPS fix before the server echoes it).
  Widget _liveMap(TrackingState? state, {LatLng? origin, bool asContractor = false}) {
    final s = state;
    final hasServer = s != null && !(s.lat == 0 && s.lng == 0);
    final from = origin ??
        (hasServer ? LatLng(s.lat, s.lng) : null);
    if (from == null) {
      // The contractor is waiting for THEIR OWN first GPS fix (not the pro),
      // so show the right copy for each side.
      final waitMsg = asContractor
          ? context.l10n.trackConnectingLocation
          : context.l10n.trackWaitingForPro;
      return ColoredBox(
        color: context.colors.surfaceContainerHighest,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: Sp.s12),
              BodyText.s(waitMsg, muted: true),
            ],
          ),
        ),
      );
    }

    final dest = (s?.destLat != null && s?.destLng != null)
        ? LatLng(s!.destLat!, s.destLng!)
        : null;

    return LiveMap(
      points: [
        MapPoint(
          id: 'pro',
          position: from,
          hue: LiveMap.tealHue,
          heading: s?.heading,
          flat: s?.heading != null,
          title: context.l10n.trackProSharing,
        ),
        if (dest != null)
          MapPoint(
            id: 'dest',
            position: dest,
            hue: LiveMap.inkHue,
            title: s?.destAddress,
          ),
      ],
      route: _route,
      // First-person navigation mode is for the driver (the contractor); the
      // camera follows their position + heading like Uber's driving view.
      canNavigate: asContractor,
      navigationTarget: asContractor ? from : null,
      navigationHeading: s?.heading ?? _myFix?.heading,
      onRecenter: () {
        if (s != null) unawaited(_maybeFetchRoute(s));
      },
    );
  }

  String _eta(int? seconds) {
    if (seconds == null) return '';
    final min = (seconds / 60).round();
    if (min <= 0) return context.l10n.trackArrivingNow;
    return context.l10n.trackEtaMinutes(min);
  }

  /// Hand off to the device's Google Maps app for full turn-by-turn navigation
  /// (live voice guidance + rerouting) to the job destination. A complement to
  /// the in-app guidance for pros who want native navigation while driving.
  Future<void> _openInMaps() async {
    final s = _state ?? _preview;
    final lat = s?.destLat;
    final lng = s?.destLng;
    if (lat == null || lng == null) return;
    await ContactActions.navigate(lat: lat, lng: lng);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.trackTitle),
        // Always offer a way out — when opened via deep link there's no
        // implicit back entry, so provide an explicit close.
        leading: IconButton(
          icon: const Icon(AppIcons.close),
          tooltip: l10n.trackClose,
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.go(AppRoutes.dash.path);
            }
          },
        ),
      ),
      body: SafeArea(
        top: false,
        child: widget.asContractor ? _contractorView(l10n) : _customerView(l10n),
      ),
    );
  }

  // ---- Contractor UI ----
  Widget _contractorView(AppLocalizations l10n) {
    // Cross-fade between the pre-trip preview and the live navigation view so
    // the "Start route" tap reads as a premium hand-off, not a hard cut.
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: child,
      ),
      child: _sharing
          ? _contractorLive(l10n, key: const ValueKey('live'))
          : _tripPreview(l10n, key: const ValueKey('preview')),
    );
  }

  /// Uber-style PRE-TRIP card: who/where the pro is going + how far, with a
  /// single "Start route" CTA. Shown before any GPS sharing begins.
  Widget _tripPreview(AppLocalizations l10n, {Key? key}) {
    final dest = _preview;
    final destAddress = dest?.destAddress;
    return Padding(
      key: key,
      padding: const EdgeInsets.all(Sp.s24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(AppIcons.navigation, size: 52, color: context.portal.accent),
          const SizedBox(height: Sp.s16),
          TitleText.m(l10n.trackShareLocation, align: TextAlign.center),
          const SizedBox(height: Sp.s8),
          BodyText.m(
            l10n.trackProStartHint,
            align: TextAlign.center,
            muted: true,
          ),
          if (destAddress != null) ...[
            const SizedBox(height: Sp.s20),
            Container(
              padding: const EdgeInsets.all(Sp.s16),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(Rd.large),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(AppIcons.mapPin, size: 18, color: context.portal.accent),
                  const SizedBox(width: Sp.s10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LabelText.s(l10n.trackDestinationLabel, uppercase: true),
                        const SizedBox(height: Sp.s2),
                        BodyText.m(destAddress),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: Sp.s24),
          FilledButton.icon(
            icon: _connecting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(AppIcons.navigation),
            label: Text(_connecting ? l10n.trackConnecting : l10n.trackStartRoute),
            onPressed: _connecting ? null : () => unawaited(_startSharing()),
          ),
        ],
      ),
    );
  }

  /// The live navigation view (map + guidance banner + sheet) once sharing.
  Widget _contractorLive(AppLocalizations l10n, {Key? key}) {
    final s = _state;
    final eta = s?.etaSeconds ?? _lastEta;
    final myFix = _myFix;
    return Column(
      key: key,
      children: [
        Expanded(
          child: Stack(
            children: [
              _liveMap(
                s,
                asContractor: true,
                // Before the server echoes our shared position, draw our own GPS
                // fix so the pro's map is live immediately.
                origin:
                    myFix != null ? LatLng(myFix.latitude, myFix.longitude) : null,
              ),
              // Turn-by-turn guidance banner (Uber-style), top of the map.
              Positioned(
                top: Sp.s12,
                left: Sp.s12,
                right: Sp.s12,
                child: _GuidanceBanner(step: _currentStep),
              ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(Sp.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  // A live "sharing" pulse so the pro knows it's active.
                  _SharingDot(color: context.portal.accent),
                  const SizedBox(width: Sp.s10),
                  Expanded(child: TitleText.s(l10n.trackProSharing)),
                  if (eta != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Sp.s12,
                        vertical: Sp.s6,
                      ),
                      decoration: BoxDecoration(
                        color: context.portal.accentSoft,
                        borderRadius: BorderRadius.circular(Rd.pill),
                      ),
                      child: BodyText.m(
                        _eta(eta),
                        color: context.portal.accentStrong,
                      ),
                    ),
                ],
              ),
              if (s?.destAddress != null) ...[
                const SizedBox(height: Sp.s10),
                LabelText.s(l10n.trackDestinationLabel, uppercase: true),
                const SizedBox(height: Sp.s4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      AppIcons.mapPin,
                      size: 16,
                      color: context.colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: Sp.s6),
                    Expanded(
                      child: BodyText.s(s!.destAddress!, muted: true),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: Sp.s8),
              BodyText.s(l10n.trackProSharingHint, muted: true),
              const SizedBox(height: Sp.s16),
              // Hand off to Google Maps for full turn-by-turn voice navigation
              // to the job — for pros who prefer native navigation while driving.
              if ((s?.destLat ?? _preview?.destLat) != null)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(AppIcons.navigation, size: 18),
                    label: Text(l10n.trackOpenInMaps),
                    onPressed: () => unawaited(_openInMaps()),
                  ),
                ),
              const SizedBox(height: Sp.s8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  icon: const Icon(AppIcons.check),
                  label: Text(l10n.trackArrived),
                  onPressed: () => unawaited(_stopSharing(arrived: true)),
                ),
              ),
              const SizedBox(height: Sp.s8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => unawaited(_stopSharing()),
                  child: Text(l10n.trackStopSharing),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---- Customer UI ----
  Widget _customerView(AppLocalizations l10n) {
    final s = _state;
    if (s == null) {
      final notSharing = _misses >= 5;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(Sp.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: notSharing
                ? [
                    Icon(
                      AppIcons.mapPin,
                      size: 52,
                      color: context.colors.onSurfaceVariant,
                    ),
                    const SizedBox(height: Sp.s16),
                    BodyText.m(l10n.trackNotSharingYet, align: TextAlign.center),
                    const SizedBox(height: Sp.s16),
                    FilledButton(
                      onPressed: () {
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        } else {
                          context.go(AppRoutes.dash.path);
                        }
                      },
                      child: Text(l10n.trackGoBack),
                    ),
                  ]
                : [
                    const CircularProgressIndicator(),
                    const SizedBox(height: Sp.s16),
                    BodyText.m(l10n.trackWaitingForPro, align: TextAlign.center),
                  ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              _liveMap(s),
              // Mirror the pro's turn-by-turn guidance so the customer sees the
              // same "next turn" context as the pro approaches.
              if (!s.isArrived)
                Positioned(
                  top: Sp.s12,
                  left: Sp.s12,
                  right: Sp.s12,
                  child: _GuidanceBanner(step: _currentStep),
                ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(Sp.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(AppIcons.mapPin, color: context.portal.accent),
                  const SizedBox(width: Sp.s10),
                  Expanded(
                    child: TitleText.s(
                      s.isArrived
                          ? l10n.trackArrived
                          : l10n.trackEnRouteCustomer,
                    ),
                  ),
                  if (!s.isArrived && s.etaSeconds != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Sp.s12,
                        vertical: Sp.s6,
                      ),
                      decoration: BoxDecoration(
                        color: context.portal.accentSoft,
                        borderRadius: BorderRadius.circular(Rd.pill),
                      ),
                      child: BodyText.m(
                        _eta(s.etaSeconds),
                        color: context.portal.accentStrong,
                      ),
                    ),
                ],
              ),
              if (s.destAddress != null) ...[
                const SizedBox(height: Sp.s8),
                BodyText.s(s.destAddress!, muted: true),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The Uber-style turn-by-turn guidance banner: a maneuver arrow + the next
/// instruction + how far until that turn ("In 200 m · Turn right onto Av. …").
/// Hidden (zero-size) when there's no current step, so it appears only once a
/// route with maneuvers is available — and animates in/out smoothly.
class _GuidanceBanner extends StatelessWidget {
  const _GuidanceBanner({required this.step});

  final NavigationStep? step;

  IconData _iconFor(String? maneuver) {
    final m = maneuver ?? '';
    if (m.contains('left')) return AppIcons.turnLeft;
    if (m.contains('right')) return AppIcons.turnRight;
    if (m.contains('roundabout') || m.contains('rotary')) {
      return AppIcons.roundabout;
    }
    if (m.contains('merge')) return AppIcons.merge;
    if (m.contains('arrive') || m == 'destination') {
      return AppIcons.destinationFlag;
    }
    return AppIcons.straight;
  }

  String _distanceLabel(int meters) {
    if (meters >= 1000) return '${(meters / 1000).toStringAsFixed(1)} km';
    return '$meters m';
  }

  @override
  Widget build(BuildContext context) {
    final s = step;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (child, anim) => SizeTransition(
        sizeFactor: anim,
        axisAlignment: -1,
        child: FadeTransition(opacity: anim, child: child),
      ),
      child: (s == null || s.instruction.isEmpty)
          ? const SizedBox.shrink()
          : Container(
              key: ValueKey('${s.maneuver}|${s.instruction}'),
              padding: const EdgeInsets.symmetric(
                horizontal: Sp.s14,
                vertical: Sp.s12,
              ),
              decoration: BoxDecoration(
                color: context.portal.accent,
                borderRadius: BorderRadius.circular(Rd.large),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(_iconFor(s.maneuver),
                      color: context.portal.onAccent, size: 28),
                  const SizedBox(width: Sp.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.l10n.trackInDistance(
                              _distanceLabel(s.distanceMeters)),
                          style: context.textStyles.labelMedium?.copyWith(
                            color: context.portal.onAccent.withValues(alpha: 0.85),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          s.instruction,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.textStyles.titleSmall?.copyWith(
                            color: context.portal.onAccent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// A small pulsing dot that signals live location is actively being shared.
class _SharingDot extends StatefulWidget {
  const _SharingDot({required this.color});

  final Color color;

  @override
  State<_SharingDot> createState() => _SharingDotState();
}

class _SharingDotState extends State<_SharingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.35, end: 1).animate(_c),
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: widget.color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
