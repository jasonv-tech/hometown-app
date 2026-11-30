import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/core/sync/sync_coordinator.dart';
import 'package:hometown_workforce/core/sync/sync_links.dart';
import 'package:hometown_workforce/core/sync/sync_operation.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'invoices_repository.g.dart';

/// Offline-first invoices store. Syncs to `/api/invoices`.
class InvoicesRepository {
  InvoicesRepository(this._db, this._outbox, this._ownerUserId);

  static const _uuid = Uuid();
  final AppDatabase _db;
  final Outbox _outbox;
  final String _ownerUserId;

  Stream<List<Invoice>> watchAll() =>
      _db.invoicesDao.watchInvoices(_ownerUserId);

  Stream<Invoice?> watchById(int id) => _db.invoicesDao.watchInvoiceById(id);

  Future<Result<int>> create({
    required double totalCents,
    int? jobId,
    int? customerId,
    List<Map<String, dynamic>>? items,
    double taxRate = 0,
    double discountCents = 0,
    String? notes,
    DateTime? dueAt,
  }) async {
    try {
      final now = DateTime.now();
      final clientId = _uuid.v4();
      final id = await _db.invoicesDao.upsertInvoice(
        InvoicesCompanion.insert(
          remoteId: Value(clientId),
          ownerUserId: _ownerUserId,
          jobId: Value(jobId),
          customerId: Value(customerId),
          status: InvoiceStatus.draft,
          totalCents: Value(totalCents),
          itemsJson: Value(items == null ? null : jsonEncode(items)),
          taxRate: Value(taxRate),
          discountCents: Value(discountCents),
          notes: Value(notes),
          dueAt: Value(dueAt),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await _outbox.enqueue(SyncOperation.invoiceCreate, {
        'client_id': clientId,
        'job_client_id': await SyncLinks.jobClientId(_db, jobId),
        'customer_client_id': await SyncLinks.customerClientId(_db, customerId),
        'status': InvoiceStatus.draft.name,
        'total_cents': totalCents,
        'items': items,
        'tax_rate': taxRate,
        'discount_cents': discountCents,
        'notes': notes,
        'due_at': dueAt?.toUtc().toIso8601String(),
        'updated_at_ms': now.millisecondsSinceEpoch,
      });
      return Success(id);
    } on Object catch (e, st) {
      Log.e('invoices.create failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not save the invoice.'),
      );
    }
  }

  /// Edit an existing draft invoice (items, totals, customer, notes, due date).
  Future<Result<Unit>> updateInvoice(
    Invoice invoice, {
    required double totalCents,
    int? jobId,
    int? customerId,
    List<Map<String, dynamic>>? items,
    double taxRate = 0,
    double discountCents = 0,
    String? notes,
    DateTime? dueAt,
  }) async {
    try {
      final now = DateTime.now();
      await _db.invoicesDao.upsertInvoice(
        invoice
            .copyWith(
              jobId: Value(jobId),
              customerId: Value(customerId),
              totalCents: totalCents,
              itemsJson: Value(items == null ? null : jsonEncode(items)),
              taxRate: taxRate,
              discountCents: discountCents,
              notes: Value(notes),
              dueAt: Value(dueAt),
              updatedAt: now,
            )
            .toCompanion(true),
      );
      await _outbox.enqueue(SyncOperation.invoiceUpdate, {
        'client_id': invoice.remoteId,
        'job_client_id': await SyncLinks.jobClientId(_db, jobId),
        'customer_client_id': await SyncLinks.customerClientId(_db, customerId),
        'status': invoice.status.name,
        'total_cents': totalCents,
        'items': items,
        'tax_rate': taxRate,
        'discount_cents': discountCents,
        'notes': notes,
        'due_at': dueAt?.toUtc().toIso8601String(),
        'updated_at_ms': now.millisecondsSinceEpoch,
      });
      return const Success(unit);
    } on Object catch (e, st) {
      Log.e('invoices.update failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not update the invoice.'),
      );
    }
  }

  Future<Result<Unit>> send(Invoice invoice) =>
      _transition(invoice, InvoiceStatus.sent, SyncOperation.invoiceSend);

  Future<Result<Unit>> markPaid(Invoice invoice) =>
      _transition(invoice, InvoiceStatus.paid, SyncOperation.invoiceUpdate);

  /// Permanently delete an invoice locally and enqueue the server delete.
  Future<Result<Unit>> delete(Invoice invoice) async {
    try {
      await _db.invoicesDao.deleteInvoice(invoice.id);
      if (invoice.remoteId != null) {
        await _outbox.enqueue(SyncOperation.invoiceDelete, {
          'client_id': invoice.remoteId,
          'updated_at_ms': DateTime.now().millisecondsSinceEpoch,
        });
      }
      return const Success(unit);
    } on Object catch (e, st) {
      Log.e('invoices.delete failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not delete the invoice.'),
      );
    }
  }

  /// Clone an invoice into a fresh draft, carrying over the full breakdown
  /// (line items, tax, discount, notes, customer, and job).
  Future<Result<int>> duplicate(Invoice invoice) {
    final items = invoice.itemsJson == null
        ? null
        : (jsonDecode(invoice.itemsJson!) as List).cast<Map<String, dynamic>>();
    return create(
      totalCents: invoice.totalCents,
      jobId: invoice.jobId,
      customerId: invoice.customerId,
      items: items,
      taxRate: invoice.taxRate,
      discountCents: invoice.discountCents,
      notes: invoice.notes,
      dueAt: invoice.dueAt,
    );
  }

  Future<Result<Unit>> _transition(
    Invoice invoice,
    InvoiceStatus status,
    SyncOperation op,
  ) async {
    try {
      final now = DateTime.now();
      await _db.invoicesDao.upsertInvoice(
        invoice
            .copyWith(
              status: status,
              sentAt: status == InvoiceStatus.sent
                  ? Value(now)
                  : Value(invoice.sentAt),
              paidAt: status == InvoiceStatus.paid
                  ? Value(now)
                  : Value(invoice.paidAt),
              updatedAt: now,
            )
            .toCompanion(true),
      );
      await _outbox.enqueue(op, {
        'client_id': invoice.remoteId,
        'job_client_id': await SyncLinks.jobClientId(_db, invoice.jobId),
        'customer_client_id': await SyncLinks.customerClientId(
          _db,
          invoice.customerId,
        ),
        'status': status.name,
        'total_cents': invoice.totalCents,
        'items': invoice.itemsJson == null
            ? null
            : jsonDecode(invoice.itemsJson!),
        'tax_rate': invoice.taxRate,
        'discount_cents': invoice.discountCents,
        'notes': invoice.notes,
        'due_at': invoice.dueAt?.toUtc().toIso8601String(),
        'updated_at_ms': now.millisecondsSinceEpoch,
      });
      return const Success(unit);
    } on Object catch (e, st) {
      Log.e('invoices.transition failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not update the invoice.'),
      );
    }
  }
}

@riverpod
InvoicesRepository invoicesRepository(Ref ref) {
  return InvoicesRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(outboxProvider),
    ref.watch(ownerUserIdProvider),
  );
}

final allInvoicesProvider = StreamProvider.autoDispose<List<Invoice>>(
  (ref) => ref.watch(invoicesRepositoryProvider).watchAll(),
);

final invoiceByIdProvider = StreamProvider.autoDispose.family<Invoice?, int>(
  (ref, id) => ref.watch(invoicesRepositoryProvider).watchById(id),
);

/// Invoices billed for a job (job detail "Invoices" section).
final invoicesByJobProvider = StreamProvider.autoDispose
    .family<List<Invoice>, int>(
      (ref, jobId) => ref
          .watch(invoicesRepositoryProvider)
          .watchAll()
          .map((all) => all.where((i) => i.jobId == jobId).toList()),
    );

/// Invoices billed to a customer (customer profile "Invoices" section).
final invoicesByCustomerProvider = StreamProvider.autoDispose
    .family<List<Invoice>, int>(
      (ref, customerId) => ref
          .watch(invoicesRepositoryProvider)
          .watchAll()
          .map((all) => all.where((i) => i.customerId == customerId).toList()),
    );
