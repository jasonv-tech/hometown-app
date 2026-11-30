import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';

void main() {
  late AppDatabase db;
  late JobsRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = JobsRepository(db, Outbox(db), 'local_test');
  });

  tearDown(() => db.close());

  test('create writes to Drift and enqueues one outbox entry', () async {
    final result = await repo.create(serviceTitle: 'Pool deep clean');

    expect(result, isA<Success<int>>());
    final jobs = await repo.watchAll().first;
    expect(jobs, hasLength(1));
    expect(jobs.single.serviceTitle, 'Pool deep clean');
    // No date → a pending lead, not "Scheduled" (create() defaults to
    // scheduled, but a dateless job must read Pending).
    expect(jobs.single.status, JobStatus.pending);

    final pending = await db.pendingOutbox();
    expect(pending, hasLength(1));
    expect(pending.single.operation, 'job.create');
  });

  test('upcoming excludes completed jobs; markDone moves it out', () async {
    await repo.create(serviceTitle: 'Lawn mow');
    final job = (await repo.watchAll().first).single;

    expect(await repo.watchUpcoming().first, hasLength(1));

    final done = await repo.markDone(job);
    expect(done, isA<Success<Unit>>());

    expect(await repo.watchUpcoming().first, isEmpty);
    final all = await repo.watchAll().first;
    expect(all.single.status, JobStatus.completed);
    expect(all.single.completedAt, isNotNull);
  });

  test('count and atCap reflect stored jobs', () async {
    expect(await repo.count(), 0);
    expect(await repo.atCap(), isFalse);
    await repo.create(serviceTitle: 'Job A');
    await repo.create(serviceTitle: 'Job B');
    expect(await repo.count(), 2);
  });

  test('a pending lead given a time is promoted to scheduled (create)', () async {
    // Jason: a booked job that still read "Pending" (grey) on the card. A time
    // means it's a real appointment, so pending must not survive with one.
    await repo.create(
      serviceTitle: 'Gutter guards',
      status: JobStatus.pending,
      scheduledAt: DateTime(2026, 7, 17, 8),
    );
    final job = (await repo.watchAll().first).single;
    expect(job.status, JobStatus.scheduled);
    expect(job.scheduledAt, isNotNull);
  });

  test('editing a pending lead to add a time promotes it (update)', () async {
    await repo.create(serviceTitle: 'Gutter guards', status: JobStatus.pending);
    final lead = (await repo.watchAll().first).single;
    expect(lead.status, JobStatus.pending);

    await repo.update(lead.copyWith(scheduledAt: Value(DateTime(2026, 7, 17, 8))));

    final job = (await repo.watchAll().first).single;
    expect(job.status, JobStatus.scheduled, reason: 'has a time now');
  });

  test('a pending lead with no time stays pending', () async {
    await repo.create(serviceTitle: 'Lead', status: JobStatus.pending);
    expect((await repo.watchAll().first).single.status, JobStatus.pending);
  });

  test('a dateless job is a pending lead, not scheduled (create default)', () async {
    // create() defaults status to scheduled; without a date the job must still
    // read "Pending", never "Scheduled" with no date on the card.
    await repo.create(serviceTitle: 'Fence repair');
    final job = (await repo.watchAll().first).single;
    expect(job.status, JobStatus.pending);
    expect(job.scheduledAt, isNull);
  });

  test("clearing a scheduled job's time demotes it to pending (update)", () async {
    await repo.create(
      serviceTitle: 'Job',
      scheduledAt: DateTime(2026, 7, 17, 8),
    );
    final scheduled = (await repo.watchAll().first).single;
    expect(scheduled.status, JobStatus.scheduled);

    await repo.update(scheduled.copyWith(scheduledAt: const Value(null)));

    final job = (await repo.watchAll().first).single;
    expect(job.status, JobStatus.pending, reason: 'no time anymore');
  });

  test('a completed job with a time is left completed, not scheduled', () async {
    await repo.create(
      serviceTitle: 'Done job',
      status: JobStatus.completed,
      scheduledAt: DateTime(2026, 7, 17, 8),
    );
    expect((await repo.watchAll().first).single.status, JobStatus.completed);
  });

  test('delete removes the job and enqueues a delete op', () async {
    await repo.create(serviceTitle: 'Gutter clean');
    final job = (await repo.watchAll().first).single;

    await repo.delete(job);

    expect(await repo.watchAll().first, isEmpty);
    final ops = (await db.pendingOutbox()).map((e) => e.operation).toList();
    expect(ops, contains('job.delete'));
  });
}
