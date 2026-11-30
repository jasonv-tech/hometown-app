import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/sync/outbox_bodies.dart';

/// The job body is an allowlist, so a field the repository enqueues but the
/// mapper doesn't name never leaves the phone. `duration_minutes` was missing:
/// the server stored null, the next pull wrote that null back over the local
/// row, and the calendar fell to its 1-hour default. Jason's 4-hour jobs drew
/// 1-hour blocks. `completed_at` had the same hole.
void main() {
  Map<String, dynamic> payload({int? duration, String? completedAt}) => {
    'client_id': 'job-1',
    'customer_client_id': null,
    'service_title': 'Roof repair',
    'status': 'scheduled',
    'service_description': null,
    'scheduled_at': '2026-08-07T14:00:00.000Z',
    'duration_minutes': duration,
    'completed_at': completedAt,
    'address': null,
    'price_min': null,
    'price_max': null,
    'notes': null,
    'tasks': const <Map<String, dynamic>>[],
    'updated_at_ms': 1,
  };

  group('OutboxBodies.job', () {
    test('carries duration_minutes to the wire body', () {
      expect(OutboxBodies.job(payload(duration: 240))['duration_minutes'], 240);
    });

    test('carries completed_at so marking done survives the next pull', () {
      final body = OutboxBodies.job(
        payload(completedAt: '2026-08-07T18:00:00.000Z'),
      );
      expect(body['completed_at'], '2026-08-07T18:00:00.000Z');
    });

    test('sends the keys as explicit nulls when unset, never omitted', () {
      // Omitting the key entirely would let a stale server value win instead
      // of clearing it.
      final body = OutboxBodies.job(payload());
      expect(body.containsKey('duration_minutes'), isTrue);
      expect(body['duration_minutes'], isNull);
      expect(body.containsKey('completed_at'), isTrue);
      expect(body['completed_at'], isNull);
    });
  });
}
