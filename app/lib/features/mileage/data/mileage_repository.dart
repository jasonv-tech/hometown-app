import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/core/sync/sync_coordinator.dart';
import 'package:hometown_workforce/core/sync/sync_operation.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'mileage_repository.g.dart';

/// Offline-first mileage log (manual trips). Syncs metadata to `/api/mileage`.
class MileageRepository {
  MileageRepository(this._db, this._outbox, this._ownerUserId);

  static const _uuid = Uuid();
  final AppDatabase _db;
  final Outbox _outbox;
  final String _ownerUserId;

  Stream<List<MileageLog>> watchAll() =>
      _db.mileageDao.watchMileage(_ownerUserId);

  Stream<MileageLog?> watchById(int id) =>
      _db.mileageDao.watchMileageById(id);

  Future<MileageLog?> openTrip() => _db.mileageDao.openTrip(_ownerUserId);

  /// Start a trip now (an open log with no end time).
  Future<Result<int>> start() async {
    try {
      final now = DateTime.now();
      final clientId = _uuid.v4();
      final id = await _db.mileageDao.upsertMileage(
        MileageLogsCompanion.insert(
          remoteId: Value(clientId),
          ownerUserId: _ownerUserId,
          miles: 0,
          startedAt: now,
          createdAt: now,
        ),
      );
      return Success(id);
    } on Object catch (e, st) {
      Log.e('mileage.start failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not start the trip.'),
      );
    }
  }

  /// Save a manual trip (or close an open one) with miles + optional notes.
  Future<Result<int>> save({
    required double miles,
    required DateTime startedAt,
    DateTime? endedAt,
    String? notes,
    String? purpose,
    int? jobId,
    String? existingRemoteId,
  }) async {
    try {
      final now = DateTime.now();
      final clientId = existingRemoteId ?? _uuid.v4();
      final existing = existingRemoteId == null
          ? null
          : await _db.mileageDao.mileageByRemoteId(existingRemoteId);
      final id = await _db.mileageDao.upsertMileage(
        MileageLogsCompanion.insert(
          id: existing == null ? const Value.absent() : Value(existing.id),
          remoteId: Value(clientId),
          ownerUserId: _ownerUserId,
          jobId: Value(jobId),
          miles: miles,
          startedAt: startedAt,
          endedAt: Value(endedAt ?? now),
          notes: Value(notes),
          purpose: Value(purpose),
          createdAt: existing?.createdAt ?? now,
        ),
      );
      await _outbox.enqueue(
        existing == null
            ? SyncOperation.mileageCreate
            : SyncOperation.mileageUpdate,
        {
          'client_id': clientId,
          'miles': miles,
          'started_at': startedAt.toUtc().toIso8601String(),
          'ended_at': (endedAt ?? now).toUtc().toIso8601String(),
          'notes': notes,
          'purpose': purpose,
          'updated_at_ms': now.millisecondsSinceEpoch,
        },
      );
      return Success(id);
    } on Object catch (e, st) {
      Log.e('mileage.save failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not save the trip.'),
      );
    }
  }

  Future<Result<Unit>> delete(MileageLog log) async {
    try {
      await _db.mileageDao.deleteMileage(log.id);
      await _outbox.enqueue(SyncOperation.mileageDelete, {
        'client_id': log.remoteId,
      });
      return const Success(unit);
    } on Object catch (e, st) {
      Log.e('mileage.delete failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not delete the trip.'),
      );
    }
  }
}

@riverpod
MileageRepository mileageRepository(Ref ref) {
  return MileageRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(outboxProvider),
    ref.watch(ownerUserIdProvider),
  );
}

final allMileageProvider = StreamProvider.autoDispose<List<MileageLog>>(
  (ref) => ref.watch(mileageRepositoryProvider).watchAll(),
);

final mileageByIdProvider =
    StreamProvider.autoDispose.family<MileageLog?, int>(
  (ref, id) => ref.watch(mileageRepositoryProvider).watchById(id),
);
