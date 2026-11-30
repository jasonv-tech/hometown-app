import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/maps/maps_api.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/theme/app_theme.dart';
import 'package:hometown_workforce/core/theme/portal_theme.dart';
import 'package:hometown_workforce/features/schedule/data/appointments_api.dart';
import 'package:hometown_workforce/features/schedule/presentation/appointment_detail_page.dart';
import 'package:hometown_workforce/features/schedule/presentation/appointment_status.dart';
import 'package:hometown_workforce/features/tracking/data/tracking_api.dart';
import 'package:hometown_workforce/features/tracking/presentation/live_tracking_page.dart';
import 'package:intl/intl.dart';

import '../helpers/pump_app.dart';

class _FakeAppointmentsApi implements AppointmentsApi {
  _FakeAppointmentsApi({this.cached = const [], this.threadId});

  final List<ConsumerAppointment> cached;
  final String? threadId;
  int cancelCalls = 0;
  int threadLookups = 0;

  @override
  Future<Result<List<ConsumerAppointment>>> list() async => Success(cached);

  @override
  List<ConsumerAppointment> cachedSnapshot() => cached;

  @override
  ConsumerAppointment? cachedById(String id) {
    for (final a in cached) {
      if (a.id == id) return a;
    }
    return null;
  }

  @override
  Future<String?> threadRemoteId(String id) async {
    threadLookups++;
    return threadId;
  }

  @override
  Future<Result<Unit>> cancel(String id) async {
    cancelCalls++;
    return const Success(unit);
  }

  @override
  Future<Result<Unit>> reschedule(String id, DateTime startsAt) async =>
      const Success(unit);

  @override
  Future<Result<Unit>> rate(String id, int rating, String? review) async =>
      const Success(unit);
}

class _FakeMapsApi implements MapsApi {
  @override
  Future<List<PlaceSuggestion>> autocomplete(
    String input, {
    String? session,
    String country = 'us',
  }) async => const [];

  @override
  Future<GeoPlace?> placeDetails(String placeId, {String? session}) async =>
      null;

  @override
  Future<GeoPlace?> geocode(String address) async => null;

  @override
  Future<RouteDirections> directions({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
  }) async => const RouteDirections(points: []);

  @override
  String staticMapPath({
    required double lat,
    required double lng,
    int zoom = 15,
    int width = 640,
    int height = 320,
  }) => '';

  @override
  String routeMapPath({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
    int width = 640,
    int height = 360,
  }) => '';
}

class _FakeTrackingApi implements TrackingApi {
  int showCalls = 0;

  @override
  Future<TrackingState?> show(String appointmentId) async {
    showCalls++;
    return null;
  }

  @override
  Future<({int? etaSeconds, double? distanceMeters})> push(
    String appointmentId, {
    required double lat,
    required double lng,
    double? heading,
    double? speedMps,
    String status = 'en_route',
  }) async => (etaSeconds: null, distanceMeters: null);

  @override
  Future<void> stop(String appointmentId) async {}
}

ConsumerAppointment _appt({
  String id = '1',
  String title = 'Deck cleaning',
  String status = 'scheduled',
  String? address,
}) => ConsumerAppointment(
  id: id,
  serviceTitle: title,
  contractorName: 'Jane Pro',
  status: status,
  startsAt: DateTime(2026, 7, 10, 9),
  address: address,
);

Future<void> _pumpRouted(
  WidgetTester tester,
  List<Override> overrides,
) async {
  final router = GoRouter(
    initialLocation: '/appt',
    routes: [
      GoRoute(
        path: '/appt',
        builder: (_, _) => const AppointmentDetailPage(id: '1'),
      ),
      GoRoute(
        path: '/messages/:id',
        builder: (_, state) => Text('thread-${state.pathParameters['id']}'),
      ),
      GoRoute(path: '/inbox', builder: (_, _) => const Text('inbox-page')),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light(PortalTheme.consumer),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pump();
}

Future<void> _pumpDetail(
  WidgetTester tester, {
  required _FakeAppointmentsApi api,
  Future<List<ConsumerAppointment>> Function()? load,
}) async {
  await tester.pumpApp(
    const AppointmentDetailPage(id: '1'),
    overrides: [
      isSignedInProvider.overrideWithValue(true),
      appointmentsApiProvider.overrideWithValue(api),
      mapsApiProvider.overrideWithValue(_FakeMapsApi()),
      if (load != null)
        consumerAppointmentsProvider.overrideWith((ref) => load())
      else
        consumerAppointmentsProvider.overrideWith((ref) async => api.cached),
    ],
  );
  await tester.pump();
}

void main() {
  setUpAll(() => Intl.defaultLocale = 'en_US');

  group('reactive cloud-as-truth read', () {
    testWidgets('renders the server appointment over the stale cache',
        (tester) async {
      final api = _FakeAppointmentsApi(cached: [_appt(title: 'Old title')]);
      await _pumpDetail(
        tester,
        api: api,
        load: () async => [_appt(title: 'Rescheduled deck cleaning')],
      );

      expect(find.text('Rescheduled deck cleaning'), findsOneWidget);
      expect(find.text('Old title'), findsNothing);
    });

    testWidgets('cold cache deep link shows a loader, not "not found"',
        (tester) async {
      final api = _FakeAppointmentsApi();
      final never = Completer<List<ConsumerAppointment>>();
      await _pumpDetail(tester, api: api, load: () => never.future);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Appointment not found'), findsNothing);
    });

    testWidgets('network failure falls back to the cached snapshot',
        (tester) async {
      final api = _FakeAppointmentsApi(cached: [_appt(title: 'Cached visit')]);
      await _pumpDetail(
        tester,
        api: api,
        load: () async => throw Exception('offline'),
      );
      await tester.pump();

      expect(find.text('Cached visit'), findsOneWidget);
    });

    testWidgets('missing everywhere shows the empty state', (tester) async {
      final api = _FakeAppointmentsApi();
      await _pumpDetail(tester, api: api, load: () async => []);
      await tester.pump();

      expect(find.text('Appointment not found'), findsOneWidget);
    });
  });

  group('cancel confirmation', () {
    testWidgets('tapping Cancel asks first and Keep aborts', (tester) async {
      final api = _FakeAppointmentsApi(cached: [_appt()]);
      await _pumpDetail(tester, api: api);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('Cancel this appointment?'), findsOneWidget);
      expect(
        find.text(
          'Your pro will be notified that this appointment was cancelled.',
        ),
        findsOneWidget,
      );
      expect(api.cancelCalls, 0);

      await tester.tap(find.text('Keep appointment'));
      await tester.pumpAndSettle();

      expect(find.text('Cancel this appointment?'), findsNothing);
      expect(api.cancelCalls, 0);
    });

    testWidgets('confirming the dialog performs the cancel', (tester) async {
      final api = _FakeAppointmentsApi(cached: [_appt()]);
      await _pumpRouted(tester, [
        isSignedInProvider.overrideWithValue(true),
        appointmentsApiProvider.overrideWithValue(api),
        mapsApiProvider.overrideWithValue(_FakeMapsApi()),
        consumerAppointmentsProvider.overrideWith((ref) async => api.cached),
      ]);
      await tester.pump();

      await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Cancel'));
      await tester.pumpAndSettle();

      expect(api.cancelCalls, 1);
      await tester.pump(const Duration(seconds: 10));
    });
  });

  group('tracking entry gate', () {
    testWidgets('completed appointment hides the on-the-way button',
        (tester) async {
      final api = _FakeAppointmentsApi(
        cached: [_appt(status: 'completed', address: '12 Main St')],
      );
      await _pumpDetail(tester, api: api);

      expect(find.text('12 Main St'), findsWidgets);
      expect(find.text('Your pro is on the way'), findsNothing);
    });

    testWidgets('on_route appointment shows the on-the-way button',
        (tester) async {
      final api = _FakeAppointmentsApi(
        cached: [_appt(status: 'on_route', address: '12 Main St')],
      );
      await _pumpDetail(tester, api: api);

      expect(find.text('Your pro is on the way'), findsOneWidget);
    });

    test('apptIsTrackable accepts both wire spellings and rejects the rest',
        () {
      expect(apptIsTrackable('on_route'), isTrue);
      expect(apptIsTrackable('en_route'), isTrue);
      expect(apptIsTrackable('in_progress'), isTrue);
      expect(apptIsTrackable('scheduled'), isFalse);
      expect(apptIsTrackable('completed'), isFalse);
      expect(apptIsTrackable('cancelled'), isFalse);
    });
  });

  group('message button', () {
    testWidgets('opens the appointment thread resolved to its local id',
        (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final localId = await db
          .into(db.chatThreads)
          .insert(
            ChatThreadsCompanion.insert(
              remoteId: const Value('42'),
              ownerUserId: 'owner',
              sourceType: ThreadSource.inApp,
              createdAt: DateTime(2026, 7),
              updatedAt: DateTime(2026, 7),
            ),
          );
      final api = _FakeAppointmentsApi(cached: [_appt()], threadId: '42');
      await _pumpRouted(tester, [
        isSignedInProvider.overrideWithValue(true),
        appointmentsApiProvider.overrideWithValue(api),
        appDatabaseProvider.overrideWith((ref) => db),
        consumerAppointmentsProvider.overrideWith((ref) async => api.cached),
      ]);
      await tester.pump();

      await tester.tap(find.text('Message'));
      await tester.pumpAndSettle();

      expect(api.threadLookups, 1);
      expect(find.text('thread-$localId'), findsOneWidget);
    });

    testWidgets('falls back to the inbox when there is no thread',
        (tester) async {
      final api = _FakeAppointmentsApi(cached: [_appt()]);
      await _pumpRouted(tester, [
        isSignedInProvider.overrideWithValue(true),
        appointmentsApiProvider.overrideWithValue(api),
        consumerAppointmentsProvider.overrideWith((ref) async => api.cached),
      ]);
      await tester.pump();

      await tester.tap(find.text('Message'));
      await tester.pumpAndSettle();

      expect(find.text('inbox-page'), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
    });
  });

  group('live tracking without a shared position', () {
    testWidgets('waits first, then offers a way back after repeated misses',
        (tester) async {
      final api = _FakeTrackingApi();
      await tester.pumpApp(
        const LiveTrackingPage(appointmentId: '1'),
        overrides: [trackingApiProvider.overrideWithValue(api)],
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        find.text('Waiting for your pro to start sharing…'),
        findsOneWidget,
      );
      expect(find.text('Go back'), findsNothing);

      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(seconds: 6));
        await tester.pump();
      }

      expect(api.showCalls, greaterThanOrEqualTo(5));
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(
        find.text(
          "Your pro isn't sharing their location yet. "
          'It will appear here as soon as they do.',
        ),
        findsOneWidget,
      );
      expect(find.text('Go back'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}
