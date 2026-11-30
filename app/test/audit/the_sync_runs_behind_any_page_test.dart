// A failing widget test here otherwise waits out ten minutes on Drift's close.
@Timeout(Duration(seconds: 45))
library;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/services/connectivity_service.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/core/sync/sync_coordinator.dart';
import 'package:hometown_workforce/core/sync/sync_operation.dart';
import 'package:hometown_workforce/core/sync/sync_runs_behind_pages.dart';
import 'package:hometown_workforce/core/sync/sync_status.dart';

/// On 9-oct, in the emulator: an invoice saved on its own page sat in the
/// outbox with no attempt until the pro went back to Today; the job saved
/// over Today went up at once. The only listener of the outbox count was the
/// sync dot on Today, and Riverpod pauses what nothing on screen listens to.
///
/// What the test can see without a network: a write wakes the coordinator,
/// which, signed out here, settles on "paused: signed_out". Unwoken, it stays
/// idle.
void main() {
  late AppDatabase db;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(
    () => db.close().timeout(const Duration(seconds: 2), onTimeout: () {}),
  );

  Future<void> realTime(WidgetTester tester, Duration d) async {
    await tester.runAsync(() => Future<void>.delayed(d));
    await tester.pump(d);
  }

  /// Today with its sync dot, a page pushed over it, and a write made there.
  Future<SyncStatus> writeOnAPageOverToday(
    WidgetTester tester, {
    required bool fromTheRoot,
  }) async {
    final today = Consumer(
      builder: (context, ref, _) {
        // What the sync dot watches.
        final pending = ref.watch(pendingSyncCountProvider).value ?? 0;
        return Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const Scaffold(body: Text('INVOICE PAGE')),
              ),
            ),
            child: Text('TODAY $pending'),
          ),
        );
      },
    );
    late ProviderContainer container;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWith((ref) => db),
          isOnlineProvider.overrideWithValue(true),
          isSignedInProvider.overrideWithValue(false),
        ],
        child: Builder(
          builder: (context) {
            container = ProviderScope.containerOf(context);
            final app = MaterialApp(home: today);
            return fromTheRoot ? SyncRunsBehindPages(child: app) : app;
          },
        ),
      ),
    );
    // The coordinator as the app has it after sign-in: built, idle.
    container.read(syncCoordinatorProvider);
    await realTime(tester, const Duration(milliseconds: 50));
    await tester.tap(find.text('TODAY 0'));
    await tester.pumpAndSettle();
    expect(find.text('INVOICE PAGE'), findsOneWidget);

    await tester.runAsync(
      () => Outbox(db).enqueue(SyncOperation.invoiceCreate, {
        'client_id': '7bd62103-ae17-4151-899d-d0e08f993c00',
      }),
    );
    for (var i = 0; i < 6; i++) {
      await realTime(tester, const Duration(milliseconds: 600));
    }
    final status = container.read(syncCoordinatorProvider);
    await tester.pumpWidget(const SizedBox.shrink());
    await realTime(tester, const Duration(milliseconds: 50));
    return status;
  }

  testWidgets('a write on a page over Today wakes the sync', (tester) async {
    final status = await writeOnAPageOverToday(tester, fromTheRoot: true);
    expect(status, const SyncStatus.paused(reason: 'signed_out'));
  });

  testWidgets('without the root listening, it slept (the bug)', (tester) async {
    final status = await writeOnAPageOverToday(tester, fromTheRoot: false);
    expect(status, const SyncStatus.idle());
  });
}
