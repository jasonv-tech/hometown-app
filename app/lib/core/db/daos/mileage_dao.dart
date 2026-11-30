import 'package:drift/drift.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/tables.dart';

part 'mileage_dao.g.dart';

/// Mileage-log reads/writes (manual trips).
@DriftAccessor(tables: [MileageLogs])
class MileageDao extends DatabaseAccessor<AppDatabase> with _$MileageDaoMixin {
  MileageDao(super.attachedDatabase);

  Stream<List<MileageLog>> watchMileage(String ownerUserId) =>
      (select(mileageLogs)
            ..where((m) => m.ownerUserId.equals(ownerUserId))
            ..orderBy([(m) => OrderingTerm.desc(m.startedAt)]))
          .watch();

  Stream<MileageLog?> watchMileageById(int id) =>
      (select(mileageLogs)..where((m) => m.id.equals(id))).watchSingleOrNull();

  /// The currently open trip (no end time), if any.
  Future<MileageLog?> openTrip(String ownerUserId) =>
      (select(mileageLogs)
            ..where(
              (m) => m.ownerUserId.equals(ownerUserId) & m.endedAt.isNull(),
            )
            ..limit(1)
            ..orderBy([(m) => OrderingTerm.desc(m.startedAt)]))
          .getSingleOrNull();

  Future<int> upsertMileage(MileageLogsCompanion entry) =>
      into(mileageLogs).insertOnConflictUpdate(entry);

  Future<void> deleteMileage(int id) =>
      (delete(mileageLogs)..where((m) => m.id.equals(id))).go();

  /// Look up a trip by its server id (for sync-pull reconciliation).
  Future<MileageLog?> mileageByRemoteId(String remoteId) =>
      (select(mileageLogs)..where((m) => m.remoteId.equals(remoteId)))
          .getSingleOrNull();

  Future<void> deleteMileageByRemoteId(String remoteId) =>
      (delete(mileageLogs)..where((m) => m.remoteId.equals(remoteId))).go();
}
