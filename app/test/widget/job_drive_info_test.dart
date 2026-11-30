import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hometown_workforce/core/location/location_service.dart';
import 'package:hometown_workforce/core/maps/maps_api.dart';
import 'package:hometown_workforce/features/jobs/presentation/widgets/job_drive_info.dart';

import '../helpers/pump_app.dart';

/// The drive-info row is the contractor's at-a-glance "is this trip worth it?".
/// It must show the metric only when there's a real origin AND route, offer to
/// turn location on when it's off, and never render a broken half-state.
const _place = GeoPlace(address: '1295 Warwick', lat: 30.40, lng: -89.10);
const _here = LatLng(30.36, -89.09);

Override _geocode(GeoPlace? place) =>
    geocodeProvider.overrideWith((ref, address) async => place);

Override _origin(LatLng? origin) =>
    deviceOriginProvider.overrideWith((ref) async => origin);

Override _directions(RouteDirections route) =>
    directionsProvider.overrideWith((ref, query) async => route);

void main() {
  testWidgets('with permission and a route it shows distance and time', (
    tester,
  ) async {
    await tester.pumpApp(
      const JobDriveInfo(address: '1295 Warwick'),
      overrides: [
        _geocode(_place),
        _origin(_here),
        _directions(
          const RouteDirections(
            points: [],
            distanceMeters: 8047, // 5.0 mi
            durationSeconds: 720, // 12 min
          ),
        ),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.text('5.0 mi · 12 min'), findsOneWidget);
    expect(find.text('Navigate'), findsOneWidget);
  });

  testWidgets('without permission it offers to turn drive time on', (
    tester,
  ) async {
    await tester.pumpApp(
      const JobDriveInfo(address: '1295 Warwick'),
      overrides: [_geocode(_place), _origin(null)],
    );
    await tester.pumpAndSettle();

    expect(find.text('See drive time'), findsOneWidget);
    expect(find.text('Navigate'), findsOneWidget);
  });

  testWidgets('an address that does not geocode shows nothing', (tester) async {
    await tester.pumpApp(
      const JobDriveInfo(address: 'nowhere at all'),
      overrides: [_geocode(null)],
    );
    await tester.pumpAndSettle();

    expect(find.text('Navigate'), findsNothing);
    expect(find.byType(JobDriveInfo), findsOneWidget);
  });

  testWidgets('an empty route leaves just Navigate, no broken metric', (
    tester,
  ) async {
    await tester.pumpApp(
      const JobDriveInfo(address: '1295 Warwick'),
      overrides: [
        _geocode(_place),
        _origin(_here),
        _directions(const RouteDirections(points: [])),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.text('Navigate'), findsOneWidget);
    expect(find.textContaining('·'), findsNothing);
  });
}
