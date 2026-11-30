import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/core/sync/sync_operation.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  group('Outbox', () {
    test(
      'enqueue stores the wire string and a stable idempotency key',
      () async {
        final outbox = Outbox(db);
        await outbox.enqueue(SyncOperation.jobCreate, {'service_title': 'X'});

        final pending = await outbox.pending();
        expect(pending, hasLength(1));
        expect(pending.single.operation, 'job.create');
        expect(pending.single.idempotencyKey, isNotEmpty);
        expect(
          jsonDecode(pending.single.payloadJson),
          containsPair('service_title', 'X'),
        );
      },
    );

    test('SyncOperation round-trips through its wire form', () {
      for (final op in SyncOperation.values) {
        expect(SyncOperation.fromWire(op.wire), op);
      }
      expect(SyncOperation.fromWire('nope.unknown'), isNull);
    });

    test('markSent removes an entry from the pending set', () async {
      final outbox = Outbox(db);
      await outbox.enqueue(SyncOperation.customerCreate, {'first_name': 'A'});
      final entry = (await outbox.pending()).single;

      await outbox.markSent(entry.id);

      expect(await outbox.pending(), isEmpty);
    });
  });

  group('JobsRepository sync payload', () {
    test('create enqueues a stable client_id matching the local row', () async {
      final repo = JobsRepository(db, Outbox(db), 'local_owner');
      await repo.create(serviceTitle: 'Pool clean');

      final job = (await repo.watchAll().first).single;
      final entry = (await db.pendingOutbox()).single;
      final payload = jsonDecode(entry.payloadJson) as Map<String, dynamic>;

      // The outbox client_id must equal the Drift row's stable id (remoteId),
      // so the server can reconcile the synced row back to the device.
      expect(payload['client_id'], job.remoteId);
      expect(payload['client_id'], isNotNull);
    });
  });
}
