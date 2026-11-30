import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/maps/live_map.dart';
import 'package:hometown_workforce/core/maps/maps_api.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:url_launcher/url_launcher.dart';

/// A rounded INTERACTIVE map for a location — a real Google Map you can pinch,
/// pan and zoom inline (no longer a flat image). Accepts coordinates or a
/// free-text [address] (geocoded on the fly). An "Open in Maps" chip launches
/// the device maps app for turn-by-turn directions.
class MapPreview extends ConsumerStatefulWidget {
  const MapPreview({
    super.key,
    this.lat,
    this.lng,
    this.address,
    this.height = 160,
    this.zoom = 15,
    this.label,
    this.interactive = true,
  });

  final double? lat;
  final double? lng;
  final String? address;
  final double height;
  final int zoom;
  final String? label;

  /// When false the map is a lightweight, gesture-free thumbnail (safe inside a
  /// horizontal carousel; cheap to show many at once). Tapping it still opens
  /// the device maps app.
  final bool interactive;

  @override
  ConsumerState<MapPreview> createState() => _MapPreviewState();
}

class _MapPreviewState extends ConsumerState<MapPreview> {
  double? _lat;
  double? _lng;
  bool _resolving = false;

  @override
  void initState() {
    super.initState();
    _lat = widget.lat;
    _lng = widget.lng;
    if (_lat == null && (widget.address?.trim().isNotEmpty ?? false)) {
      unawaited(_geocode());
    }
  }

  Future<void> _geocode() async {
    setState(() => _resolving = true);
    // Shared, kept-alive geocode so the drive-info row and this preview resolve
    // the same address with one proxy call instead of two.
    final place = await ref.read(geocodeProvider(widget.address!.trim()).future);
    if (!mounted) return;
    setState(() {
      _lat = place?.lat;
      _lng = place?.lng;
      _resolving = false;
    });
  }

  Future<void> _openExternal() async {
    if (_lat == null) return;
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$_lat,$_lng',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_resolving) {
      return _frame(
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    if (_lat == null || _lng == null) {
      return _frame(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(AppIcons.mapPin, color: context.colors.onSurfaceVariant),
              const SizedBox(height: Sp.s4),
              BodyText.s(
                widget.address ?? 'No location',
                muted: true,
              ),
            ],
          ),
        ),
      );
    }

    return _frame(
      child: Stack(
        fit: StackFit.expand,
        children: [
          LiveMap(
            points: [
              MapPoint(
                id: 'loc',
                position: LatLng(_lat!, _lng!),
                hue: LiveMap.tealHue,
                title: widget.label,
              ),
            ],
            initialZoom: widget.zoom.toDouble(),
            // A small preview doesn't need the device-location dot.
            showMyLocation: false,
            interactive: widget.interactive,
          ),
          // Thumbnail mode has no gestures, so make the whole map tappable to
          // open directions (and let the parent carousel own the swipe).
          if (!widget.interactive)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _openExternal,
              ),
            ),
          // "Open in Maps" chip — launches turn-by-turn in the device maps app.
          Positioned(
            left: Sp.s8,
            bottom: Sp.s8,
            child: Material(
              color: context.colors.surface.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(Rd.pill),
              child: InkWell(
                borderRadius: BorderRadius.circular(Rd.pill),
                onTap: _openExternal,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Sp.s10,
                    vertical: Sp.s6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(AppIcons.mapPin,
                          size: 13, color: context.portal.accent),
                      const SizedBox(width: Sp.s4),
                      BodyText.s(widget.label ?? 'Open in Maps'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _frame({required Widget child}) => ClipRRect(
        borderRadius: BorderRadius.circular(Rd.large),
        child: SizedBox(
          height: widget.height,
          width: double.infinity,
          child: ColoredBox(
            color: context.colors.surfaceContainerHighest,
            child: child,
          ),
        ),
      );
}
