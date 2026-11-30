import 'package:drift/drift.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/tables.dart';

part 'estimates_dao.g.dart';

/// Estimate reads/writes, kept out of database.dart to keep that file small.
@DriftAccessor(tables: [Estimates])
class EstimatesDao extends DatabaseAccessor<AppDatabase>
    with _$EstimatesDaoMixin {
  EstimatesDao(super.attachedDatabase);

  Stream<List<Estimate>> watchEstimates(String ownerUserId) =>
      (select(estimates)
            ..where((e) => e.ownerUserId.equals(ownerUserId))
            ..orderBy([(e) => OrderingTerm.desc(e.createdAt)]))
          .watch();

  Stream<Estimate?> watchEstimateById(int id) =>
      (select(estimates)..where((e) => e.id.equals(id))).watchSingleOrNull();

  Stream<List<Estimate>> watchEstimatesByJob(int jobId) =>
      (select(estimates)
            ..where((e) => e.jobId.equals(jobId))
            ..orderBy([(e) => OrderingTerm.desc(e.createdAt)]))
          .watch();

  Future<int> upsertEstimate(EstimatesCompanion entry) =>
      into(estimates).insertOnConflictUpdate(entry);

  Future<void> deleteEstimate(int id) =>
      (delete(estimates)..where((e) => e.id.equals(id))).go();

  Future<Estimate?> estimateByRemoteId(String remoteId) => (select(
    estimates,
  )..where((e) => e.remoteId.equals(remoteId))).getSingleOrNull();

  Future<void> deleteEstimateByRemoteId(String remoteId) =>
      (delete(estimates)..where((e) => e.remoteId.equals(remoteId))).go();
}
