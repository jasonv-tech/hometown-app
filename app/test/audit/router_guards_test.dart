import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive.dart';
import 'package:hometown_workforce/core/config/app_config.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/router/app_router.dart';
import 'package:hometown_workforce/core/router/notification_route_resolver.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/core/sync/pull_worker.dart';
import 'package:hometown_workforce/core/theme/app_theme.dart';
import 'package:hometown_workforce/core/theme/portal_theme.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/features/customers/data/customers_repository.dart';
import 'package:hometown_workforce/features/invoices/data/invoices_repository.dart';
import 'package:hometown_workforce/features/schedule/data/appointments_api.dart';
import 'package:hometown_workforce/features/schedule/presentation/appointment_detail_page.dart';

class _FakeAppointmentsApi implements AppointmentsApi {
  @override
  Future<Result<List<ConsumerAppointment>>> list() async =>
      const Success([]);

  @override
  List<ConsumerAppointment> cachedSnapshot() => const [];

  @override
  ConsumerAppointment? cachedById(String id) => null;

  @override
  Future<String?> threadRemoteId(String id) async => null;

  @override
  Future<Result<Unit>> cancel(String id) async => const Success(unit);

  @override
  Future<Result<Unit>> reschedule(String id, DateTime startsAt) async =>
      const Success(unit);

  @override
  Future<Result<Unit>> rate(String id, int rating, String? review) async =>
      const Success(unit);
}

class _SyncAllAdapter implements HttpClientAdapter {
  _SyncAllAdapter(this.payload);

  final Map<String, dynamic> payload;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode(payload),
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

class _StubApiClient implements ApiClient {
  _StubApiClient(this.dio);

  @override
  final Dio dio;
}

Map<String, dynamic> _syncPayload() => {
  'data': {
    'invoices': [
      {
        'id': 5,
        'client_id': 'inv-abc',
        'status': 'draft',
        'updated_at_ms': 10,
      },
    ],
    'customers': [
      {
        'id': 7,
        'client_id': 'cus-abc',
        'first_name': 'Ann',
        'updated_at_ms': 10,
      },
    ],
  },
  'meta': {'next_since': 10, 'has_more': false},
};

ProviderContainer _container(List<Override> overrides) {
  final container = ProviderContainer(overrides: overrides);
  addTearDown(container.dispose);
  return container;
}

ProviderContainer _resolverContainer(AppDatabase db) {
  final dio = Dio(BaseOptions(baseUrl: 'https://unit.test'))
    ..httpClientAdapter = _SyncAllAdapter(_syncPayload());
  return _container([
    appDatabaseProvider.overrideWith((ref) => db),
    apiClientProvider.overrideWithValue(_StubApiClient(dio)),
    ownerUserIdProvider.overrideWithValue('local_test'),
    activeSurfaceProvider.overrideWithValue(UserRole.contractor),
  ]);
}

AppDatabase _db() {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  return db;
}

Future<GoRouter> _pumpRouterAt(
  WidgetTester tester,
  ProviderContainer container,
  String location,
) async {
  final router = container.read(appRouterProvider)..go(location);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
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
  return router;
}

void main() {
  setUpAll(() async {
    Hive.init(Directory.systemTemp.createTempSync('router_guards').path);
    await Hive.openBox<dynamic>(HiveBoxes.session);
  });

  group('surface guard gates only the exact shell tabs', () {
    test('bare consumer tabs bounce on the contractor surface', () {
      for (final tab in ['/home', '/search', '/inbox', '/schedule', '/projects']) {
        expect(surfaceRedirect(tab, UserRole.contractor), '/dash', reason: tab);
        expect(surfaceRedirect(tab, UserRole.consumer), isNull, reason: tab);
      }
    });

    test('bare contractor tabs bounce on the consumer surface', () {
      for (final tab in ['/dash', '/messages', '/my-schedule', '/social', '/store']) {
        expect(surfaceRedirect(tab, UserRole.consumer), '/home', reason: tab);
        expect(surfaceRedirect(tab, UserRole.contractor), isNull, reason: tab);
      }
    });

    test('shared detail routes under tab prefixes never bounce', () {
      const shared = [
        '/schedule/123',
        '/search/results',
        '/projects/9',
        '/messages/5',
        '/social/connections',
        '/social/saved',
      ];
      for (final loc in shared) {
        expect(surfaceRedirect(loc, UserRole.contractor), isNull, reason: loc);
        expect(surfaceRedirect(loc, UserRole.consumer), isNull, reason: loc);
      }
    });

    testWidgets(
      'an appointment push (/schedule/:id) opens on the contractor surface',
      (tester) async {
        final container = _container([
          isSignedInProvider.overrideWithValue(true),
          onboardingStatusProvider.overrideWithValue(true),
          activeSurfaceProvider.overrideWithValue(UserRole.contractor),
          appointmentsApiProvider.overrideWithValue(_FakeAppointmentsApi()),
          consumerAppointmentsProvider.overrideWith((ref) async => const []),
        ]);
        final router = await _pumpRouterAt(tester, container, '/schedule/123');
        await tester.pump();

        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          '/schedule/123',
        );
        expect(find.byType(AppointmentDetailPage), findsOneWidget);
      },
    );
  });

  group('non-numeric deep-link ids never crash', () {
    testWidgets('/invoice/abc and /customer/xyz land on the empty state', (
      tester,
    ) async {
      final db = _db();
      final container = _container([
        isSignedInProvider.overrideWithValue(true),
        onboardingStatusProvider.overrideWithValue(true),
        activeSurfaceProvider.overrideWithValue(UserRole.contractor),
        appDatabaseProvider.overrideWith((ref) => db),
        invoicesRepositoryProvider.overrideWithValue(
          InvoicesRepository(db, Outbox(db), 'local_test'),
        ),
        customersRepositoryProvider.overrideWithValue(
          CustomersRepository(db, Outbox(db), 'local_test'),
        ),
      ]);
      final router = await _pumpRouterAt(tester, container, '/invoice/abc');
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(EmptyStateView), findsOneWidget);

      router.go('/customer/xyz');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(EmptyStateView), findsOneWidget);
    });
  });

  group('notification routes remap server ids to local Drift ids', () {
    test('an invoice push resolves to the local detail route', () async {
      final db = _db();
      final localId = await db.invoicesDao.upsertInvoice(
        InvoicesCompanion.insert(
          remoteId: const Value('inv-abc'),
          ownerUserId: 'local_test',
          status: InvoiceStatus.draft,
          createdAt: DateTime(2026, 7),
          updatedAt: DateTime(2026, 7),
        ),
      );
      final resolver = _resolverContainer(
        db,
      ).read(notificationRouteResolverProvider);

      expect(await resolver.resolve('/invoice/5'), '/invoice/$localId');
    });

    test('a customer push resolves to the local detail route', () async {
      final db = _db();
      final localId = await db.upsertCustomer(
        CustomersCompanion.insert(
          remoteId: const Value('cus-abc'),
          ownerUserId: 'local_test',
          firstName: 'Ann',
          createdAt: DateTime(2026, 7),
          updatedAt: DateTime(2026, 7),
        ),
      );
      final resolver = _resolverContainer(
        db,
      ).read(notificationRouteResolverProvider);

      expect(await resolver.resolve('/customer/7'), '/customer/$localId');
    });

    test('an unknown-locally record is pulled once, then resolved', () async {
      await PullWorker.resetCursor();
      final db = _db();
      final resolver = _resolverContainer(
        db,
      ).read(notificationRouteResolverProvider);

      final route = await resolver.resolve('/invoice/5');

      final pulled = await db.invoicesDao.invoiceByRemoteId('inv-abc');
      expect(pulled, isNotNull);
      expect(route, '/invoice/${pulled!.id}');
    });

    test('an unresolvable server id falls back to the list', () async {
      final db = _db();
      final resolver = _resolverContainer(
        db,
      ).read(notificationRouteResolverProvider);

      expect(await resolver.resolve('/invoice/99'), '/invoices');
      expect(await resolver.resolve('/customer/99'), '/customers');
    });

    test('a thread push resolves the server id to the local thread', () async {
      final db = _db();
      final localId = await db
          .into(db.chatThreads)
          .insert(
            ChatThreadsCompanion.insert(
              remoteId: const Value('42'),
              ownerUserId: 'local_test',
              sourceType: ThreadSource.inApp,
              createdAt: DateTime(2026, 7),
              updatedAt: DateTime(2026, 7),
            ),
          );
      final resolver = _resolverContainer(
        db,
      ).read(notificationRouteResolverProvider);

      expect(await resolver.resolve('/messages/42'), '/messages/$localId');
    });

    test('shell roots and non-notification routes pass through', () async {
      final db = _db();
      final resolver = _resolverContainer(
        db,
      ).read(notificationRouteResolverProvider);

      expect(await resolver.resolve('/dash'), '/dash');
      expect(
        await resolver.resolve('/dash?action=texttojob'),
        '/dash?action=texttojob',
      );
      expect(await resolver.resolve('/invoice/new'), '/invoice/new');
      expect(await resolver.resolve('/settings'), '/settings');
    });
  });
}
