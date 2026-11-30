import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:hometown_workforce/features/jobs/data/job_photos_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'job_photo_sync.g.dart';

/// Whether a stored photo reference is already hosted or still only a path into
/// the phone's cache.
bool isHostedPhoto(String path) =>
    path.startsWith('http://') || path.startsWith('https://');

/// Moves job photos off the phone and into the account.
///
/// A job row syncs on its own, but a photo is a file: what the camera hands
/// back is a path into a cache the OS can clear, and it means nothing on
/// another device. So each local path is uploaded and then *replaced* in the
/// row by its hosted URL, which is what makes photos survive a reinstall.
///
/// Every step is safe to repeat: paths that fail (offline, or the job itself
/// hasn't reached the server yet) stay local and are retried by the next
/// [pushAll], so nothing is ever dropped on the floor.
class JobPhotoSync {
  JobPhotoSync(this._db, this._photos, this._ownerUserId);

  final AppDatabase _db;
  final JobPhotosRepository _photos;
  final String _ownerUserId;

  /// Uploads the pending photos of one job. Returns how many were hosted.
  Future<int> push(int jobId) async {
    final job = await _db.jobById(jobId);
    if (job == null || job.remoteId == null) return 0;

    final photos = decodePhotoEntries(job.photoPathsJson);
    if (!photos.any((p) => !isHostedPhoto(p.path))) return 0;

    final result = <JobPhoto>[];
    var uploaded = 0;
    for (final photo in photos) {
      if (isHostedPhoto(photo.path)) {
        result.add(photo);
        continue;
      }
      // The label rides up with the file. It was decided when the photo was
      // taken, from where the job stood at that moment, and by the time this
      // runs the job may well have moved on — a before shot taken this morning
      // must not become an after just because the work finished before the
      // phone found signal.
      final res = await _photos.upload(job.remoteId!, photo.path, kind: photo.kind);
      res.fold(
        (url) {
          result.add(photo.withPath(url));
          uploaded++;
        },
        // Keep the local path: it still previews, and the next pass retries.
        (_) => result.add(photo),
      );
    }

    if (uploaded > 0) {
      await _db.upsertJob(
        job
            .copyWith(photoPathsJson: Value(encodePhotoEntries(result)))
            .toCompanion(true),
      );
    }
    return uploaded;
  }

  /// Catches up every job still holding local photos (called after a sync, so
  /// photos taken offline land as soon as there's a connection).
  Future<void> pushAll() async {
    final jobs = await _db.jobsWithPhotos(_ownerUserId);
    for (final job in jobs) {
      if (!decodePhotoPaths(job.photoPathsJson).any((p) => !isHostedPhoto(p))) {
        continue;
      }
      try {
        await push(job.id);
      } on Object catch (e, st) {
        Log.e('jobPhotoSync.pushAll job=${job.id}', error: e, stackTrace: st);
      }
    }
  }
}

/// One photo on a job: where it lives, and which end of the work it shows.
///
/// [kind] is null for every photo taken before the app learned to label them,
/// and for anything it could not place. The server treats an unlabelled photo
/// as a plain reference shot, which is what all of them used to be.
class JobPhoto {
  const JobPhoto(this.path, {this.kind});

  final String path;
  final String? kind;

  JobPhoto withPath(String next) => JobPhoto(next, kind: kind);

  Object toJson() => kind == null ? path : {'p': path, 'k': kind};
}

/// Which end of the work a photo taken right now is showing.
///
/// Jason's team is about to start doing before-and-afters on every job, and
/// the fastest way to get that wrong is to ask them. A contractor holding a
/// phone in someone's back yard will not stop to classify a photo, and a
/// picker they have to dismiss is a picker they will learn to dismiss without
/// reading.
///
/// So it comes from where the job already stands. They are photographing the
/// mess before they start, the work while they are in it, and the result when
/// they are done — the app knows which of those is true. A wrong guess costs
/// one tap to fix; asking costs a tap every single time.
String photoKindFor(JobStatus status) => switch (status) {
      JobStatus.completed => 'after',
      JobStatus.inProgress => 'during',
      // Pending, estimated, scheduled: the job has not been touched yet, so
      // anything photographed is what they are being asked to fix.
      _ => 'before',
    };

/// Photos with their labels.
///
/// The stored list holds bare strings from before labels existed and objects
/// since, and both keep working: a job photographed last month still opens,
/// and nothing had to be migrated to make it. Anything unreadable is dropped
/// rather than crashing a job detail screen over a malformed entry.
List<JobPhoto> decodePhotoEntries(String? json) {
  if (json == null || json.isEmpty) return const [];
  try {
    return [
      for (final e in jsonDecode(json) as List)
        if (e is String)
          JobPhoto(e)
        else if (e is Map && e['p'] is String)
          JobPhoto(e['p'] as String, kind: e['k'] as String?),
    ];
  } on Object {
    return const [];
  }
}

String encodePhotoEntries(List<JobPhoto> photos) =>
    jsonEncode([for (final p in photos) p.toJson()]);

/// Just the paths, in order. Every screen that only needs somewhere to point
/// an Image at reads this and never has to know labels exist.
List<String> decodePhotoPaths(String? json) =>
    [for (final p in decodePhotoEntries(json)) p.path];

@riverpod
JobPhotoSync jobPhotoSync(Ref ref) => JobPhotoSync(
      ref.watch(appDatabaseProvider),
      ref.watch(jobPhotosRepositoryProvider),
      ref.watch(ownerUserIdProvider),
    );
