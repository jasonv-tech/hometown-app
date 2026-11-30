import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';

/// A point to render on the [LiveMap]: where it is, how to draw it, and an
/// optional heading (degrees, 0 = north) so a moving marker can rotate like a
/// car icon in Uber.
class MapPoint {
  const MapPoint({
    required this.id,
    required this.position,
    required this.hue,
    this.heading,
    this.title,
    this.flat = false,
    this.anchor = const Offset(0.5, 1),
  });

  final String id;
  final LatLng position;

  /// Marker tint, as a [BitmapDescriptor] hue (0–360). Use the helpers on
  /// [LiveMap] (e.g. [LiveMap.tealHue]) for brand colors.
  final double hue;

  /// Bearing in degrees; rotates the marker (for the moving pro). Null = upright.
  final double? heading;
  final String? title;

  /// Lay the marker flat on the map (rotates with the map) — used for the
  /// directional pro marker so its heading reads correctly.
  final bool flat;
  final Offset anchor;
}

/// The Uber-style interactive map. A real [GoogleMap] (pan, pinch-zoom, rotate,
/// tilt) with brand markers, an optional driving-route polyline, zoom buttons
/// and a recenter / "my location" button. Replaces the old static-image map
/// everywhere in the app.
///
/// It is *controlled*: the parent passes the [points] and [route]; the map
/// keeps the camera framed on them (auto-follow) until the user pans, then
/// shows a recenter button to re-engage follow. This mirrors how Uber lets you
/// explore the map and tap to snap back to the trip.
class LiveMap extends StatefulWidget {
  const LiveMap({
    required this.points,
    super.key,
    this.route = const [],
    this.routeHue,
    this.showMyLocation = true,
    this.initialZoom = 14,
    this.padding = EdgeInsets.zero,
    this.onRecenter,
    this.navigationTarget,
    this.navigationHeading,
    this.canNavigate = false,
    this.interactive = true,
  });

  /// When false the map is a non-interactive thumbnail: all gestures are off
  /// (so it can live inside a horizontal PageView without stealing the swipe)
  /// and Android renders it in lite mode (a lightweight bitmap, not a heavy
  /// platform view) so many can be shown at once without lag.
  final bool interactive;

  /// The markers to show (e.g. the pro and the destination).
  final List<MapPoint> points;

  /// Polyline points for the driving route; empty draws no line.
  final List<LatLng> route;

  /// Route line color; defaults to the active portal accent.
  final Color? routeHue;

  /// Show the device's blue "you are here" dot + the OS location button.
  final bool showMyLocation;
  final double initialZoom;

  /// Inset the Google logo / controls above an overlapping bottom sheet.
  final EdgeInsets padding;

  /// Called when the user taps recenter (so the parent can also re-fetch).
  final VoidCallback? onRecenter;

  /// The point the first-person navigation camera follows (the driver's
  /// position). Required for the rotating "navigation mode" to work.
  final LatLng? navigationTarget;

  /// The driver's current bearing in degrees (GPS heading); the navigation
  /// camera rotates so this always points "up" — the classic Uber driving view.
  final double? navigationHeading;

  /// Whether to offer the "navigation mode" button (a first-person, tilted,
  /// rotating, zoomed-in follow camera). Only meaningful for the driver.
  final bool canNavigate;

  // Brand marker hues (BitmapDescriptor uses 0–360 HSV hue).
  static const double tealHue = 168; // contractor accent
  static const double inkHue = 240; // destination (dark/indigo)

  @override
  State<LiveMap> createState() => _LiveMapState();
}

class _LiveMapState extends State<LiveMap> {
  final Completer<GoogleMapController> _controller = Completer();

  /// True while the camera should track the markers; flips off when the user
  /// pans and back on when they tap recenter. Avoids fighting the gesture.
  bool _following = true;

  /// Guards programmatic camera moves from being mistaken for user pans (which
  /// would disengage follow on our own animation).
  bool _selfMove = false;

  /// First-person "navigation mode": the camera tilts, zooms in close, rotates
  /// to the driver's heading and follows them — the classic Uber driving view.
  /// Off by default (overview framing); the driver toggles it on.
  bool _navMode = false;

  @override
  void didUpdateWidget(LiveMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_navMode) {
      unawaited(_followDriver());
    } else if (_following) {
      unawaited(_frameToContent());
    }
  }

  /// Drive the first-person navigation camera: center on the driver, rotate to
  /// their heading (so the road ahead points up), tilt for a 3D perspective and
  /// zoom in close — re-applied on every position/heading update.
  Future<void> _followDriver() async {
    if (!_controller.isCompleted) return;
    final target = widget.navigationTarget;
    if (target == null) return;
    final c = await _controller.future;
    _selfMove = true;
    await c.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: target,
          zoom: 17.5,
          tilt: 60,
          bearing: widget.navigationHeading ?? 0,
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _selfMove = false;
  }

  Future<void> _toggleNavMode() async {
    final entering = !_navMode;
    setState(() {
      _navMode = entering;
      if (!entering) _following = true;
    });
    if (entering) {
      await _followDriver();
    } else {
      // Leaving nav mode: flatten the camera back to the overview framing.
      if (_controller.isCompleted) {
        final c = await _controller.future;
        _selfMove = true;
        await c.animateCamera(CameraUpdate.newCameraPosition(
          CameraPosition(
            target: widget.navigationTarget ??
                (widget.points.isNotEmpty
                    ? widget.points.first.position
                    : const LatLng(39.5, -98.35)),
            zoom: widget.initialZoom,
          ),
        ));
        await Future<void>.delayed(const Duration(milliseconds: 250));
        _selfMove = false;
      }
      await _frameToContent();
    }
  }

  Future<void> _frameToContent() async {
    if (!_controller.isCompleted) return;
    final c = await _controller.future;
    final all = [
      for (final p in widget.points) p.position,
      ...widget.route,
    ];
    if (all.isEmpty) return;
    _selfMove = true;
    if (all.length == 1) {
      await c.animateCamera(
        CameraUpdate.newLatLngZoom(all.first, widget.initialZoom),
      );
    } else {
      await c.animateCamera(
        CameraUpdate.newLatLngBounds(_boundsOf(all), 64),
      );
    }
    // Let the animation settle before re-arming pan detection.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    _selfMove = false;
  }

  LatLngBounds _boundsOf(List<LatLng> pts) {
    var minLat = pts.first.latitude;
    var maxLat = pts.first.latitude;
    var minLng = pts.first.longitude;
    var maxLng = pts.first.longitude;
    for (final p in pts) {
      minLat = p.latitude < minLat ? p.latitude : minLat;
      maxLat = p.latitude > maxLat ? p.latitude : maxLat;
      minLng = p.longitude < minLng ? p.longitude : minLng;
      maxLng = p.longitude > maxLng ? p.longitude : maxLng;
    }
    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  void _onCameraMoveStarted() {
    // A move the user started (not our own animateCamera) disengages follow so
    // they can freely explore the map — Uber-style.
    if (!_selfMove && _following) setState(() => _following = false);
  }

  Future<void> _recenter() async {
    setState(() => _following = true);
    widget.onRecenter?.call();
    await _frameToContent();
  }

  @override
  Widget build(BuildContext context) {
    final routeColor = widget.routeHue ?? context.portal.accent;
    final markers = {
      for (final p in widget.points)
        Marker(
          markerId: MarkerId(p.id),
          position: p.position,
          rotation: p.heading ?? 0,
          flat: p.flat,
          anchor: p.anchor,
          icon: BitmapDescriptor.defaultMarkerWithHue(p.hue),
          infoWindow:
              p.title == null ? InfoWindow.noText : InfoWindow(title: p.title),
        ),
    };
    final polylines = widget.route.length < 2
        ? <Polyline>{}
        : {
            Polyline(
              polylineId: const PolylineId('route'),
              points: widget.route,
              color: routeColor,
              width: 6,
              jointType: JointType.round,
            ),
          };

    final initial = widget.points.isNotEmpty
        ? widget.points.first.position
        : (widget.route.isNotEmpty
            ? widget.route.first
            : const LatLng(39.5, -98.35)); // US center fallback

    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition:
              CameraPosition(target: initial, zoom: widget.initialZoom),
          onMapCreated: (c) {
            if (!_controller.isCompleted) _controller.complete(c);
            unawaited(_frameToContent());
          },
          markers: markers,
          polylines: polylines,
          // Interactive map: full gesture set (zoom / scroll / rotate / tilt).
          // Thumbnail map (interactive:false): all gestures off so it never
          // fights a parent horizontal PageView, and Android lite mode keeps it
          // a cheap bitmap so a carousel of them stays smooth.
          zoomGesturesEnabled: widget.interactive,
          scrollGesturesEnabled: widget.interactive,
          rotateGesturesEnabled: widget.interactive,
          tiltGesturesEnabled: widget.interactive,
          liteModeEnabled: !widget.interactive,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
          myLocationEnabled: widget.showMyLocation && widget.interactive,
          padding: widget.padding,
          onCameraMoveStarted: _onCameraMoveStarted,
        ),
        // Recenter / "go to where I am" + zoom controls, bottom-right.
        // Hidden on a non-interactive thumbnail (nothing to control there).
        if (widget.interactive)
        Positioned(
          right: Sp.s12,
          bottom: Sp.s12 + widget.padding.bottom,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Navigation mode: rotating, tilted, follow-me driving camera.
              if (widget.canNavigate && widget.navigationTarget != null) ...[
                _MapButton(
                  icon: _navMode ? Icons.navigation : Icons.navigation_outlined,
                  active: _navMode,
                  onTap: () => unawaited(_toggleNavMode()),
                ),
                const SizedBox(height: Sp.s12),
              ],
              _MapButton(
                icon: Icons.add,
                onTap: () async {
                  final c = await _controller.future;
                  await c.animateCamera(CameraUpdate.zoomIn());
                },
              ),
              const SizedBox(height: Sp.s8),
              _MapButton(
                icon: Icons.remove,
                onTap: () async {
                  final c = await _controller.future;
                  await c.animateCamera(CameraUpdate.zoomOut());
                },
              ),
              const SizedBox(height: Sp.s12),
              _MapButton(
                icon: _following ? Icons.gps_fixed : Icons.gps_not_fixed,
                active: _following,
                onTap: () => unawaited(_recenter()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A circular floating control used for the map's recenter / zoom buttons.
class _MapButton extends StatelessWidget {
  const _MapButton({
    required this.icon,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final bg = active ? context.portal.accent : context.colors.surface;
    final fg = active ? context.portal.onAccent : context.colors.onSurface;
    return Material(
      color: bg,
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, size: 22, color: fg),
        ),
      ),
    );
  }
}
