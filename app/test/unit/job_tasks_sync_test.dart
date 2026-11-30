import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/core/sync/pull_worker.dart';
import 'package:hometown_workforce/features/jobs/data/job_task.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';

/// The punch list is stored inline and synced whole-row, so the two fragile
/// spots are the pull-time merge (cloud wins, but a photo taken offline must
/// survive) and the 18→19 column migration for the 80 live users.
void main() {
  group('mergeTasksJson', () {
    JobTask task(String id, {bool done = false, String? photo}) =>
        JobTask(id: id, title: 'T-$id', done: done, photo: photo);

    List<Map<String, dynamic>> wire(List<JobTask> tasks) =>
        [for (final t in tasks) t.toJson()];

    test('the server list wins on which tasks exist and their state', () {
      final local = encodeTasks([task('a'), task('gone')]);
      final remote = wire([task('a', done: true), task('b')]);

      final merged = decodeTasks(mergeTasksJson(remote, local));

      expect(merged.map((t) => t.id), ['a', 'b']);
      expect(merged.firstWhere((t) => t.id == 'a').done, isTrue);
    });

    test('a payload with no tasks list leaves the local list untouched', () {
      final local = encodeTasks([task('a')]);
      expect(mergeTasksJson(null, local), local);
      expect(mergeTasksJson('not a list', local), local);
    });

    test('a photo taken offline survives the server null on the same id', () {
      final local = encodeTasks([task('a', photo: '/cache/local.jpg')]);
      final remote = wire([task('a')]); // server has no photo yet

      final merged = decodeTasks(mergeTasksJson(remote, local));

      expect(merged.single.photo, '/cache/local.jpg');
    });

    test('the hosted URL from the server replaces the pending local path', () {
      final local = encodeTasks([task('a', photo: '/cache/local.jpg')]);
      final remote = wire([task('a', photo: 'https://cdn.test/a.jpg')]);

      final merged = decodeTasks(mergeTasksJson(remote, local));

      expect(merged.single.photo, 'https://cdn.test/a.jpg');
    });

    test('an empty server list clears the punch list', () {
      final local = encodeTasks([task('a'), task('b')]);
      expect(mergeTasksJson(const [], local), isNull);
    });
  });

  group('repository enqueues the punch list', () {
    late AppDatabase db;
    late JobsRepository repo;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repo = JobsRepository(db, Outbox(db), 'local_test');
    });
    tearDown(() => db.close());

    test('create stores tasks and sends them in the outbox payload', () async {
      await repo.create(
        serviceTitle: 'Turnover clean',
        tasks: const [
          JobTask(id: 'a', title: 'Patch drywall', section: 'Kitchen'),
        ],
      );

      final job = (await repo.watchAll().first).single;
      expect(decodeTasks(job.tasksJson).single.title, 'Patch drywall');

      final entry = (await db.pendingOutbox())
          .firstWhere((e) => e.operation == 'job.create');
      final payload = jsonDecode(entry.payloadJson) as Map<String, dynamic>;
      final tasks = (payload['tasks'] as List).cast<Map<String, dynamic>>();
      expect(tasks.single['title'], 'Patch drywall');
      expect(tasks.single['section'], 'Kitchen');
    });

    test('update re-sends the current punch list', () async {
      await repo.create(
        serviceTitle: 'Turnover clean',
        tasks: const [JobTask(id: 'a', title: 'Caulk tub')],
      );
      final job = (await repo.watchAll().first).single;

      final updated = job.copyWith(
        tasksJson: Value(
          encodeTasks(const [JobTask(id: 'a', title: 'Caulk tub', done: true)]),
        ),
      );
      await repo.update(updated);

      final entry = (await db.pendingOutbox())
          .lastWhere((e) => e.operation == 'job.update');
      final payload = jsonDecode(entry.payloadJson) as Map<String, dynamic>;
      final tasks = (payload['tasks'] as List).cast<Map<String, dynamic>>();
      expect(tasks.single['done'], isTrue);
    });
  });

  test('migrating 18→19 adds tasks without losing existing jobs', () async {
    final dir = Directory.systemTemp.createTempSync('wf_migrate');
    final file = File('${dir.path}/app.sqlite');
    addTearDown(() => dir.deleteSync(recursive: true));

    // Stand up the current schema, seed a job, then roll the DB back to v18 by
    // dropping the new column and rewinding the version — a faithful "before".
    final before = AppDatabase.forTesting(NativeDatabase(file));
    final id = await before.upsertJob(
      JobsCompanion.insert(
        ownerUserId: 'local_test',
        status: JobStatus.scheduled,
        serviceTitle: 'Existing job',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
    // Every column added after 18, not just this feature's. Dropping only
    // tasks_json left a "v18" database that still had later columns in it, so
    // the next migration to be written failed here on a duplicate column —
    // a broken test rather than a broken migration, and confusing in exactly
    // the wrong direction.
    await before.customStatement('ALTER TABLE jobs DROP COLUMN tasks_json');
    await before.customStatement(
      'ALTER TABLE chat_messages DROP COLUMN is_internal',
    );
    await before.customStatement('PRAGMA user_version = 18');
    await before.close();

    // Reopening replays every step from 18, which must add the columns back
    // and keep the row intact.
    final after = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(after.close);

    final job = await after.jobById(id);
    expect(job, isNotNull);
    expect(job!.serviceTitle, 'Existing job', reason: 'the row survived');
    expect(job.tasksJson, isNull, reason: 'new column starts empty');

    await after.upsertJob(
      job.copyWith(
        tasksJson: Value(encodeTasks(const [JobTask(id: 'x', title: 'New')])),
      ).toCompanion(true),
    );
    final reread = await after.jobById(id);
    expect(decodeTasks(reread!.tasksJson).single.title, 'New');
  });
}
