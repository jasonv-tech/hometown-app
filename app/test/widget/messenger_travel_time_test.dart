import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/location/location_service.dart';
import 'package:hometown_workforce/core/maps/maps_api.dart';
import 'package:hometown_workforce/core/theme/app_theme.dart';
import 'package:hometown_workforce/core/theme/portal_theme.dart';
import 'package:hometown_workforce/features/messenger/presentation/widgets/messenger_job_card.dart';
import 'package:intl/intl.dart';

/// Jason's ask: the drive from where the contractor is now to each job, right on
/// the inbox card between price and start time. It shows the metric when there's
/// an address + location, and a dash otherwise — never a spinner that jitters
/// the list.
void main() {
  setUpAll(() => Intl.defaultLocale = 'en_US');

  // Price and start time are filled so Travel Time is the only row that can
  // dash — the assertions target it precisely.
  Job job({String? address}) => Job(
    id: 0,
    ownerUserId: 'u1',
    status: JobStatus.scheduled,
    serviceTitle: 'Blinds Installation',
    address: address,
    priceMin: 280,
    priceMax: 336,
    scheduledAt: DateTime(2026, 7, 17, 9),
    materialsMarkupPct: 0.15,
    createdAt: DateTime(2026, 7, 15),
    updatedAt: DateTime(2026, 7, 15),
  );

  Future<void> pump(
    WidgetTester tester,
    Job j, {
    List<Override> overrides = const [],
  }) => tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: AppTheme.light(PortalTheme.contractor),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: MessengerJobCard(
            customerName: 'Krystof Novak',
            job: j,
            preview: 'Got the measurements',
            time: '2m',
            unread: false,
            lastMessageMine: false,
            onTap: () {},
          ),
        ),
      ),
    ),
  );

  testWidgets('shows distance and time when address + location resolve', (
    tester,
  ) async {
    await pump(
      tester,
      job(address: '1295 Warwick'),
      overrides: [
        geocodeProvider.overrideWith(
          (ref, address) async =>
              const GeoPlace(address: '1295 Warwick', lat: 30.40, lng: -89.10),
        ),
        deviceOriginProvider.overrideWith(
          (ref) async => const LatLng(30.36, -89.09),
        ),
        directionsProvider.overrideWith(
          (ref, q) async => const RouteDirections(
            points: [],
            distanceMeters: 8047, // 5.0 mi
            durationSeconds: 720, // 12 min
          ),
        ),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.text('Travel Time'), findsOneWidget);
    expect(find.text('5.0 mi · 12 min'), findsOneWidget);
  });

  testWidgets('offers a way to turn location on when it is off', (
    tester,
  ) async {
    await pump(
      tester,
      job(address: '1295 Warwick'),
      overrides: [
        geocodeProvider.overrideWith(
          (ref, address) async =>
              const GeoPlace(address: '1295 Warwick', lat: 30.40, lng: -89.10),
        ),
        locationGrantedProvider.overrideWith((ref) async => false),
        deviceOriginProvider.overrideWith((ref) async => null),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.text('Travel Time'), findsOneWidget);
    expect(find.textContaining('·'), findsNothing);
    // A dead dash gives the contractor nothing to act on.
    expect(find.text('Turn on location'), findsOneWidget);
  });

  // Jason, twice: "the travel time stopped working". Permission was on, but the
  // origin had come back empty once and the kept-alive provider held that null
  // for the whole install. The card showed a bare dash, so there was nothing to
  // tap and no way to tell a broken feature from an unroutable address.
  testWidgets('offers a retry when permission is on but there is no fix', (
    tester,
  ) async {
    await pump(
      tester,
      job(address: '1295 Warwick'),
      overrides: [
        geocodeProvider.overrideWith(
          (ref, address) async =>
              const GeoPlace(address: '1295 Warwick', lat: 30.40, lng: -89.10),
        ),
        locationGrantedProvider.overrideWith((ref) async => true),
        deviceOriginProvider.overrideWith((ref) async => null),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.text('Travel Time'), findsOneWidget);
    expect(find.text('—'), findsNothing);
    expect(find.text('See drive time'), findsOneWidget);
  });

  testWidgets('a job with no address never triggers a lookup', (tester) async {
    // No geocode override — if the row tried to resolve, the real provider
    // would run. The dash proves it short-circuits on the empty address.
    await pump(tester, job());
    await tester.pumpAndSettle();

    expect(find.text('Travel Time'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
  });
}
