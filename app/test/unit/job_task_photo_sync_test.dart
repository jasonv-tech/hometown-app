import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/features/jobs/data/job_photos_repository.dart';
import 'package:hometown_workforce/features/jobs/data/job_task.dart';
import 'package:hometown_workforce/features/jobs/data/job_task_photo_sync.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';

/// The load-bearing difference from JobPhotoSync: a task photo's URL lives
/// inline in the tasks JSON with no server relation, so after uploading, the
/// sync MUST re-enqueue a jobUpdate carrying the hosted URL. Skip that and the
/// server keeps a dead device path and a new phone shows a broken thumbnail.
class _FakePhotos implements JobPhotosRepository {
  _FakePhotos({this.fail = false});

  final bool fail;
  int uploadCalls = 0;

  @override
  Future<Result<String>> upload(
    String jobClientId,
    String localPath, {
    String? kind,
  }) async {
    uploadCalls++;
    if (fail) {
      return const Fail(Failure.network(message: 'offline'));
    }
    return const Success('https://cdn.test/hosted.jpg');
  }

  @override
  Future<Result<List<String>>> list(String jobClientId) async =>
      const Success([]);
}

void main() {
  late AppDatabase db;
  late JobsRepository jobs;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    jobs = JobsRepository(db, Outbox(db), 'local_test');
  });
  tearDown(() => db.close());

  Future<int> seedJobWithTasks(List<JobTask> tasks) async {
    final res = await jobs.create(serviceTitle: 'Turnover', tasks: tasks);
    return (res as Success<int>).value;
  }

  test('a local task photo is uploaded and its hosted URL re-enqueued',
      () async {
    final photos = _FakePhotos();
    final sync = JobTaskPhotoSync(db, jobs, photos, 'local_test');

    final id = await seedJobWithTasks(const [
      JobTask(id: 'a', title: 'Patch drywall', photo: '/cache/a.jpg'),
    ]);
    final before = (await db.jobById(id))!.updatedAt;

    final uploaded = await sync.push(id);

    expect(uploaded, 1);
    expect(photos.uploadCalls, 1);

    final job = (await db.jobById(id))!;
    expect(decodeTasks(job.tasksJson).single.photo, 'https://cdn.test/hosted.jpg');
    expect(
      job.updatedAt.isBefore(before),
      isFalse,
      reason: 'updatedAt must be bumped so the pull guard protects the URL',
    );

    final updates = (await db.pendingOutbox())
        .where((e) => e.operation == 'job.update')
        .toList();
    expect(updates, hasLength(1), reason: 'the hosted URL must ride a jobUpdate');
    expect(updates.single.payloadJson, contains('https://cdn.test/hosted.jpg'));
  });

  test('an already-hosted task photo is skipped (idempotent)', () async {
    final photos = _FakePhotos();
    final sync = JobTaskPhotoSync(db, jobs, photos, 'local_test');

    final id = await seedJobWithTasks(const [
      JobTask(id: 'a', title: 'Done', photo: 'https://cdn.test/already.jpg'),
    ]);

    final uploaded = await sync.push(id);

    expect(uploaded, 0);
    expect(photos.uploadCalls, 0);
    final updates = (await db.pendingOutbox())
        .where((e) => e.operation == 'job.update');
    expect(updates, isEmpty, reason: 'nothing changed, nothing to re-send');
  });

  test('a failed upload keeps the local path and re-enqueues nothing',
      () async {
    final photos = _FakePhotos(fail: true);
    final sync = JobTaskPhotoSync(db, jobs, photos, 'local_test');

    final id = await seedJobWithTasks(const [
      JobTask(id: 'a', title: 'Patch drywall', photo: '/cache/a.jpg'),
    ]);

    final uploaded = await sync.push(id);

    expect(uploaded, 0);
    final job = (await db.jobById(id))!;
    expect(decodeTasks(job.tasksJson).single.photo, '/cache/a.jpg',
        reason: 'the local path survives so the next pass retries');
    final updates = (await db.pendingOutbox())
        .where((e) => e.operation == 'job.update');
    expect(updates, isEmpty);
  });

  test('only the pending photo uploads; a hosted sibling is preserved',
      () async {
    final photos = _FakePhotos();
    final sync = JobTaskPhotoSync(db, jobs, photos, 'local_test');

    final id = await seedJobWithTasks(const [
      JobTask(id: 'a', title: 'Kept', photo: 'https://cdn.test/keep.jpg'),
      JobTask(id: 'b', title: 'New', photo: '/cache/b.jpg'),
    ]);

    final uploaded = await sync.push(id);

    expect(uploaded, 1);
    expect(photos.uploadCalls, 1);
    final tasks = decodeTasks((await db.jobById(id))!.tasksJson);
    expect(tasks[0].photo, 'https://cdn.test/keep.jpg');
    expect(tasks[1].photo, 'https://cdn.test/hosted.jpg');
  });
}
