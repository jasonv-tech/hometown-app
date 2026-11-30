import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/storage/hive_service.dart';
import 'package:hometown_workforce/core/sync/sync_links.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:hometown_workforce/features/jobs/data/job_photo_sync.dart';
import 'package:hometown_workforce/features/jobs/data/job_task.dart';

/// Pulls cloud deltas into Drift via `GET /api/sync/all?since=`, applying
/// last-write-wins per row. The `since` cursor is the max server `updated_at_ms`
/// seen so far, persisted in Hive so cold starts resume where they left off.
class PullWorker {
  PullWorker(this._dio, this._db, this._ownerUserId);

  static const _sinceKey = 'sync_since_ms';

  final Dio _dio;
  final AppDatabase _db;
  final String _ownerUserId;

  int get _since => HiveService.session.get(_sinceKey) as int? ?? 0;

  /// Run one pull pass. Loops while the server reports more pages. Safe to call
  /// repeatedly; it is a no-op when nothing changed.
  Future<void> pull() async {
    var guard = 0;
    while (guard++ < 20) {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.syncAll,
        queryParameters: {'since': _since},
      );
      final body = res.data ?? const {};
      final data = (body['data'] as Map?)?.cast<String, dynamic>() ?? {};
      final meta = (body['meta'] as Map?)?.cast<String, dynamic>() ?? {};

      final customers = (data['customers'] as List? ?? [])
          .cast<Map<String, dynamic>>();
      final jobs = (data['jobs'] as List? ?? []).cast<Map<String, dynamic>>();
      final estimates = (data['estimates'] as List? ?? [])
          .cast<Map<String, dynamic>>();
      final invoices = (data['invoices'] as List? ?? [])
          .cast<Map<String, dynamic>>();

      for (final c in customers) {
        await _safely('customer', () => _applyCustomer(c));
      }
      for (final j in jobs) {
        await _safely('job', () => _applyJob(j));
      }
      for (final e in estimates) {
        await _safely('estimate', () => _applyEstimate(e));
      }
      for (final i in invoices) {
        await _safely('invoice', () => _applyInvoice(i));
      }
      final receipts = (data['receipts'] as List? ?? [])
          .cast<Map<String, dynamic>>();
      final mileage = (data['mileage'] as List? ?? [])
          .cast<Map<String, dynamic>>();
      for (final r in receipts) {
        await _safely('receipt', () => _applyReceipt(r));
      }
      for (final m in mileage) {
        await _safely('mileage', () => _applyMileage(m));
      }
      // Availability is a single map (the contractor's global record), not a
      // list. Only present when it changed since the cursor.
      final availability = (data['availability'] as Map?)
          ?.cast<String, dynamic>();
      if (availability != null) {
        await _safely('availability', () => _applyAvailability(availability));
      }

      final nextSince = (meta['next_since'] as num?)?.toInt() ?? _since;
      await HiveService.session.put(_sinceKey, nextSince);

      if (meta['has_more'] != true) break;
    }
  }

  /// Reset the cursor (used on sign-out so a new account pulls from scratch).
  static Future<void> resetCursor() => HiveService.session.delete(_sinceKey);

  /// One conflictive row must never wedge the whole pull (the cursor would
  /// stop advancing forever): log it and keep applying the rest.
  Future<void> _safely(String what, Future<void> Function() apply) async {
    try {
      await apply();
    } on Object catch (e, st) {
      Log.e('pull.apply $what failed', error: e, stackTrace: st);
    }
  }

  Future<void> _applyCustomer(Map<String, dynamic> r) async {
    final remoteId = r['client_id'] as String?;
    if (remoteId == null) return;
    final remoteMs = (r['updated_at_ms'] as num?)?.toInt() ?? 0;

    if (r['deleted'] == true) {
      await _db.deleteCustomerByRemoteId(remoteId);
      return;
    }

    final local = await _db.customerByRemoteId(remoteId);
    if (local != null && local.updatedAt.millisecondsSinceEpoch >= remoteMs) {
      return; // Local is newer or equal: keep it (last-write-wins).
    }

    await _db.upsertCustomer(
      CustomersCompanion(
        id: local != null ? Value(local.id) : const Value.absent(),
        remoteId: Value(remoteId),
        ownerUserId: Value(_ownerUserId),
        firstName: Value(r['first_name'] as String? ?? ''),
        lastName: Value(r['last_name'] as String?),
        phone: Value(r['phone'] as String?),
        email: Value(r['email'] as String?),
        address: Value(r['address'] as String?),
        notes: Value(r['notes'] as String?),
        createdAt: Value(local?.createdAt ?? DateTime.now()),
        updatedAt: Value(DateTime.fromMillisecondsSinceEpoch(remoteMs)),
      ),
    );
  }

  /// Cache the contractor's singleton availability record, last-write-wins.
  Future<void> _applyAvailability(Map<String, dynamic> r) async {
    final remoteMs = (r['updated_at_ms'] as num?)?.toInt() ?? 0;
    final local = await _db.availabilityByOwner(_ownerUserId);
    if (local != null && local.updatedAt.millisecondsSinceEpoch >= remoteMs) {
      return;
    }
    await _db.upsertAvailability(
      ContractorAvailabilityCompanion(
        id: local != null ? Value(local.id) : const Value.absent(),
        remoteId: Value(r['remote_id'] as String?),
        ownerUserId: Value(_ownerUserId),
        workDaysJson: Value(
          jsonEncode(r['work_days'] ?? const [1, 2, 3, 4, 5]),
        ),
        slotsJson: Value(jsonEncode(r['slots'] ?? const [])),
        vacationDaysJson: Value(jsonEncode(r['vacation_days'] ?? const [])),
        busySlotsJson: Value(jsonEncode(r['busy_slots'] ?? const [])),
        isActive: Value(r['is_active'] as bool? ?? true),
        updatedAt: Value(
          DateTime.fromMillisecondsSinceEpoch(
            remoteMs == 0 ? DateTime.now().millisecondsSinceEpoch : remoteMs,
          ),
        ),
      ),
    );
  }

  /// Cloud-as-truth for photos, minus the ones that haven't made it up yet.
  ///
  /// The server's list wins, but a photo taken offline (still a local path)
  /// isn't up there yet and would be wiped by a plain overwrite, so it's kept
  /// until [JobPhotoSync] manages to upload it. A payload with no `photos` key
  /// at all says nothing about photos, so the local list is left untouched.
  String? _mergePhotos(Object? remote, Job? local) {
    if (remote is! List) return local?.photoPathsJson;

    // The label comes back down with the photo. Reading only the url meant a
    // before shot arrived home as an unlabelled one: the kind survived being
    // taken and survived the upload, and then the very next pull threw it
    // away — so a job could never show a before and after on the device that
    // photographed it.
    final hosted = [
      for (final p in remote)
        if (p is Map && p['url'] is String)
          JobPhoto(p['url'] as String, kind: p['kind'] as String?),
    ];

    final pending = decodePhotoEntries(
      local?.photoPathsJson,
    ).where((p) => !isHostedPhoto(p.path));

    final merged = [...hosted, ...pending];
    return merged.isEmpty ? null : encodePhotoEntries(merged);
  }

  Future<void> _applyJob(Map<String, dynamic> r) async {
    final remoteId = r['client_id'] as String?;
    if (remoteId == null) return;
    final remoteMs = (r['updated_at_ms'] as num?)?.toInt() ?? 0;

    if (r['deleted'] == true) {
      await _db.deleteJobByRemoteId(remoteId);
      return;
    }

    final local = await _db.jobByRemoteId(remoteId);
    if (local != null && local.updatedAt.millisecondsSinceEpoch >= remoteMs) {
      return;
    }

    // The server uses snake_case statuses (in_progress); the enum is
    // camelCase. Compare case/underscore-insensitively.
    final rawStatus = (r['status'] as String? ?? '')
        .replaceAll('_', '')
        .toLowerCase();
    final status = JobStatus.values.firstWhere(
      (s) => s.name.toLowerCase() == rawStatus,
      orElse: () => JobStatus.scheduled,
    );

    // Resolve the linked customer through its stable client id so the job
    // shows under the customer on this device too.
    int? customerId;
    final customerClientId = r['customer_client_id'] as String?;
    if (customerClientId != null) {
      customerId = (await _db.customerByRemoteId(customerClientId))?.id;
    }

    await _db.upsertJob(
      JobsCompanion(
        id: local != null ? Value(local.id) : const Value.absent(),
        remoteId: Value(remoteId),
        // Server-owned: set when this job fulfills a consumer appointment,
        // enabling the live-tracking "On my way" entry.
        appointmentRemoteId: Value(r['appointment_remote_id'] as String?),
        ownerUserId: Value(_ownerUserId),
        customerId: Value(customerId),
        status: Value(status),
        serviceTitle: Value(r['service_title'] as String? ?? ''),
        serviceDescription: Value(r['service_description'] as String?),
        scheduledAt: Value(_parseDate(r['scheduled_at'])),
        durationMinutes: Value((r['duration_minutes'] as num?)?.toInt()),
        address: Value(r['address'] as String?),
        priceMin: Value((r['price_min'] as num?)?.toDouble()),
        priceMax: Value((r['price_max'] as num?)?.toDouble()),
        notes: Value(r['notes'] as String?),
        photoPathsJson: Value(_mergePhotos(r['photos'], local)),
        tasksJson: Value(mergeTasksJson(r['tasks'], local?.tasksJson)),
        completedAt: Value(_parseDate(r['completed_at'])),
        createdAt: Value(local?.createdAt ?? DateTime.now()),
        updatedAt: Value(DateTime.fromMillisecondsSinceEpoch(remoteMs)),
      ),
    );
  }

  static DateTime _madeAround(int remoteMs) => remoteMs > 0
      ? DateTime.fromMillisecondsSinceEpoch(remoteMs)
      : DateTime.now();

  Future<void> _applyEstimate(Map<String, dynamic> r) async {
    final remoteId = r['client_id'] as String?;
    if (remoteId == null) return;
    final remoteMs = (r['updated_at_ms'] as num?)?.toInt() ?? 0;
    final dao = _db.estimatesDao;

    if (r['deleted'] == true) {
      await dao.deleteEstimateByRemoteId(remoteId);
      return;
    }

    final local = await dao.estimateByRemoteId(remoteId);
    if (local != null && local.updatedAt.millisecondsSinceEpoch >= remoteMs) {
      return;
    }

    final status = EstimateStatus.values.firstWhere(
      (s) => s.name == r['status'],
      orElse: () => EstimateStatus.draft,
    );
    final confidence = EstimateConfidence.values.firstWhere(
      (c) => c.name == r['confidence'],
      orElse: () => EstimateConfidence.medium,
    );

    // Material line-items arrive as a decoded JSON list; re-encode for the
    // local text column so the contractor sees the organized list on reopen
    // (previously this field was never set on pull, wiping it on every sync).
    // When the server payload omits materials (older/partial payloads), keep
    // the existing local value instead of erasing the saved line-items.
    final materials = r['materials'];
    final materialsJson = materials == null
        ? local?.materialsJson
        : jsonEncode(materials);

    // The job and customer it belongs to, when the server knows them and this
    // phone has them; otherwise whatever link it already has here stays.
    final jobId = await SyncLinks.localJobId(_db, r['job_client_id']);
    final customerId = await SyncLinks.localCustomerId(
      _db,
      r['customer_client_id'],
    );

    await dao.upsertEstimate(
      EstimatesCompanion(
        id: local != null ? Value(local.id) : const Value.absent(),
        remoteId: Value(remoteId),
        ownerUserId: Value(_ownerUserId),
        jobId: jobId != null ? Value(jobId) : const Value.absent(),
        customerId: customerId != null
            ? Value(customerId)
            : const Value.absent(),
        status: Value(status),
        serviceTitle: Value(r['service_title'] as String? ?? ''),
        serviceDescription: Value(r['service_description'] as String?),
        laborTotal: Value((r['labor_total'] as num?)?.toDouble() ?? 0),
        materialsTotal: Value((r['materials_total'] as num?)?.toDouble() ?? 0),
        markupPct: Value((r['markup_pct'] as num?)?.toDouble() ?? 0.15),
        priceMin: Value((r['price_min'] as num?)?.toDouble()),
        priceMax: Value((r['price_max'] as num?)?.toDouble()),
        confidence: Value(confidence),
        materialsJson: Value(materialsJson),
        // New on this phone: its last change on the server, not the moment
        // it was pulled. The job page lists them by this date, and on a new
        // phone every one of them read "today".
        createdAt: Value(local?.createdAt ?? _madeAround(remoteMs)),
        updatedAt: Value(DateTime.fromMillisecondsSinceEpoch(remoteMs)),
      ),
    );
  }

  Future<void> _applyInvoice(Map<String, dynamic> r) async {
    final remoteId = r['client_id'] as String?;
    if (remoteId == null) return;
    final remoteMs = (r['updated_at_ms'] as num?)?.toInt() ?? 0;
    final dao = _db.invoicesDao;

    if (r['deleted'] == true) {
      await dao.deleteInvoiceByRemoteId(remoteId);
      return;
    }

    final local = await dao.invoiceByRemoteId(remoteId);
    if (local != null && local.updatedAt.millisecondsSinceEpoch >= remoteMs) {
      return;
    }

    final status = InvoiceStatus.values.firstWhere(
      (s) => s.name == r['status'],
      orElse: () => InvoiceStatus.draft,
    );

    // Items arrive as a decoded JSON list; re-encode for the local text column.
    final items = r['items'];
    final itemsJson = items == null ? null : jsonEncode(items);

    final jobId = await SyncLinks.localJobId(_db, r['job_client_id']);
    final customerId = await SyncLinks.localCustomerId(
      _db,
      r['customer_client_id'],
    );

    await dao.upsertInvoice(
      InvoicesCompanion(
        id: local != null ? Value(local.id) : const Value.absent(),
        remoteId: Value(remoteId),
        ownerUserId: Value(_ownerUserId),
        jobId: jobId != null ? Value(jobId) : const Value.absent(),
        customerId: customerId != null
            ? Value(customerId)
            : const Value.absent(),
        status: Value(status),
        totalCents: Value((r['total_cents'] as num?)?.toDouble() ?? 0),
        itemsJson: Value(itemsJson),
        taxRate: Value((r['tax_rate'] as num?)?.toDouble() ?? 0),
        discountCents: Value((r['discount_cents'] as num?)?.toDouble() ?? 0),
        notes: Value(r['notes'] as String?),
        dueAt: Value(_parseDate(r['due_at'])),
        pdfUrl: Value(r['pdf_url'] as String?),
        sentAt: Value(_parseDate(r['sent_at'])),
        paidAt: Value(_parseDate(r['paid_at'])),
        // New on this phone: its last change on the server, not the moment
        // it was pulled. The job page lists them by this date, and on a new
        // phone every one of them read "today".
        createdAt: Value(local?.createdAt ?? _madeAround(remoteMs)),
        updatedAt: Value(DateTime.fromMillisecondsSinceEpoch(remoteMs)),
      ),
    );
  }

  Future<void> _applyReceipt(Map<String, dynamic> r) async {
    final remoteId = r['client_id'] as String?;
    if (remoteId == null) return;
    final dao = _db.receiptsDao;

    if (r['deleted_at'] != null || r['deleted'] == true) {
      await dao.deleteReceiptByRemoteId(remoteId);
      return;
    }

    final local = await dao.receiptByRemoteId(remoteId);
    final remoteMs = (r['updated_at_ms'] as num?)?.toInt() ?? 0;
    // No updated_at column on receipts; compare the server ms against the
    // captured time so a newer local edit isn't clobbered.
    if (local != null &&
        local.capturedAt.millisecondsSinceEpoch >= remoteMs &&
        remoteMs != 0) {
      return;
    }

    await dao.upsertReceipt(
      ReceiptsCompanion(
        id: local != null ? Value(local.id) : const Value.absent(),
        remoteId: Value(remoteId),
        ownerUserId: Value(_ownerUserId),
        vendor: Value(r['vendor'] as String?),
        totalCents: Value((r['total_cents'] as num?)?.toDouble()),
        itemsJson: Value(r['items'] == null ? null : jsonEncode(r['items'])),
        category: Value(r['category'] as String?),
        notes: Value(r['notes'] as String?),
        // This device's copy shows offline and costs nothing; a phone that
        // never scanned this receipt has no file and falls back to the URL.
        photoPath: Value(local?.photoPath ?? ''),
        photoUrl: Value(r['photo_url'] as String? ?? local?.photoUrl),
        capturedAt: Value(_parseDate(r['captured_at']) ?? DateTime.now()),
        createdAt: Value(local?.createdAt ?? DateTime.now()),
      ),
    );
  }

  Future<void> _applyMileage(Map<String, dynamic> r) async {
    final remoteId = r['client_id'] as String?;
    if (remoteId == null) return;
    final dao = _db.mileageDao;

    if (r['deleted_at'] != null || r['deleted'] == true) {
      await dao.deleteMileageByRemoteId(remoteId);
      return;
    }

    final local = await dao.mileageByRemoteId(remoteId);
    final remoteMs = (r['updated_at_ms'] as num?)?.toInt() ?? 0;
    if (local != null &&
        local.startedAt.millisecondsSinceEpoch >= remoteMs &&
        remoteMs != 0) {
      return;
    }

    await dao.upsertMileage(
      MileageLogsCompanion(
        id: local != null ? Value(local.id) : const Value.absent(),
        remoteId: Value(remoteId),
        ownerUserId: Value(_ownerUserId),
        miles: Value((r['miles'] as num?)?.toDouble() ?? 0),
        startedAt: Value(_parseDate(r['started_at']) ?? DateTime.now()),
        endedAt: Value(_parseDate(r['ended_at'])),
        notes: Value(r['notes'] as String?),
        purpose: Value(r['purpose'] as String?),
        createdAt: Value(local?.createdAt ?? DateTime.now()),
      ),
    );
  }

  DateTime? _parseDate(Object? raw) {
    if (raw is! String) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }
}

/// Cloud-as-truth for the punch list, reconciled by task id.
///
/// The server's list wins on which tasks exist and their title/done/section.
/// The one thing it can't yet know is a task photo taken offline: it's still a
/// device-local path this device hasn't uploaded, so on a matching id we keep
/// that pending path instead of letting the server's null wipe the thumbnail —
/// until the task-photo sync hosts it. A payload with no `tasks` key (not a
/// list) says nothing, so the local list is left untouched. Top-level and pure
/// so the merge — the riskiest part of the punch-list sync — is unit-testable.
String? mergeTasksJson(Object? remote, String? localTasksJson) {
  if (remote is! List) return localTasksJson;

  final localById = {
    for (final t in decodeTasks(localTasksJson)) t.id: t,
  };

  final merged = <JobTask>[];
  for (final raw in remote) {
    if (raw is! Map) continue;
    var task = JobTask.fromJson(raw.cast<String, dynamic>());
    final localTask = localById[task.id];
    if (localTask != null &&
        localTask.photo != null &&
        !isHostedPhoto(localTask.photo!) &&
        (task.photo == null || !isHostedPhoto(task.photo!))) {
      task = task.copyWith(photo: localTask.photo);
    }
    merged.add(task);
  }
  return encodeTasks(merged);
}
