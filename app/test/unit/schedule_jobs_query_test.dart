import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';

/// The calendar used to read from `watchUpcomingJobs`, which hides completed
/// work and stops at twenty rows. On a dashboard that is right; on a calendar
/// it meant the grey "completed" block could never be drawn — the status
/// filter offered it and always came back empty — and a busy month was
/// silently cut off. These lock the calendar's own query to what it draws.
void main() {
  late AppDatabase db;
  const owner = 'owner-1';

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> addJob({
    required String title,
    required JobStatus status,
    DateTime? at,
    String ownerUserId = owner,
  }) async {
    final now = DateTime(2026, 8, 12, 9);
    await db
        .into(db.jobs)
        .insert(
          JobsCompanion.insert(
            ownerUserId: ownerUserId,
            status: status,
            serviceTitle: title,
            scheduledAt: Value(at),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  test('a completed job still reaches the calendar', () async {
    await addJob(
      title: 'Kitchen faucet replacement',
      status: JobStatus.completed,
      at: DateTime(2026, 8, 11, 9),
    );

    final rows = await db.watchScheduleJobs(owner).first;

    expect(rows.map((j) => j.serviceTitle), ['Kitchen faucet replacement']);
  });

  test(
    'a cancelled job does not, because it no longer holds its hour',
    () async {
      await addJob(
        title: 'Cancelled gutter run',
        status: JobStatus.cancelled,
        at: DateTime(2026, 8, 11, 14),
      );
      await addJob(
        title: 'Fence repair',
        status: JobStatus.scheduled,
        at: DateTime(2026, 8, 11, 15),
      );

      final rows = await db.watchScheduleJobs(owner).first;

      expect(rows.map((j) => j.serviceTitle), ['Fence repair']);
    },
  );

  test('a busy month is not truncated at twenty jobs', () async {
    for (var i = 0; i < 34; i++) {
      await addJob(
        title: 'Job $i',
        status: JobStatus.scheduled,
        at: DateTime(2026, 8, 1, 8).add(Duration(hours: i * 6)),
      );
    }

    final rows = await db.watchScheduleJobs(owner).first;

    expect(rows, hasLength(34));
    // The dashboard query is the one that caps; it must keep doing so.
    expect(await db.watchUpcomingJobs(owner).first, hasLength(20));
  });

  test("another contractor's work never leaks in", () async {
    await addJob(title: 'Mine', status: JobStatus.scheduled);
    await addJob(
      title: 'Theirs',
      status: JobStatus.scheduled,
      ownerUserId: 'owner-2',
    );

    final rows = await db.watchScheduleJobs(owner).first;

    expect(rows.map((j) => j.serviceTitle), ['Mine']);
  });
}
