import 'package:drift/drift.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/tables.dart';

part 'invoices_dao.g.dart';

/// Invoice reads/writes.
@DriftAccessor(tables: [Invoices])
class InvoicesDao extends DatabaseAccessor<AppDatabase>
    with _$InvoicesDaoMixin {
  InvoicesDao(super.attachedDatabase);

  Stream<List<Invoice>> watchInvoices(String ownerUserId) =>
      (select(invoices)
            ..where((i) => i.ownerUserId.equals(ownerUserId))
            ..orderBy([(i) => OrderingTerm.desc(i.createdAt)]))
          .watch();

  Stream<Invoice?> watchInvoiceById(int id) =>
      (select(invoices)..where((i) => i.id.equals(id))).watchSingleOrNull();

  Future<int> upsertInvoice(InvoicesCompanion entry) =>
      into(invoices).insertOnConflictUpdate(entry);

  Future<void> deleteInvoice(int id) =>
      (delete(invoices)..where((i) => i.id.equals(id))).go();

  Future<void> deleteInvoiceByRemoteId(String remoteId) =>
      (delete(invoices)..where((i) => i.remoteId.equals(remoteId))).go();

  Future<Invoice?> invoiceByRemoteId(String remoteId) => (select(
    invoices,
  )..where((i) => i.remoteId.equals(remoteId))).getSingleOrNull();
}
