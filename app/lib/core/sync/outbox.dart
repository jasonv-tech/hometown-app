import 'dart:convert';

import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/sync/sync_operation.dart';
import 'package:uuid/uuid.dart';

/// The local write queue. Every mutation that should eventually reach the
/// cloud goes through [enqueue]. Offline or anonymous, entries simply wait
/// here; the SyncCoordinator drains them once an account exists and the
/// device is online (docs/06_offline_mode Rule 2 + Rule 5).
class Outbox {
  Outbox(this._db);
  final AppDatabase _db;
  static const _uuid = Uuid();

  /// Enqueue a mutation. [operation] names the resource verb; [payload] is the
  /// JSON body the server endpoint expects. The idempotency key makes replay
  /// safe (no double-create on retry).
  Future<void> enqueue(
    SyncOperation operation,
    Map<String, dynamic> payload,
  ) {
    return _db.enqueueOutbox(
      OutboxEntriesCompanion.insert(
        idempotencyKey: _uuid.v4(),
        operation: operation.wire,
        payloadJson: jsonEncode(payload),
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<List<OutboxEntry>> pending() => _db.pendingOutbox();

  Future<void> markSent(int id) => _db.markOutboxSent(id);
  Future<void> markFailed(int id, String error) =>
      _db.markOutboxFailed(id, error);

  Stream<int> watchPendingCount() => _db.watchPendingOutboxCount();

  Stream<int> watchFailedCount() => _db.watchFailedOutboxCount();

  Future<int> retryFailed() => _db.retryFailedOutbox();
}
