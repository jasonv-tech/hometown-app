import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';

/// The hero card contradicted itself.
///
/// Jason's dashboard read "$1,955 · 6 Upcoming jobs" directly above "All clear
/// · No jobs scheduled yet". Both halves were right about their own rule and
/// wrong together: the two big numbers counted by status alone, so six jobs
/// from July that he had finished but never closed out still read as pipeline,
/// while the live line underneath went by date and correctly found nothing.
void main() {
  late AppDatabase db;
  const owner = 'owner-1';
  final today = DateTime(2026, 8, 17, 9);

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> addJob({
    required JobStatus status,
    DateTime? at,
    double? priceMax,
    String title = 'Job',
  }) async {
    await db
        .into(db.jobs)
        .insert(
          JobsCompanion.insert(
            ownerUserId: owner,
            status: status,
            serviceTitle: title,
            scheduledAt: Value(at),
            priceMax: Value(priceMax),
            createdAt: today,
            updatedAt: today,
          ),
        );
  }

  /// The summary provider's arithmetic, run against real rows.
  Future<DashboardSummary> summarise() async {
    final jobs = await db.watchJobs(owner).first;
    return summariseJobs(jobs, today);
  }

  test(
    'a job whose date has passed is not upcoming and not pipeline',
    () async {
      await addJob(
        status: JobStatus.scheduled,
        at: DateTime(2026, 7, 7, 14),
        priceMax: 175,
        title: 'Punch list',
      );

      final s = await summarise();

      expect(s.upcomingCount, 0, reason: 'July work is not upcoming in August');
      expect(s.estimatedTotal, 0);
      expect(s.overdueCount, 1, reason: 'but it must not disappear either');
    },
  );

  test("Jason's six stale jobs stop inflating the pipeline", () async {
    // The exact set from his account, and the exact total the card showed.
    const prices = [175.0, 300.0, 350.0, 300.0, 400.0, 430.0];
    for (final (i, p) in prices.indexed) {
      await addJob(
        status: JobStatus.scheduled,
        at: DateTime(2026, 7, 7).add(Duration(days: i * 5)),
        priceMax: p,
      );
    }

    final s = await summarise();

    expect(s.upcomingCount, 0);
    expect(s.estimatedTotal, 0);
    expect(s.overdueCount, 6);
  });

  test('work still ahead is counted, with its money', () async {
    await addJob(
      status: JobStatus.scheduled,
      at: DateTime(2026, 8, 20, 9),
      priceMax: 500,
    );
    await addJob(
      status: JobStatus.inProgress,
      at: DateTime(2026, 8, 19, 9),
      priceMax: 250,
    );

    final s = await summarise();

    expect(s.upcomingCount, 2);
    expect(s.estimatedTotal, 750);
    expect(s.overdueCount, 0);
  });

  test('a job earlier today still counts as today, not overdue', () async {
    // The live line calls this "running"; the counters must agree rather than
    // quietly writing off the morning's work at lunchtime.
    await addJob(
      status: JobStatus.scheduled,
      at: DateTime(2026, 8, 17, 8),
      priceMax: 120,
    );

    final s = await summarise();

    expect(s.upcomingCount, 1);
    expect(s.todayCount, 1);
    expect(s.overdueCount, 0);
  });

  test(
    'completed and cancelled work is neither upcoming nor overdue',
    () async {
      await addJob(
        status: JobStatus.completed,
        at: DateTime(2026, 7),
        priceMax: 900,
      );
      await addJob(
        status: JobStatus.cancelled,
        at: DateTime(2026, 7, 2),
        priceMax: 900,
      );

      final s = await summarise();

      expect(s.upcomingCount, 0);
      expect(s.estimatedTotal, 0);
      expect(
        s.overdueCount,
        0,
        reason: 'a closed job needs nothing from anyone',
      );
    },
  );

  test('an undated lead is not called a scheduled job', () async {
    await addJob(status: JobStatus.pending, priceMax: 400);

    final s = await summarise();

    expect(s.upcomingCount, 0, reason: 'nothing is on the calendar');
    expect(s.overdueCount, 0, reason: 'and nothing is late either');
    expect(s.totalCount, 1, reason: 'it still exists in the job list');
  });

  // Jason: "Pending jobs: jobs that are still waiting for an assigned date.
  // This way contractors know, they need to check back on these periodically."
  // Before this they were counted nowhere, so the one screen a contractor
  // checks each morning could not tell them there was anything to chase.
  test('an undated lead is counted as pending, with its money', () async {
    await addJob(status: JobStatus.pending, priceMax: 400);
    await addJob(status: JobStatus.pending, priceMax: 250);

    final s = await summarise();

    expect(s.pendingCount, 2);
    expect(s.pendingTotal, 650);
  });

  test('pending money never double-counts as pipeline', () async {
    await addJob(status: JobStatus.pending, priceMax: 400);
    await addJob(
      status: JobStatus.scheduled,
      at: DateTime(2026, 8, 20, 9),
      priceMax: 1000,
    );

    final s = await summarise();

    expect(s.upcomingCount, 1);
    expect(s.estimatedTotal, 1000, reason: 'the dated job, and only it');
    expect(s.pendingCount, 1);
    expect(s.pendingTotal, 400, reason: 'the undated one, and only it');
  });

  test('an overdue job is not pending, it is late', () async {
    await addJob(
      status: JobStatus.scheduled,
      at: DateTime(2026, 7, 7, 14),
      priceMax: 800,
    );

    final s = await summarise();

    expect(s.overdueCount, 1);
    expect(
      s.pendingCount,
      0,
      reason: 'it has a date; it just went by. Nothing to chase for a date.',
    );
    expect(s.pendingTotal, 0);
  });

  test('closed work is not pending either', () async {
    await addJob(status: JobStatus.completed, priceMax: 900);
    await addJob(status: JobStatus.cancelled, priceMax: 900);

    final s = await summarise();

    expect(s.pendingCount, 0);
    expect(s.pendingTotal, 0);
  });
}
