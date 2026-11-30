import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/core/widgets/kpi_ticker_card.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';

import '../helpers/pump_app.dart';

void main() {
  group('dashboardSummaryProvider empty semantics', () {
    late AppDatabase db;
    late JobsRepository repo;
    late ProviderContainer container;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repo = JobsRepository(db, Outbox(db), 'local_test');
      container = ProviderContainer(
        overrides: [jobsRepositoryProvider.overrideWithValue(repo)],
      );
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    Future<DashboardSummary> summary() {
      final sub = container.listen(dashboardSummaryProvider.future, (_, _) {});
      return sub.read().whenComplete(sub.close);
    }

    test('no jobs at all -> isEmpty (getting-started shows)', () async {
      final s = await summary();
      expect(s.totalCount, 0);
      expect(s.upcomingCount, 0);
      expect(s.isEmpty, isTrue);
    });

    test('veteran with only completed jobs -> NOT empty', () async {
      await repo.create(
        serviceTitle: 'Old job',
        status: JobStatus.completed,
        priceMax: 500,
      );

      final s = await summary();
      expect(s.totalCount, 1);
      expect(s.upcomingCount, 0);
      expect(s.estimatedTotal, 0);
      expect(s.isEmpty, isFalse);
    });

    test('only cancelled jobs -> NOT empty', () async {
      await repo.create(
        serviceTitle: 'Cancelled job',
        status: JobStatus.cancelled,
      );

      final s = await summary();
      expect(s.totalCount, 1);
      expect(s.upcomingCount, 0);
      expect(s.isEmpty, isFalse);
    });

    test('completed jobs never leak into upcoming stats', () async {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      await repo.create(
        serviceTitle: 'Done',
        status: JobStatus.completed,
        priceMax: 900,
        scheduledAt: tomorrow,
      );
      await repo.create(
        serviceTitle: 'Upcoming',
        priceMax: 250,
        scheduledAt: tomorrow,
      );

      final s = await summary();
      expect(s.totalCount, 2);
      expect(s.upcomingCount, 1);
      expect(s.estimatedTotal, 250);
      expect(s.weekByDay[1].count, 1);
      expect(s.isEmpty, isFalse);
    });

    test('job scheduled today counts for todayCount', () async {
      await repo.create(
        serviceTitle: 'Today',
        scheduledAt: DateTime.now(),
      );

      final s = await summary();
      expect(s.todayCount, 1);
      expect(s.weekByDay.first.count, 1);
    });
  });

  group('KpiTickerCard tap-through (earnings entry point)', () {
    testWidgets('onTap fires when provided', (tester) async {
      var taps = 0;
      await tester.pumpApp(
        KpiTickerCard(
          label: 'Paid',
          value: r'$120',
          onTap: () => taps++,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(KpiTickerCard));
      expect(taps, 1);
      expect(find.byType(InkWell), findsOneWidget);
    });

    testWidgets('renders without ripple when onTap is null', (tester) async {
      await tester.pumpApp(
        const KpiTickerCard(label: 'Paid', value: r'$120'),
      );
      await tester.pumpAndSettle();

      expect(find.byType(InkWell), findsNothing);
      expect(find.text('PAID'), findsOneWidget);
    });
  });
}
