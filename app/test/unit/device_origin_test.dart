import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hometown_workforce/core/location/location_service.dart';

/// The drive-time origin must NEVER surface a location the contractor hasn't
/// granted — opening a job can't silently read GPS. And when permission is
/// there but the OS has no fix, the provider yields null instead of throwing,
/// so the widget just shows "navigate only".
class _FakeLocationService extends LocationService {
  _FakeLocationService({required this.granted, this.fix});

  final bool granted;
  Position? fix;

  /// How many times the provider actually asked the OS for a position. Proves
  /// a good fix is cached and a null is not.
  int reads = 0;

  @override
  Future<bool> hasPermission() async => granted;

  @override
  Future<Position?> lastKnown() async {
    reads++;
    return fix;
  }
}

Position _positionAt(double lat, double lng) => Position(
  latitude: lat,
  longitude: lng,
  timestamp: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
  accuracy: 5,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

Future<LatLng?> _origin(LocationService service) async {
  final container = ProviderContainer(
    overrides: [locationServiceProvider.overrideWithValue(service)],
  );
  addTearDown(container.dispose);
  return container.read(deviceOriginProvider.future);
}

void main() {
  test(
    'no permission yields no origin, even if a fix somehow exists',
    () async {
      final origin = await _origin(
        _FakeLocationService(granted: false, fix: _positionAt(30.36, -89.09)),
      );
      expect(origin, isNull);
    },
  );

  test('permission but no fix yields null, not an error', () async {
    final origin = await _origin(_FakeLocationService(granted: true));
    expect(origin, isNull);
  });

  test('permission with a fix yields that coordinate', () async {
    final origin = await _origin(
      _FakeLocationService(granted: true, fix: _positionAt(30.36, -89.09)),
    );
    expect(origin, isNotNull);
    expect(origin!.latitude, closeTo(30.36, 1e-9));
    expect(origin.longitude, closeTo(-89.09, 1e-9));
  });

  // Jason, twice: "the travel time stopped working... the maps work when I
  // click the message card but the times are not showing up." The provider is
  // kept alive so its value can't jitter between the inbox's 5s polls, and
  // that is right for a real fix. It was NOT right for a null: one empty read
  // (indoors, GPS cold, permission granted a moment later) stuck for the whole
  // install, because the only place that invalidated it ran once ever.
  group('recovering from an empty first read', () {
    test('a real fix is cached, so polling cannot make it jitter', () async {
      final service = _FakeLocationService(
        granted: true,
        fix: _positionAt(30.36, -89.09),
      );
      final container = ProviderContainer(
        overrides: [locationServiceProvider.overrideWithValue(service)],
      );
      addTearDown(container.dispose);

      await container.read(deviceOriginProvider.future);
      await container.read(deviceOriginProvider.future);
      await container.read(deviceOriginProvider.future);

      expect(service.reads, 1, reason: 'a good fix must be read once');
    });

    test('an empty read can still be recovered by invalidating', () async {
      final service = _FakeLocationService(granted: true);
      final container = ProviderContainer(
        overrides: [locationServiceProvider.overrideWithValue(service)],
      );
      addTearDown(container.dispose);

      expect(await container.read(deviceOriginProvider.future), isNull);

      // The GPS comes good later, exactly as it does when the contractor walks
      // outside and reopens the inbox.
      service.fix = _positionAt(30.36, -89.09);
      container.invalidate(deviceOriginProvider);

      final recovered = await container.read(deviceOriginProvider.future);
      expect(
        recovered,
        isNotNull,
        reason: 'a null must never be the permanent answer',
      );
      expect(recovered!.latitude, closeTo(30.36, 1e-9));
    });
  });
}
