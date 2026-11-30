import 'package:drift/drift.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/tables.dart';

part 'receipts_dao.g.dart';

/// Receipt reads/writes (offline OCR scans).
@DriftAccessor(tables: [Receipts])
class ReceiptsDao extends DatabaseAccessor<AppDatabase>
    with _$ReceiptsDaoMixin {
  ReceiptsDao(super.attachedDatabase);

  Stream<List<Receipt>> watchReceipts(String ownerUserId) =>
      (select(receipts)
            ..where((r) => r.ownerUserId.equals(ownerUserId))
            ..orderBy([(r) => OrderingTerm.desc(r.capturedAt)]))
          .watch();

  Stream<Receipt?> watchReceiptById(int id) =>
      (select(receipts)..where((r) => r.id.equals(id))).watchSingleOrNull();

  Future<int> upsertReceipt(ReceiptsCompanion entry) =>
      into(receipts).insertOnConflictUpdate(entry);

  /// Receipts whose photo has no copy in the account yet.
  Future<List<Receipt>> receiptsWithoutPhotoUrl(String ownerUserId) =>
      (select(receipts)..where(
            (r) => r.ownerUserId.equals(ownerUserId) & r.photoUrl.isNull(),
          ))
          .get();

  Future<void> deleteReceipt(int id) =>
      (delete(receipts)..where((r) => r.id.equals(id))).go();

  /// Look up a receipt by its server id (for sync-pull reconciliation).
  Future<Receipt?> receiptByRemoteId(String remoteId) =>
      (select(receipts)..where((r) => r.remoteId.equals(remoteId)))
          .getSingleOrNull();

  Future<void> deleteReceiptByRemoteId(String remoteId) =>
      (delete(receipts)..where((r) => r.remoteId.equals(remoteId))).go();
}
