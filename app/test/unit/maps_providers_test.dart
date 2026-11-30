import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hometown_workforce/core/maps/maps_api.dart';

/// The drive-time providers must not hammer the Maps proxy: one geocode per
/// unique address, and one directions call per rounded endpoint pair even as
/// GPS jitters. DirectionsQuery's rounding is what makes a stationary driver
/// reuse a route instead of refetching on every fix.
class _FakeMapsApi extends MapsApi {
  _FakeMapsApi() : super(Dio());

  int geocodeCalls = 0;
  int directionsCalls = 0;

  @override
  Future<GeoPlace?> geocode(String address) async {
    geocodeCalls++;
    if (address.trim().isEmpty) return null;
    return GeoPlace(address: address, lat: 30.36, lng: -89.09);
  }

  @override
  Future<RouteDirections> directions({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
  }) async {
    directionsCalls++;
    return const RouteDirections(
      points: [],
      distanceMeters: 8047,
      durationSeconds: 720,
    );
  }
}

ProviderContainer _container(_FakeMapsApi fake) {
  final container = ProviderContainer(
    overrides: [mapsApiProvider.overrideWithValue(fake)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('DirectionsQuery', () {
    test('rounds endpoints to ~11 m so jittered fixes collapse to one key', () {
      final a = DirectionsQuery(
        origin: const LatLng(30.360012, -89.090048),
        destination: const LatLng(30.40, -89.10),
      );
      final b = DirectionsQuery(
        origin: const LatLng(30.360039, -89.089961),
        destination: const LatLng(30.40, -89.10),
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a.fromLat, 30.36);
      expect(a.fromLng, -89.09);
    });

    test('a real move past the rounding step is a different key', () {
      final near = DirectionsQuery(
        origin: const LatLng(30.3600, -89.0900),
        destination: const LatLng(30.40, -89.10),
      );
      final far = DirectionsQuery(
        origin: const LatLng(30.3700, -89.0900),
        destination: const LatLng(30.40, -89.10),
      );
      expect(near, isNot(far));
    });
  });

  group('geocodeProvider', () {
    test('geocodes an address once and caches per string', () async {
      final fake = _FakeMapsApi();
      final container = _container(fake);

      final first = await container.read(geocodeProvider('123 Main St').future);
      final second = await container.read(geocodeProvider('123 Main St').future);

      expect(first?.address, '123 Main St');
      expect(second?.address, '123 Main St');
      expect(fake.geocodeCalls, 1, reason: 'kept-alive family caches per arg');
    });
  });

  group('directionsProvider', () {
    test('jittered origins that round the same fetch one route', () async {
      final fake = _FakeMapsApi();
      final container = _container(fake);
      const destination = LatLng(30.40, -89.10);

      final r1 = await container.read(
        directionsProvider(DirectionsQuery(
          origin: const LatLng(30.360012, -89.090048),
          destination: destination,
        )).future,
      );
      await container.read(
        directionsProvider(DirectionsQuery(
          origin: const LatLng(30.360039, -89.089961),
          destination: destination,
        )).future,
      );

      expect(r1.distanceMeters, 8047);
      expect(r1.durationSeconds, 720);
      expect(fake.directionsCalls, 1);
    });
  });
}
