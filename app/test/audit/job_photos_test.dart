import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/features/jobs/data/job_photo_sync.dart';
import 'package:hometown_workforce/features/jobs/data/job_photos_repository.dart';

/// Records what was asked of it and hands back whatever the test dictates, so
/// the upload contract can be checked without a network or a real file.
class _FakePhotosRepo implements JobPhotosRepository {
  _FakePhotosRepo({this.failOn = const {}});

  final Set<String> failOn;
  final List<String> uploaded = [];

  @override
  Future<Result<String>> upload(
    String jobClientId,
    String localPath, {
    String? kind,
  }) async {
    uploaded.add(localPath);
    if (failOn.contains(localPath)) {
      return const Fail(Failure.network(message: 'offline'));
    }
    return Success('https://cdn.test/${localPath.split('/').last}');
  }

  @override
  Future<Result<List<String>>> list(String jobClientId) async =>
      const Success([]);

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> insertJob({String? photosJson, String remoteId = 'uuid-1'}) {
    final now = DateTime.now();
    return db.upsertJob(
      JobsCompanion.insert(
        ownerUserId: 'owner-1',
        status: JobStatus.pending,
        serviceTitle: 'Fence repair',
        createdAt: now,
        updatedAt: now,
        remoteId: Value(remoteId),
        photoPathsJson: Value(photosJson),
      ),
    );
  }

  group('photo paths', () {
    test('a hosted photo is told apart from a file on the phone', () {
      expect(isHostedPhoto('https://cdn.test/a.jpg'), isTrue);
      expect(isHostedPhoto('http://cdn.test/a.jpg'), isTrue);
      expect(isHostedPhoto('/data/user/0/cache/a.jpg'), isFalse);
      expect(isHostedPhoto('/tmp/https-not-a-url.jpg'), isFalse);
    });

    test('unreadable json degrades to no photos instead of throwing', () {
      expect(decodePhotoPaths(null), isEmpty);
      expect(decodePhotoPaths(''), isEmpty);
      expect(decodePhotoPaths('{not json'), isEmpty);
      expect(decodePhotoPaths('["/a.jpg"]'), ['/a.jpg']);
    });
  });

  group('uploading', () {
    test('a photo on the phone becomes a hosted URL on the job', () async {
      final id = await insertJob(photosJson: jsonEncode(['/cache/before.jpg']));
      final photos = _FakePhotosRepo();

      final count = await JobPhotoSync(db, photos, 'owner-1').push(id);

      expect(count, 1);
      expect(photos.uploaded, ['/cache/before.jpg']);
      expect(decodePhotoPaths((await db.jobById(id))!.photoPathsJson), [
        'https://cdn.test/before.jpg',
      ]);
    });

    test('an already hosted photo is not uploaded twice', () async {
      final id = await insertJob(
        photosJson: jsonEncode(['https://cdn.test/kept.jpg']),
      );
      final photos = _FakePhotosRepo();

      expect(await JobPhotoSync(db, photos, 'owner-1').push(id), 0);
      expect(photos.uploaded, isEmpty);
    });

    test('a photo that fails to upload is kept, never dropped', () async {
      final id = await insertJob(
        photosJson: jsonEncode(['/cache/ok.jpg', '/cache/bad.jpg']),
      );
      final photos = _FakePhotosRepo(failOn: {'/cache/bad.jpg'});

      final count = await JobPhotoSync(db, photos, 'owner-1').push(id);

      expect(count, 1);
      expect(decodePhotoPaths((await db.jobById(id))!.photoPathsJson), [
        'https://cdn.test/ok.jpg',
        '/cache/bad.jpg',
      ]);
    });

    test('a job the server never got is left alone until it syncs', () async {
      final now = DateTime.now();
      final id = await db.upsertJob(
        JobsCompanion.insert(
          ownerUserId: 'owner-1',
          status: JobStatus.pending,
          serviceTitle: 'Not synced yet',
          createdAt: now,
          updatedAt: now,
          photoPathsJson: Value(jsonEncode(['/cache/x.jpg'])),
        ),
      );
      final photos = _FakePhotosRepo();

      expect(await JobPhotoSync(db, photos, 'owner-1').push(id), 0);
      expect(photos.uploaded, isEmpty);
    });

    test('pushAll sweeps jobs mixing hosted and pending photos', () async {
      await insertJob(
        remoteId: 'uuid-done',
        photosJson: jsonEncode(['https://cdn.test/done.jpg']),
      );
      await insertJob(
        remoteId: 'uuid-mixed',
        photosJson: jsonEncode(['https://cdn.test/a.jpg', '/cache/late.jpg']),
      );
      final photos = _FakePhotosRepo();

      await JobPhotoSync(db, photos, 'owner-1').pushAll();

      expect(photos.uploaded, ['/cache/late.jpg']);
    });

    test("another account's jobs are never swept", () async {
      final now = DateTime.now();
      await db.upsertJob(
        JobsCompanion.insert(
          ownerUserId: 'someone-else',
          status: JobStatus.pending,
          serviceTitle: 'Theirs',
          createdAt: now,
          updatedAt: now,
          remoteId: const Value('uuid-theirs'),
          photoPathsJson: Value(jsonEncode(['/cache/theirs.jpg'])),
        ),
      );
      final photos = _FakePhotosRepo();

      await JobPhotoSync(db, photos, 'owner-1').pushAll();

      expect(photos.uploaded, isEmpty);
    });
  });
}
