import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/storage/secure_storage_service.dart';
import 'package:hometown_workforce/core/theme/app_theme.dart';
import 'package:hometown_workforce/core/theme/portal_theme.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';
import 'package:hometown_workforce/features/notifications/data/notification_service.dart';
import 'package:hometown_workforce/features/notifications/presentation/alarm_page.dart';
import 'package:intl/intl.dart';

class _FakeNotificationService extends NotificationService {
  _FakeNotificationService() : super(ApiClient(SecureStorageService()));

  final snoozes = <({int jobId, DateTime scheduledAt, Duration lead})>[];

  @override
  Future<void> scheduleJobReminder({
    required int jobId,
    required DateTime scheduledAt,
    required String title,
    String? address,
    Duration lead = const Duration(minutes: 15),
  }) async {
    snoozes.add((jobId: jobId, scheduledAt: scheduledAt, lead: lead));
  }
}

Job _job({String? appointmentRemoteId}) => Job(
      id: 7,
      appointmentRemoteId: appointmentRemoteId,
      ownerUserId: 'u1',
      status: JobStatus.scheduled,
      serviceTitle: 'Pool deep clean',
      materialsMarkupPct: 0.15,
      scheduledAt: DateTime(2026, 7, 1, 9),
      address: '123 Main St',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

GoRouter _router() => GoRouter(
      initialLocation: '/alarm/7',
      routes: [
        GoRoute(
          path: '/alarm/:id',
          builder: (_, s) => AlarmPage(id: s.pathParameters['id'] ?? ''),
        ),
        GoRoute(
          path: '/dash',
          builder: (_, _) => const Scaffold(body: Text('dash-screen')),
        ),
        GoRoute(
          path: '/job/:id',
          builder: (_, s) =>
              Scaffold(body: Text('job-screen-${s.pathParameters['id']}')),
        ),
        GoRoute(
          path: '/track/:id',
          builder: (_, s) =>
              Scaffold(body: Text('track-screen-${s.pathParameters['id']}')),
        ),
      ],
    );

Future<void> _pump(
  WidgetTester tester, {
  required List<Override> overrides,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(
        routerConfig: _router(),
        theme: AppTheme.light(PortalTheme.contractor),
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

void main() {
  setUpAll(() => Intl.defaultLocale = 'en_US');

  testWidgets('shows the job title, time and address', (tester) async {
    await _pump(
      tester,
      overrides: [
        jobByIdProvider.overrideWith((ref, id) => Stream.value(_job())),
      ],
    );

    expect(find.text('Pool deep clean'), findsOneWidget);
    expect(find.text('123 Main St'), findsOneWidget);
    expect(find.textContaining('Jul 1'), findsOneWidget);
  });

  testWidgets('a null job keeps the alarm up (never bounces to home)',
      (tester) async {
    // A full-screen alarm fires on a cold-started, just-woken app, so the Drift
    // row often reads null for a frame before it loads. Auto-dismissing on that
    // transient null was the "alarm flashes for a second then shows home" bug.
    // The alarm must stay up (generic title + its own buttons) and dismiss only
    // via those buttons.
    await _pump(
      tester,
      overrides: [
        jobByIdProvider.overrideWith((ref, id) => Stream.value(null)),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.text('dash-screen'), findsNothing);
    expect(find.text("I'm on my way"), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
  });

  testWidgets('Open navigates to the job detail', (tester) async {
    await _pump(
      tester,
      overrides: [
        jobByIdProvider.overrideWith((ref, id) => Stream.value(_job())),
      ],
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('job-screen-7'), findsOneWidget);
  });

  testWidgets('Snooze reschedules the alarm +10 min and dismisses',
      (tester) async {
    final fake = _FakeNotificationService();
    await _pump(
      tester,
      overrides: [
        jobByIdProvider.overrideWith((ref, id) => Stream.value(_job())),
        notificationServiceProvider.overrideWithValue(fake),
      ],
    );

    final before = DateTime.now();
    await tester.tap(find.text('Snooze 10 min'));
    await tester.pumpAndSettle();

    expect(fake.snoozes, hasLength(1));
    final call = fake.snoozes.single;
    expect(call.jobId, 7);
    expect(call.lead, Duration.zero);
    expect(
      call.scheduledAt.isAfter(before.add(const Duration(minutes: 9))),
      isTrue,
    );
    expect(
      call.scheduledAt.isBefore(before.add(const Duration(minutes: 11))),
      isTrue,
    );
    expect(find.text('dash-screen'), findsOneWidget);
  });

  testWidgets('On my way opens live tracking for appointment jobs',
      (tester) async {
    await _pump(
      tester,
      overrides: [
        jobByIdProvider.overrideWith(
          (ref, id) => Stream.value(_job(appointmentRemoteId: 'A1')),
        ),
      ],
    );

    await tester.tap(find.text("I'm on my way"));
    await tester.pumpAndSettle();

    expect(find.text('track-screen-A1'), findsOneWidget);
  });

  testWidgets('On my way without customer falls back to the job detail',
      (tester) async {
    await _pump(
      tester,
      overrides: [
        jobByIdProvider.overrideWith((ref, id) => Stream.value(_job())),
      ],
    );

    await tester.tap(find.text("I'm on my way"));
    await tester.pumpAndSettle();

    expect(find.text('job-screen-7'), findsOneWidget);
  });
}
