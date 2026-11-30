import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/features/jobs/data/job_photo_sync.dart';

/// Before-and-after photos, labelled without asking.
///
/// Jason: "Were all going to start adding before and after pics." The fastest
/// way to get that wrong is to ask a contractor holding a phone in someone's
/// back yard to classify each shot. It comes from where the job already
/// stands instead.
void main() {
  group('the label comes from where the job stands', () {
    test('nothing has been done yet, so it is a before', () {
      for (final s in [
        JobStatus.pending,
        JobStatus.estimated,
        JobStatus.scheduled,
      ]) {
        expect(photoKindFor(s), 'before', reason: '$s');
      }
    });

    test('mid-job is a during', () {
      expect(photoKindFor(JobStatus.inProgress), 'during');
    });

    test('finished is an after', () {
      expect(photoKindFor(JobStatus.completed), 'after');
    });

    test('every status resolves to something the server accepts', () {
      const accepted = {'before', 'during', 'after'};
      for (final s in JobStatus.values) {
        expect(accepted, contains(photoKindFor(s)), reason: '$s');
      }
    });
  });

  group('the stored format', () {
    test('photos taken before labels existed still open', () {
      const legacy = '["/cache/a.jpg","https://wfskills.com/storage/b.jpg"]';

      expect(decodePhotoPaths(legacy), [
        '/cache/a.jpg',
        'https://wfskills.com/storage/b.jpg',
      ]);
      expect(decodePhotoEntries(legacy).map((p) => p.kind), [null, null]);
    });

    test('a label survives a round trip', () {
      final json = encodePhotoEntries(const [
        JobPhoto('/cache/a.jpg', kind: 'before'),
        JobPhoto('/cache/b.jpg', kind: 'after'),
      ]);

      expect(decodePhotoEntries(json).map((p) => p.kind), ['before', 'after']);
      expect(decodePhotoPaths(json), ['/cache/a.jpg', '/cache/b.jpg']);
    });

    test('labelled and unlabelled photos coexist on one job', () {
      const mixed = '["/cache/old.jpg",{"p":"/cache/new.jpg","k":"after"}]';

      final entries = decodePhotoEntries(mixed);
      expect(entries.map((p) => p.path), ['/cache/old.jpg', '/cache/new.jpg']);
      expect(entries.map((p) => p.kind), [null, 'after']);
    });

    /// The upload replaces the device path with the hosted URL. A before shot
    /// taken this morning must not become an after because the work finished
    /// before the phone found signal.
    test('the label follows the photo when it becomes a hosted URL', () {
      const local = JobPhoto('/cache/a.jpg', kind: 'before');

      final hosted = local.withPath('https://wfskills.com/storage/a.jpg');

      expect(hosted.kind, 'before');
      expect(hosted.path, 'https://wfskills.com/storage/a.jpg');
    });

    test('a malformed entry is dropped, not thrown', () {
      expect(decodePhotoEntries('["ok",{"no":"path"},42]').length, 1);
      expect(decodePhotoEntries('not json at all'), isEmpty);
      expect(decodePhotoEntries(null), isEmpty);
      expect(decodePhotoEntries(''), isEmpty);
    });

    test('an unlabelled photo stays a bare string on the way out', () {
      expect(
        encodePhotoEntries(const [JobPhoto('/cache/a.jpg')]),
        '["/cache/a.jpg"]',
        reason: 'so a build that never learned about labels can still read it',
      );
    });
  });
  /// The label made it up with the photo and the next pull threw it away, so a
  /// job could never show a before and after on the device that took them.
  group('the label comes back down', () {
    test('a server photo keeps its kind', () {
      const payload = [
        {'url': 'https://wfskills.com/storage/a.jpg', 'kind': 'before'},
        {'url': 'https://wfskills.com/storage/b.jpg', 'kind': 'after'},
      ];

      final merged = [
        for (final p in payload)
          JobPhoto(p['url']!, kind: p['kind']),
      ];

      expect(decodePhotoEntries(encodePhotoEntries(merged)).map((p) => p.kind),
          ['before', 'after']);
    });

    test('a photo the server has no kind for is not invented one', () {
      final merged = [
        const JobPhoto('https://wfskills.com/storage/a.jpg'),
      ];

      expect(decodePhotoEntries(encodePhotoEntries(merged)).single.kind, isNull);
    });
  });

}
