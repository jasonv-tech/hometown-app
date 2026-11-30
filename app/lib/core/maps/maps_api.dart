import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'maps_api.g.dart';

/// One turn-by-turn maneuver from the Directions proxy: the plain-text
/// instruction, the maneuver type (turn-left, turn-right, roundabout-…), how
/// far it runs, and the step's END location (so the live view can advance to
/// the next step once the contractor's GPS reaches it). Drives the Uber-style
/// guidance banner ("In 200 m, turn right onto …").
class NavigationStep {
  const NavigationStep({
    required this.instruction,
    required this.distanceMeters,
    this.maneuver,
    this.end,
  });

  factory NavigationStep.fromJson(Map<String, dynamic> json) => NavigationStep(
    instruction: (json['instruction'] as String?) ?? '',
    distanceMeters: (json['distance_meters'] as num?)?.toInt() ?? 0,
    maneuver: json['maneuver'] as String?,
    end: (json['lat'] is num && json['lng'] is num)
        ? LatLng((json['lat'] as num).toDouble(), (json['lng'] as num).toDouble())
        : null,
  );

  final String instruction;
  final int distanceMeters;
  final String? maneuver;
  final LatLng? end;
}

/// A driving route from the server's Directions proxy: the decoded points to
/// draw as a polyline on an interactive map, the total distance/duration, and
/// the per-step maneuvers for turn-by-turn guidance. Empty [points] means no
/// route was available (the caller falls back to a straight line so the live
/// map never breaks).
class RouteDirections {
  const RouteDirections({
    required this.points,
    this.distanceMeters,
    this.durationSeconds,
    this.steps = const [],
  });

  final List<LatLng> points;
  final int? distanceMeters;
  final int? durationSeconds;
  final List<NavigationStep> steps;

  bool get isEmpty => points.isEmpty;
}

/// One address suggestion from the Places proxy.
class PlaceSuggestion {
  const PlaceSuggestion({
    required this.placeId,
    required this.primary,
    required this.secondary,
    required this.full,
  });

  factory PlaceSuggestion.fromJson(Map<String, dynamic> json) => PlaceSuggestion(
    placeId: (json['placeId'] as String?) ?? '',
    primary: (json['primary'] as String?) ?? '',
    secondary: (json['secondary'] as String?) ?? '',
    full: (json['full'] as String?) ?? '',
  );

  final String placeId;
  final String primary;
  final String secondary;
  final String full;
}

/// A resolved place / geocode: address + coordinates.
class GeoPlace {
  const GeoPlace({
    required this.address,
    required this.lat,
    required this.lng,
    this.placeId,
    this.name,
  });

  factory GeoPlace.fromJson(Map<String, dynamic> json) => GeoPlace(
    address: (json['address'] as String?) ?? '',
    lat: (json['lat'] as num?)?.toDouble() ?? 0,
    lng: (json['lng'] as num?)?.toDouble() ?? 0,
    placeId: json['placeId'] as String?,
    name: json['name'] as String?,
  );

  final String address;
  final double lat;
  final double lng;
  final String? placeId;
  final String? name;
}

/// Talks to the server-side Google Maps proxy. The API key lives on the server
/// (IP-restricted), so the app only ever sees these thin endpoints. All calls
/// fail soft (return empty/null) — a form must never break because Maps is down.
class MapsApi {
  MapsApi(this._dio);

  final Dio _dio;

  /// Address autocomplete. [country] biases results (e.g. 'us'); [session]
  /// groups keystrokes into one billable Places session.
  Future<List<PlaceSuggestion>> autocomplete(
    String input, {
    String? session,
    String country = 'us',
  }) async {
    if (input.trim().length < 2) return const [];
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.placesAutocomplete,
        queryParameters: {
          'input': input,
          'country': country,
          'session': ?session,
        },
      );
      final list = (res.data?['suggestions'] as List?) ?? const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(PlaceSuggestion.fromJson)
          .toList();
    } on DioException catch (e) {
      Log.w('maps.autocomplete failed: ${e.message}');
      return const [];
    }
  }

  /// Resolve a tapped suggestion to its address + coordinates.
  Future<GeoPlace?> placeDetails(String placeId, {String? session}) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.placeDetails(placeId),
        queryParameters: {'session': ?session},
      );
      final place = res.data?['place'] as Map<String, dynamic>?;
      return place == null ? null : GeoPlace.fromJson(place);
    } on DioException catch (e) {
      Log.w('maps.placeDetails failed: ${e.message}');
      return null;
    }
  }

  /// Forward-geocode free text (for stored addresses with no placeId).
  Future<GeoPlace?> geocode(String address) async {
    if (address.trim().isEmpty) return null;
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.geocode,
        queryParameters: {'address': address},
      );
      final result = res.data?['result'] as Map<String, dynamic>?;
      return result == null ? null : GeoPlace.fromJson(result);
    } on DioException catch (e) {
      Log.w('maps.geocode failed: ${e.message}');
      return null;
    }
  }

  /// The proxied static-map image URL for embedding in an Image widget. The
  /// app's Dio base URL + auth header apply when fetched.
  String staticMapPath({
    required double lat,
    required double lng,
    int zoom = 15,
    int width = 640,
    int height = 320,
  }) =>
      '${ApiEndpoints.staticMap}?lat=$lat&lng=$lng&zoom=$zoom&w=$width&h=$height';

  /// Live-tracking map URL path: contractor (from) → destination (to).
  String routeMapPath({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
    int width = 640,
    int height = 360,
  }) =>
      '${ApiEndpoints.routeMap}?flat=$fromLat&flng=$fromLng&tlat=$toLat&tlng=$toLng&w=$width&h=$height';

  /// The driving route between two points for the interactive Google Map
  /// (Uber-style): the decoded polyline points plus distance/duration. Fails
  /// soft to an empty route so the live map falls back to a straight line.
  Future<RouteDirections> directions({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.directions,
        queryParameters: {
          'flat': fromLat,
          'flng': fromLng,
          'tlat': toLat,
          'tlng': toLng,
        },
      );
      final enc = res.data?['polyline'] as String?;
      final rawSteps = res.data?['steps'] as List?;
      return RouteDirections(
        points: (enc == null || enc.isEmpty) ? const [] : decodePolyline(enc),
        distanceMeters: (res.data?['distance_meters'] as num?)?.toInt(),
        durationSeconds: (res.data?['duration_seconds'] as num?)?.toInt(),
        steps: rawSteps == null
            ? const []
            : [
                for (final s in rawSteps)
                  if (s is Map<String, dynamic>) NavigationStep.fromJson(s),
              ],
      );
    } on DioException catch (e) {
      Log.w('maps.directions failed: ${e.message}');
      return const RouteDirections(points: []);
    }
  }
}

/// Decode a Google "encoded polyline" string into a list of [LatLng]. This is
/// the standard algorithm Google uses for `overview_polyline.points`; kept here
/// so the live map can draw the real driving route without an extra package.
List<LatLng> decodePolyline(String encoded) {
  final points = <LatLng>[];
  var index = 0;
  final len = encoded.length;
  var lat = 0;
  var lng = 0;

  while (index < len) {
    var shift = 0;
    var result = 0;
    int b;
    do {
      b = encoded.codeUnitAt(index++) - 63;
      result |= (b & 0x1f) << shift;
      shift += 5;
    } while (b >= 0x20);
    final dlat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
    lat += dlat;

    shift = 0;
    result = 0;
    do {
      b = encoded.codeUnitAt(index++) - 63;
      result |= (b & 0x1f) << shift;
      shift += 5;
    } while (b >= 0x20);
    final dlng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
    lng += dlng;

    points.add(LatLng(lat / 1e5, lng / 1e5));
  }
  return points;
}

@riverpod
MapsApi mapsApi(Ref ref) => MapsApi(ref.watch(apiClientProvider).dio);

/// Forward-geocode a stored address to coordinates, once per unique address.
/// Kept alive (not autoDispose) so opening a job's drive info, its map preview
/// and its directions all share ONE geocode instead of hitting the proxy three
/// times for the same string. Null when Maps is down or the address is empty.
final geocodeProvider = FutureProvider.family<GeoPlace?, String>(
  (ref, address) => ref.watch(mapsApiProvider).geocode(address),
);

/// A directions request keyed by its rounded endpoints. GPS jitters by a few
/// metres between reads; rounding to ~11 m (4 decimals) means a stationary
/// contractor reuses one cached route instead of refetching on every fix — and
/// it matches the precision the proxy itself keys on.
@immutable
class DirectionsQuery {
  DirectionsQuery({
    required LatLng origin,
    required LatLng destination,
  })  : fromLat = _round(origin.latitude),
        fromLng = _round(origin.longitude),
        toLat = _round(destination.latitude),
        toLng = _round(destination.longitude);

  final double fromLat;
  final double fromLng;
  final double toLat;
  final double toLng;

  static double _round(double v) => (v * 10000).round() / 10000;

  @override
  bool operator ==(Object other) =>
      other is DirectionsQuery &&
      other.fromLat == fromLat &&
      other.fromLng == fromLng &&
      other.toLat == toLat &&
      other.toLng == toLng;

  @override
  int get hashCode => Object.hash(fromLat, fromLng, toLat, toLng);
}

/// The driving route (distance/duration/polyline) for a rounded origin→dest
/// pair. autoDispose so routes for a moving origin don't accumulate; fails soft
/// to an empty [RouteDirections] because [MapsApi.directions] never throws.
final directionsProvider =
    FutureProvider.autoDispose.family<RouteDirections, DirectionsQuery>(
  (ref, q) => ref.watch(mapsApiProvider).directions(
        fromLat: q.fromLat,
        fromLng: q.fromLng,
        toLat: q.toLat,
        toLng: q.toLng,
      ),
);
