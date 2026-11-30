import 'package:drift/drift.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:hometown_workforce/features/jobs/data/job_photo_sync.dart';
import 'package:hometown_workforce/features/jobs/data/job_photos_repository.dart';
import 'package:hometown_workforce/features/jobs/data/job_task.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'job_task_photo_sync.g.dart';

/// Moves a punch-list task's photo off the phone and into the account.
///
/// It looks like [JobPhotoSync], but with one load-bearing difference. A job
/// photo is owned server-side by a JobPhoto relation, so uploading it and
/// rewriting the local row is enough — the server already has the file. A
/// **task** photo's URL lives inline in the job's `tasks` JSON with no relation,
/// so after uploading we must push the row back up: we go through
/// [JobsRepository.update], which bumps `updated_at_ms` and re-enqueues a
/// jobUpdate carrying the hosted URLs. Skip that and the server keeps a dead
/// device path forever, and a new phone shows a broken thumbnail.
///
/// Every step is safe to repeat: a path that fails to upload (offline, or the
/// job isn't on the server yet) stays local and is retried by the next
/// [pushAll], so nothing is dropped.
class JobTaskPhotoSync {
  JobTaskPhotoSync(this._db, this._jobs, this._photos, this._ownerUserId);

  final AppDatabase _db;
  final JobsRepository _jobs;
  final JobPhotosRepository _photos;
  final String _ownerUserId;

  static bool _isPending(JobTask t) =>
      t.photo != null && !isHostedPhoto(t.photo!);

  /// Uploads the pending task photos of one job. Returns how many were hosted.
  Future<int> push(int jobId) async {
    final job = await _db.jobById(jobId);
    if (job == null || job.remoteId == null) return 0;

    final tasks = decodeTasks(job.tasksJson);
    if (!tasks.any(_isPending)) return 0;

    final result = <JobTask>[];
    var uploaded = 0;
    for (final task in tasks) {
      if (!_isPending(task)) {
        result.add(task);
        continue;
      }
      final res = await _photos.upload(job.remoteId!, task.photo!);
      res.fold(
        (url) {
          result.add(task.copyWith(photo: url));
          uploaded++;
        },
        // Keep the local path: it still previews, and the next pass retries.
        (_) => result.add(task),
      );
    }

    if (uploaded > 0) {
      // Persist + re-enqueue via the repository so the hosted URLs reach the
      // server's tasks column (see the class doc — this is the divergence from
      // JobPhotoSync). update() stamps a fresh updated_at_ms, so the pull's
      // last-write-wins guard won't clobber these URLs before they upload.
      await _jobs.update(
        job.copyWith(tasksJson: Value(encodeTasks(result))),
      );
    }
    return uploaded;
  }

  /// Catches up every job still holding local task photos (called after a sync,
  /// so photos attached offline land as soon as there's a connection).
  Future<void> pushAll() async {
    final jobs = await _db.jobsWithTasks(_ownerUserId);
    for (final job in jobs) {
      if (!decodeTasks(job.tasksJson).any(_isPending)) continue;
      try {
        await push(job.id);
      } on Object catch (e, st) {
        Log.e('jobTaskPhotoSync.pushAll job=${job.id}', error: e, stackTrace: st);
      }
    }
  }
}

@riverpod
JobTaskPhotoSync jobTaskPhotoSync(Ref ref) => JobTaskPhotoSync(
      ref.watch(appDatabaseProvider),
      ref.watch(jobsRepositoryProvider),
      ref.watch(jobPhotosRepositoryProvider),
      ref.watch(ownerUserIdProvider),
    );
