import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/core/sync/sync_links.dart';
import 'package:hometown_workforce/core/sync/sync_operation.dart';

/// Once per account: send up the job of every estimate and invoice made while
/// that link stayed on the phone (see [SyncLinks]).
///
/// Each one is written again with its link and a fresh `updated_at_ms`, so the
/// server takes it and other phones pull it. Runs after a pull, when this
/// phone holds the latest of each row. Rows with no job, or whose job has no
/// id the server accepts, are left as they are.
class LinkBackfill {
  LinkBackfill(this._db, this._outbox, this._ownerUserId, this._settings);

  final AppDatabase _db;
  final Outbox _outbox;
  final String _ownerUserId;

  /// Where the "done" mark lives; null when there is nowhere to keep it, and
  /// then nothing runs rather than running on every sync.
  final Box<dynamic>? _settings;

  String get _doneKey => 'sync.job_links_sent.$_ownerUserId';

  /// How many rows it queued, or null when it had already run.
  Future<int?> runOnce() async {
    final settings = _settings;
    if (settings == null || settings.get(_doneKey) == true) return null;

    var queued = 0;
    final now = DateTime.now();
    final ms = now.millisecondsSinceEpoch;

    final invoices =
        await (_db.select(
              _db.invoices,
            )..where(
              (i) => i.ownerUserId.equals(_ownerUserId) & i.jobId.isNotNull(),
            ))
            .get();
    for (final i in invoices) {
      final job = await SyncLinks.jobClientId(_db, i.jobId);
      if (job == null || i.remoteId == null) continue;
      await (_db.update(_db.invoices)..where((r) => r.id.equals(i.id))).write(
        InvoicesCompanion(updatedAt: Value(now)),
      );
      await _outbox.enqueue(SyncOperation.invoiceUpdate, {
        'client_id': i.remoteId,
        'job_client_id': job,
        'customer_client_id': await SyncLinks.customerClientId(
          _db,
          i.customerId,
        ),
        'status': i.status.name,
        'total_cents': i.totalCents,
        'items': i.itemsJson == null ? null : jsonDecode(i.itemsJson!),
        'tax_rate': i.taxRate,
        'discount_cents': i.discountCents,
        'notes': i.notes,
        'due_at': i.dueAt?.toUtc().toIso8601String(),
        'updated_at_ms': ms,
      });
      queued++;
    }

    final estimates =
        await (_db.select(
              _db.estimates,
            )..where(
              (e) => e.ownerUserId.equals(_ownerUserId) & e.jobId.isNotNull(),
            ))
            .get();
    for (final e in estimates) {
      final job = await SyncLinks.jobClientId(_db, e.jobId);
      if (job == null || e.remoteId == null) continue;
      await (_db.update(_db.estimates)..where((r) => r.id.equals(e.id))).write(
        EstimatesCompanion(updatedAt: Value(now)),
      );
      await _outbox.enqueue(SyncOperation.estimateUpdate, {
        'client_id': e.remoteId,
        'job_client_id': job,
        'customer_client_id': await SyncLinks.customerClientId(
          _db,
          e.customerId,
        ),
        'status': e.status.name,
        'service_title': e.serviceTitle,
        'service_description': e.serviceDescription,
        'labor_total': e.laborTotal,
        'materials_total': e.materialsTotal,
        'markup_pct': e.markupPct,
        'price_min': e.priceMin,
        'price_max': e.priceMax,
        'confidence': e.confidence.name,
        'materials': e.materialsJson == null
            ? null
            : jsonDecode(e.materialsJson!),
        'updated_at_ms': ms,
      });
      queued++;
    }

    await settings.put(_doneKey, true);
    return queued;
  }
}
