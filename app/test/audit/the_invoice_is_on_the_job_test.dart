// A failing widget test here otherwise waits out ten minutes on Drift's close.
@Timeout(Duration(seconds: 45))
library;

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:hometown_workforce/core/config/app_config.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/services/connectivity_service.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/sync/link_backfill.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/core/sync/outbox_bodies.dart';
import 'package:hometown_workforce/core/sync/pull_worker.dart';
import 'package:hometown_workforce/core/sync/sync_links.dart';
import 'package:hometown_workforce/core/theme/app_theme.dart';
import 'package:hometown_workforce/core/theme/portal_theme.dart';
import 'package:hometown_workforce/features/ai_estimator/domain/estimate_draft.dart';
import 'package:hometown_workforce/features/ai_estimator/presentation/estimate_draft_page.dart';
import 'package:hometown_workforce/features/estimates/data/estimates_repository.dart';
import 'package:hometown_workforce/features/invoices/data/invoices_repository.dart';
import 'package:hometown_workforce/features/invoices/presentation/invoice_editor_page.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';
import 'package:hometown_workforce/features/jobs/presentation/job_detail_page.dart';
import 'package:hometown_workforce/features/subscription/data/entitlements_controller.dart';
import 'package:intl/intl.dart';

/// Jason, 8-oct: "a couple contractors reach out asking how to view a new
/// estimate and invoice." Making one dropped them back where they started and
/// the only way to it was Home, then Invoices. On his mailbox job the same
/// $227 invoice was made twice, 15 seconds apart, and twice before on other
/// jobs. And the link from an invoice or estimate to its job never left the
/// phone: none of the 31 invoices and 32 estimates on the server had it.
void main() {
  late AppDatabase db;
  const owner = 'local_test';

  setUpAll(() async {
    Intl.defaultLocale = 'en_US';
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final dir = await Directory.systemTemp.createTemp('invoice_on_job');
    Hive.init(dir.path);
    await Hive.openBox<dynamic>(HiveBoxes.settings);
    await Hive.openBox<dynamic>(HiveBoxes.session);
  });

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await Hive.box<dynamic>(HiveBoxes.settings).clear();
    await Hive.box<dynamic>(HiveBoxes.session).clear();
  });

  // A widget test that failed before unmounting leaves Drift's streams to be
  // closed on the test's fake clock, and close() would wait for them forever.
  tearDown(
    () => db.close().timeout(const Duration(seconds: 2), onTimeout: () {}),
  );

  Future<int> aJob({String title = 'Mailbox installation'}) async {
    final r = await JobsRepository(db, Outbox(db), owner).create(
      serviceTitle: title,
      priceMin: 197,
      priceMax: 227,
    );
    return (r as Success<int>).value;
  }

  Future<Map<String, dynamic>> lastPayload(String operation) async {
    final rows = await db.pendingOutbox();
    final row = rows.lastWhere((r) => r.operation == operation);
    return jsonDecode(row.payloadJson) as Map<String, dynamic>;
  }

  group('the job travels with the invoice and the estimate', () {
    test('an invoice made on a job names it to the server', () async {
      final jobId = await aJob();
      final job = await db.jobById(jobId);
      await InvoicesRepository(db, Outbox(db), owner).create(
        totalCents: 22700,
        jobId: jobId,
      );

      final payload = await lastPayload('invoice.create');
      expect(payload['job_client_id'], job!.remoteId);
      expect(OutboxBodies.invoice(payload)['job_client_id'], job.remoteId);
    });

    test('an unknown job is left out of the body, not sent as null', () {
      // The server stores a null as "no job": sent on every edit, it erased
      // the link the server had.
      final body = OutboxBodies.invoice({
        'client_id': '7bd62103-ae17-4151-899d-d0e08f993c00',
        'job_client_id': null,
        'customer_client_id': null,
        'status': 'draft',
      });
      expect(body.containsKey('job_client_id'), isFalse);
      expect(body.containsKey('customer_client_id'), isFalse);
      expect(
        OutboxBodies.estimate(const {}).containsKey('job_client_id'),
        isFalse,
      );
    });

    test('a job whose id the server would refuse is not named', () async {
      // Three jobs on the server have an empty id; a link the server rejects
      // takes the whole invoice down with it.
      expect(SyncLinks.uuidOrNull(''), isNull);
      expect(SyncLinks.uuidOrNull('local_abc'), isNull);
      expect(
        SyncLinks.uuidOrNull('080792d5-06b6-4082-9c14-78324f3e9207'),
        isNotNull,
      );
    });

    test('converting an estimate sends a row the server accepts', () async {
      final repo = estimatesRepo(db);
      final created = await repo.create(
        serviceTitle: 'Mailbox installation',
        laborTotal: 160,
        priceMin: 197,
        priceMax: 227,
      );
      final estimate = await repo
          .watchById((created as Success<int>).value)
          .first;
      final jobResult = await repo.convertToJob(estimate!);
      final job = await db.jobById((jobResult as Success<int>).value);

      final payload = await lastPayload('estimate.update');
      // The server requires the title on every update: without it each
      // conversion came back 422 and never synced.
      expect(payload['service_title'], 'Mailbox installation');
      expect(payload['status'], 'accepted');
      expect(payload['job_client_id'], job!.remoteId);
    });

    test(
      'a pulled invoice lands on its job, and an unnamed one keeps its own',
      () async {
        final jobId = await aJob();
        final job = await db.jobById(jobId);
        const linked = '7bd62103-ae17-4151-899d-d0e08f993c00';
        const kept = '080792d5-06b6-4082-9c14-78324f3e9207';
        // One this phone already had on the job, which the server does not name.
        await db.invoicesDao.upsertInvoice(
          InvoicesCompanion.insert(
            remoteId: const Value(kept),
            ownerUserId: owner,
            jobId: Value(jobId),
            status: InvoiceStatus.draft,
            createdAt: DateTime(2026, 10, 8),
            updatedAt: DateTime(2026, 10, 8),
          ),
        );

        Map<String, dynamic> row(String id, {String? job}) => {
          'client_id': id,
          'job_client_id': job,
          'status': 'draft',
          'total_cents': 22700,
          'updated_at_ms': DateTime(2026, 10, 9).millisecondsSinceEpoch,
        };
        final dio = Dio()
          ..interceptors.add(
            InterceptorsWrapper(
              onRequest: (o, h) => h.resolve(
                Response(
                  requestOptions: o,
                  data: {
                    'data': {
                      'invoices': [row(linked, job: job!.remoteId), row(kept)],
                    },
                    'meta': {'has_more': false, 'next_since': 1},
                  },
                ),
              ),
            ),
          );
        await PullWorker(dio, db, owner).pull();

        final invoices = await db.invoicesDao.watchInvoices(owner).first;
        expect(invoices.firstWhere((i) => i.remoteId == linked).jobId, jobId);
        expect(invoices.firstWhere((i) => i.remoteId == kept).jobId, jobId);
        // Dated by its last change on the server, not by when it was pulled.
        expect(
          invoices.firstWhere((i) => i.remoteId == linked).createdAt,
          DateTime(2026, 10, 9),
        );
      },
    );

    test('what was linked before the update goes up once', () async {
      final jobId = await aJob();
      final invoices = InvoicesRepository(db, Outbox(db), owner);
      await invoices.create(totalCents: 22700, jobId: jobId);
      await invoices.create(totalCents: 5000); // no job: nothing to send
      final settings = Hive.box<dynamic>(HiveBoxes.settings);
      final before = (await db.pendingOutbox()).length;

      final first = await LinkBackfill(
        db,
        Outbox(db),
        owner,
        settings,
      ).runOnce();
      final second = await LinkBackfill(
        db,
        Outbox(db),
        owner,
        settings,
      ).runOnce();

      expect(first, 1);
      expect(second, isNull, reason: 'it runs once per account');
      expect((await db.pendingOutbox()).length, before + 1);
      final payload = await lastPayload('invoice.update');
      expect(payload['job_client_id'], (await db.jobById(jobId))!.remoteId);
      expect(payload['total_cents'], 22700);
    });
  });

  group('the job page', () {
    Future<GoRouter> pumpJob(WidgetTester tester, int jobId) async {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => JobDetailPage(id: jobId),
          ),
          GoRoute(
            path: '/invoice/new',
            builder: (_, _) => const Scaffold(body: Text('NEW INVOICE')),
          ),
          GoRoute(
            path: '/invoice/:id',
            builder: (_, s) =>
                Scaffold(body: Text('INVOICE ${s.pathParameters['id']}')),
          ),
          GoRoute(
            path: '/estimate/:id',
            builder: (_, s) =>
                Scaffold(body: Text('ESTIMATE ${s.pathParameters['id']}')),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWith((ref) => db),
            ownerUserIdProvider.overrideWithValue(owner),
            isOnlineProvider.overrideWithValue(false),
            isSignedInProvider.overrideWithValue(false),
            hasTier2Provider.overrideWithValue(false),
          ],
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
      await settle(tester);
      return router;
    }

    Future<void> tapText(WidgetTester tester, String text) async {
      final finder = find.text(text);
      await tester.ensureVisible(finder);
      await settle(tester);
      await tester.tap(finder);
      await settle(tester);
    }

    testWidgets('with no invoice there is only Create invoice', (tester) async {
      final jobId = await tester.runAsync(aJob);
      await pumpJob(tester, jobId!);

      expect(find.text('View invoice'), findsNothing);
      expect(find.text('View estimate'), findsNothing);
      await tapText(tester, 'Create invoice');
      expect(find.text('NEW INVOICE'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('an invoice on the job is one tap away, under Create invoice', (
      tester,
    ) async {
      final ids = await tester.runAsync(() async {
        final jobId = await aJob();
        final r = await InvoicesRepository(
          db,
          Outbox(db),
          owner,
        ).create(totalCents: 22700, jobId: jobId);
        return (jobId, (r as Success<int>).value);
      });
      await pumpJob(tester, ids!.$1);

      final create = tester.getTopLeft(find.text('Create invoice'));
      final view = tester.getTopLeft(find.text('View invoice'));
      expect(view.dy, greaterThan(create.dy));
      // The row says which invoice and where it stands, not "draft".
      expect(
        find.text('Invoice #${ids.$2.toString().padLeft(4, '0')}'),
        findsOneWidget,
      );
      expect(find.text('Draft'), findsOneWidget);

      await tapText(tester, 'View invoice');
      expect(find.text('INVOICE ${ids.$2}'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('Create invoice on a job with a draft asks before a second', (
      tester,
    ) async {
      final ids = await tester.runAsync(() async {
        final jobId = await aJob();
        final r = await InvoicesRepository(
          db,
          Outbox(db),
          owner,
        ).create(totalCents: 22700, jobId: jobId);
        return (jobId, (r as Success<int>).value);
      });
      await pumpJob(tester, ids!.$1);

      await tapText(tester, 'Create invoice');
      expect(find.text('This job already has a draft invoice'), findsOneWidget);
      expect(find.textContaining(r'$227.00'), findsWidgets);
      await tapText(tester, 'Open the draft');
      expect(find.text('INVOICE ${ids.$2}'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('…and still makes a second one when that is what they want', (
      tester,
    ) async {
      final jobId = await tester.runAsync(() async {
        final jobId = await aJob();
        await InvoicesRepository(
          db,
          Outbox(db),
          owner,
        ).create(totalCents: 22700, jobId: jobId);
        return jobId;
      });
      await pumpJob(tester, jobId!);

      await tapText(tester, 'Create invoice');
      await tapText(tester, 'Create another invoice');
      expect(find.text('NEW INVOICE'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('a sent invoice does not stop a new one', (tester) async {
      final jobId = await tester.runAsync(() async {
        final jobId = await aJob();
        final repo = InvoicesRepository(db, Outbox(db), owner);
        final r = await repo.create(totalCents: 22700, jobId: jobId);
        final sent = await repo.watchById((r as Success<int>).value).first;
        await repo.send(sent!);
        return jobId;
      });
      await pumpJob(tester, jobId!);

      await tapText(tester, 'Create invoice');
      expect(find.text('NEW INVOICE'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets("the job's estimate opens from the job", (tester) async {
      final ids = await tester.runAsync(() async {
        final jobId = await aJob();
        final r = await estimatesRepo(
          db,
        ).create(serviceTitle: 'Mailbox installation', jobId: jobId);
        return (jobId, (r as Success<int>).value);
      });
      await pumpJob(tester, ids!.$1);

      await tapText(tester, 'View estimate');
      expect(find.text('ESTIMATE ${ids.$2}'), findsOneWidget);
      await unmount(tester);
    });
  });

  testWidgets('saving a new invoice opens it, and back returns to the job', (
    tester,
  ) async {
    final jobId = await tester.runAsync(aJob);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.push('/invoice/new?jobId=$jobId'),
              child: const Text('THE JOB'),
            ),
          ),
        ),
        GoRoute(
          path: '/invoice/new',
          builder: (_, s) => InvoiceEditorPage(
            jobId: int.tryParse(s.uri.queryParameters['jobId'] ?? ''),
          ),
        ),
        GoRoute(
          path: '/invoice/:id',
          builder: (_, s) =>
              Scaffold(body: Text('INVOICE ${s.pathParameters['id']}')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWith((ref) => db),
          ownerUserIdProvider.overrideWithValue(owner),
          // No platform here: offline and signed out, so nothing tries to sync.
          isOnlineProvider.overrideWithValue(false),
          isSignedInProvider.overrideWithValue(false),
          hasTier2Provider.overrideWithValue(false),
        ],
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
    await settle(tester);
    await tester.tap(find.text('THE JOB'));
    await settle(tester);
    // Filled in from the job (26-sep fix): the line is there to save.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await settle(tester);
    final save = find.text('Save');
    await tester.ensureVisible(save);
    await settle(tester);
    await tester.tap(save);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await settle(tester);

    final invoices = await tester.runAsync(
      () => db.invoicesDao.watchInvoices(owner).first,
    );
    expect(invoices, hasLength(1));
    expect(invoices!.single.jobId, jobId);
    expect(find.text('INVOICE ${invoices.single.id}'), findsOneWidget);

    router.pop();
    await settle(tester);
    expect(
      find.text('THE JOB'),
      findsOneWidget,
      reason: 'back goes to the job, not into the form again',
    );
    await unmount(tester);
  });

  testWidgets('Convert to job makes the job and ties the estimate to it', (
    tester,
  ) async {
    EstimateSaved? saved;
    const draft = EstimateDraft(
      serviceTitle: 'Mailbox installation',
      serviceDescription: 'Install a mailbox on a 4x4 post',
      timeHours: 2,
      materials: [],
      materialsTotal: 0,
      laborTotal: 160,
      markupPct: 0.10,
      confidence: EstimateConfidence.high,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWith((ref) => db),
          ownerUserIdProvider.overrideWithValue(owner),
          // No platform here: offline and signed out, so nothing tries to sync.
          isOnlineProvider.overrideWithValue(false),
          isSignedInProvider.overrideWithValue(false),
        ],
        child: MaterialApp(
          theme: AppTheme.light(PortalTheme.contractor),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  saved = await Navigator.of(context).push(
                    MaterialPageRoute<EstimateSaved>(
                      builder: (_) => const EstimateDraftPage(draft: draft),
                    ),
                  );
                },
                child: const Text('OPEN'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('OPEN'));
    await settle(tester);
    final convert = find.text('Convert to job');
    await tester.ensureVisible(convert);
    await settle(tester);
    await tester.tap(convert);
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await settle(tester);
    }

    expect(saved, isNotNull);
    expect(saved!.jobId, isNotNull);
    final (estimate, jobs) = (await tester.runAsync(
      () async => (
        await db.estimatesDao.watchEstimateById(saved!.estimateId).first,
        await JobsRepository(db, Outbox(db), owner).watchAll().first,
      ),
    ))!;
    expect(estimate!.jobId, saved!.jobId);
    expect(jobs, hasLength(1), reason: 'one job, not one per button');
    await unmount(tester);
  });
}

/// The estimates repository as the app builds it: convertToJob reaches the
/// jobs repository through its Ref.
EstimatesRepository estimatesRepo(AppDatabase db) {
  final container = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWith((ref) => db),
      ownerUserIdProvider.overrideWithValue('local_test'),
    ],
  );
  addTearDown(container.dispose);
  return container.read(estimatesRepositoryProvider);
}

/// Drift answers on real time, not the test's fake clock: let it, then draw.
/// pumpAndSettle alone waits out the loading spinner for ten minutes.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle(
    const Duration(milliseconds: 100),
    EnginePhase.sendSemanticsUpdate,
    const Duration(seconds: 5),
  );
}

/// Unmount inside the test, so the timer Drift leaves on closing its
/// streams runs before the test checks for pending timers.
Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await settle(tester);
}
