import 'dart:convert';
import 'dart:io';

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
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'receipts_repository.g.dart';

/// Offline-first receipts store. The photo is copied into the app documents
/// dir; only metadata syncs to the cloud (the binary stays on-device).
class ReceiptsRepository {
  ReceiptsRepository(this._db, this._outbox, this._ownerUserId);

  static const _uuid = Uuid();
  final AppDatabase _db;
  final Outbox _outbox;
  final String _ownerUserId;

  Stream<List<Receipt>> watchAll() =>
      _db.receiptsDao.watchReceipts(_ownerUserId);

  Stream<Receipt?> watchById(int id) => _db.receiptsDao.watchReceiptById(id);

  /// Persist a receipt. Copies [sourcePhotoPath] into a stable app-owned path.
  Future<Result<int>> create({
    required String sourcePhotoPath,
    String? vendor,
    double? totalCents,
    int? jobId,
    String? category,
    String? notes,
    List<Map<String, dynamic>>? items,
  }) async {
    try {
      final clientId = _uuid.v4();
      final storedPath = await _copyPhoto(sourcePhotoPath, clientId);
      final now = DateTime.now();
      final id = await _db.receiptsDao.upsertReceipt(
        ReceiptsCompanion.insert(
          remoteId: Value(clientId),
          ownerUserId: _ownerUserId,
          jobId: Value(jobId),
          vendor: Value(vendor),
          totalCents: Value(totalCents),
          itemsJson: Value(items == null ? null : jsonEncode(items)),
          category: Value(category),
          notes: Value(notes),
          photoPath: storedPath,
          capturedAt: now,
          createdAt: now,
        ),
      );
      await _outbox.enqueue(SyncOperation.receiptCreate, {
        'client_id': clientId,
        'vendor': vendor,
        'total_cents': totalCents,
        'items': items,
        'category': category,
        'notes': notes,
        'captured_at': now.toUtc().toIso8601String(),
      });
      return Success(id);
    } on Object catch (e, st) {
      Log.e('receipts.create failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not save the receipt.'),
      );
    }
  }

  /// Edit a receipt's metadata (vendor / total / category / notes). The photo
  /// and captured date are unchanged.
  Future<Result<Unit>> update(
    Receipt receipt, {
    String? vendor,
    double? totalCents,
    String? category,
    String? notes,
  }) async {
    try {
      await _db.receiptsDao.upsertReceipt(
        receipt
            .copyWith(
              vendor: Value(vendor),
              totalCents: Value(totalCents),
              category: Value(category),
              notes: Value(notes),
            )
            .toCompanion(true),
      );
      await _outbox.enqueue(SyncOperation.receiptUpdate, {
        'client_id': receipt.remoteId,
        'vendor': vendor,
        'total_cents': totalCents,
        'category': category,
        'notes': notes,
        'captured_at': receipt.capturedAt.toUtc().toIso8601String(),
      });
      return const Success(unit);
    } on Object catch (e, st) {
      Log.e('receipts.update failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not update the receipt.'),
      );
    }
  }

  Future<Result<Unit>> delete(Receipt receipt) async {
    try {
      await _db.receiptsDao.deleteReceipt(receipt.id);
      await _outbox.enqueue(SyncOperation.receiptDelete, {
        'client_id': receipt.remoteId,
      });
      final file = File(receipt.photoPath);
      if (file.existsSync()) await file.delete();
      return const Success(unit);
    } on Object catch (e, st) {
      Log.e('receipts.delete failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not delete the receipt.'),
      );
    }
  }

  Future<String> _copyPhoto(String sourcePath, String clientId) async {
    final dir = await getApplicationDocumentsDirectory();
    final receiptsDir = Directory(p.join(dir.path, 'receipts'));
    if (!receiptsDir.existsSync()) {
      await receiptsDir.create(recursive: true);
    }
    final ext = p.extension(sourcePath).isEmpty
        ? '.jpg'
        : p.extension(sourcePath);
    final dest = p.join(receiptsDir.path, '$clientId$ext');
    await File(sourcePath).copy(dest);
    return dest;
  }
}

@riverpod
ReceiptsRepository receiptsRepository(Ref ref) {
  return ReceiptsRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(outboxProvider),
    ref.watch(ownerUserIdProvider),
  );
}

final allReceiptsProvider = StreamProvider.autoDispose<List<Receipt>>(
  (ref) => ref.watch(receiptsRepositoryProvider).watchAll(),
);

final receiptByIdProvider = StreamProvider.autoDispose.family<Receipt?, int>(
  (ref, id) => ref.watch(receiptsRepositoryProvider).watchById(id),
);
