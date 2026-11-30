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
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'estimates_repository.g.dart';

/// Offline-first estimates store. Same local-first contract as jobs/customers
/// (docs/06). Syncs to the Laravel `/api/quotes` endpoints.
class EstimatesRepository {
  EstimatesRepository(this._db, this._outbox, this._ownerUserId, this._ref);

  static const _uuid = Uuid();
  final AppDatabase _db;
  final Outbox _outbox;
  final String _ownerUserId;
  final Ref _ref;

  Stream<List<Estimate>> watchAll() =>
      _db.estimatesDao.watchEstimates(_ownerUserId);

  Stream<Estimate?> watchById(int id) => _db.estimatesDao.watchEstimateById(id);

  /// Create an estimate (typically from the AI estimator draft).
  Future<Result<int>> create({
    required String serviceTitle,
    String? serviceDescription,
    double laborTotal = 0,
    double materialsTotal = 0,
    double markupPct = 0.10,
    double? priceMin,
    double? priceMax,
    EstimateConfidence confidence = EstimateConfidence.medium,
    List<Map<String, dynamic>>? materials,
    int? jobId,
    int? customerId,
  }) async {
    try {
      final now = DateTime.now();
      final clientId = _uuid.v4();
      final id = await _db.estimatesDao.upsertEstimate(
        EstimatesCompanion.insert(
          remoteId: Value(clientId),
          ownerUserId: _ownerUserId,
          jobId: Value(jobId),
          customerId: Value(customerId),
          status: EstimateStatus.draft,
          serviceTitle: serviceTitle,
          serviceDescription: Value(serviceDescription),
          laborTotal: Value(laborTotal),
          materialsJson: Value(
            materials == null ? null : jsonEncode(materials),
          ),
          materialsTotal: Value(materialsTotal),
          markupPct: Value(markupPct),
          priceMin: Value(priceMin),
          priceMax: Value(priceMax),
          confidence: Value(confidence),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await _outbox.enqueue(SyncOperation.estimateCreate, {
        'client_id': clientId,
        'job_client_id': await SyncLinks.jobClientId(_db, jobId),
        'customer_client_id': await SyncLinks.customerClientId(_db, customerId),
        'status': EstimateStatus.draft.name,
        'service_title': serviceTitle,
        'service_description': serviceDescription,
        'labor_total': laborTotal,
        'materials_total': materialsTotal,
        'markup_pct': markupPct,
        'price_min': priceMin,
        'price_max': priceMax,
        'confidence': confidence.name,
        // Carry the full material line-items to the cloud so they survive a
        // reinstall / second device — without this the list is lost on pull.
        'materials': materials,
        'updated_at_ms': now.millisecondsSinceEpoch,
      });
      return Success(id);
    } on Object catch (e, st) {
      Log.e('estimates.create failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not save the estimate.'),
      );
    }
  }

  /// Update a saved estimate's pricing + material line-items (used when the
  /// contractor edits or removes materials on the detail page). Recomputes
  /// nothing here — the caller passes the already-recomputed totals. Syncs the
  /// full `materials` list so the cloud copy stays authoritative.
  Future<Result<Unit>> updatePricing({
    required Estimate estimate,
    required double laborTotal,
    required double materialsTotal,
    required double markupPct,
    required List<Map<String, dynamic>> materials,
    double? priceMin,
    double? priceMax,
  }) async {
    try {
      final now = DateTime.now();
      await (_db.update(_db.estimates)..where((e) => e.id.equals(estimate.id)))
          .write(
            EstimatesCompanion(
              laborTotal: Value(laborTotal),
              materialsTotal: Value(materialsTotal),
              markupPct: Value(markupPct),
              priceMin: Value(priceMin),
              priceMax: Value(priceMax),
              materialsJson: Value(jsonEncode(materials)),
              updatedAt: Value(now),
            ),
          );
      await _outbox.enqueue(SyncOperation.estimateUpdate, {
        'client_id': estimate.remoteId,
        'job_client_id': await SyncLinks.jobClientId(_db, estimate.jobId),
        'customer_client_id': await SyncLinks.customerClientId(
          _db,
          estimate.customerId,
        ),
        'status': estimate.status.name,
        'service_title': estimate.serviceTitle,
        'service_description': estimate.serviceDescription,
        'labor_total': laborTotal,
        'materials_total': materialsTotal,
        'markup_pct': markupPct,
        'price_min': priceMin,
        'price_max': priceMax,
        'confidence': estimate.confidence.name,
        'materials': materials,
        'updated_at_ms': now.millisecondsSinceEpoch,
      });
      return const Success(unit);
    } on Object catch (e, st) {
      Log.e('estimates.updatePricing failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not update the estimate.'),
      );
    }
  }

  /// Mark an estimate sent to the client.
  Future<Result<Unit>> send(Estimate estimate) async {
    try {
      final now = DateTime.now();
      await _db.estimatesDao.upsertEstimate(
        estimate
            .copyWith(
              status: EstimateStatus.sent,
              sentAt: Value(now),
              updatedAt: now,
            )
            .toCompanion(true),
      );
      await _outbox.enqueue(SyncOperation.estimateSend, {
        'client_id': estimate.remoteId,
        'updated_at_ms': now.millisecondsSinceEpoch,
      });
      return const Success(unit);
    } on Object catch (e, st) {
      Log.e('estimates.send failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not send the estimate.'),
      );
    }
  }

  /// Turn an estimate into a job (links them and carries the price range).
  /// Idempotent: a second tap returns the already-linked job instead of
  /// creating a duplicate, and the estimate is marked accepted.
  Future<Result<int>> convertToJob(Estimate estimate) async {
    if (estimate.jobId != null) return Success(estimate.jobId!);
    final result = await _ref
        .read(jobsRepositoryProvider)
        .create(
          serviceTitle: estimate.serviceTitle,
          serviceDescription: estimate.serviceDescription,
          priceMin: estimate.priceMin,
          priceMax: estimate.priceMax,
          customerId: estimate.customerId,
        );
    if (result case Success(value: final jobId)) {
      final now = DateTime.now();
      await (_db.update(_db.estimates)..where((e) => e.id.equals(estimate.id)))
          .write(
            EstimatesCompanion(
              jobId: Value(jobId),
              status: const Value(EstimateStatus.accepted),
              acceptedAt: Value(now),
              updatedAt: Value(now),
            ),
          );
      await _outbox.enqueue(SyncOperation.estimateUpdate, {
        'client_id': estimate.remoteId,
        'job_client_id': await SyncLinks.jobClientId(_db, jobId),
        'customer_client_id': await SyncLinks.customerClientId(
          _db,
          estimate.customerId,
        ),
        'status': EstimateStatus.accepted.name,
        // The whole row: the server requires the title on every update, and
        // without it each conversion was turned away (422) and never synced.
        'service_title': estimate.serviceTitle,
        'service_description': estimate.serviceDescription,
        'labor_total': estimate.laborTotal,
        'materials_total': estimate.materialsTotal,
        'markup_pct': estimate.markupPct,
        'price_min': estimate.priceMin,
        'price_max': estimate.priceMax,
        'confidence': estimate.confidence.name,
        'materials': estimate.materialsJson == null
            ? null
            : jsonDecode(estimate.materialsJson!),
        'updated_at_ms': now.millisecondsSinceEpoch,
      });
    }
    return result;
  }

  Future<Result<Unit>> delete(Estimate estimate) async {
    try {
      await _db.estimatesDao.deleteEstimate(estimate.id);
      await _outbox.enqueue(SyncOperation.estimateDelete, {
        'client_id': estimate.remoteId,
      });
      return const Success(unit);
    } on Object catch (e, st) {
      Log.e('estimates.delete failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not delete the estimate.'),
      );
    }
  }
}

@riverpod
EstimatesRepository estimatesRepository(Ref ref) {
  return EstimatesRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(outboxProvider),
    ref.watch(ownerUserIdProvider),
    ref,
  );
}

/// Live estimates list for the estimates screen.
final allEstimatesProvider = StreamProvider.autoDispose<List<Estimate>>(
  (ref) => ref.watch(estimatesRepositoryProvider).watchAll(),
);

/// Live single estimate by id (detail screen).
final estimateByIdProvider = StreamProvider.autoDispose.family<Estimate?, int>(
  (ref, id) => ref.watch(estimatesRepositoryProvider).watchById(id),
);

/// Estimates linked to a job (job detail "Quotes" section). Filtered from the
/// full list so no new DAO query is needed.
final estimatesByJobProvider = StreamProvider.autoDispose
    .family<List<Estimate>, int>(
      (ref, jobId) => ref
          .watch(estimatesRepositoryProvider)
          .watchAll()
          .map((all) => all.where((e) => e.jobId == jobId).toList()),
    );

/// Estimates linked to a customer (customer profile "Quotes" section).
final estimatesByCustomerProvider = StreamProvider.autoDispose
    .family<List<Estimate>, int>(
      (ref, customerId) => ref
          .watch(estimatesRepositoryProvider)
          .watchAll()
          .map((all) => all.where((e) => e.customerId == customerId).toList()),
    );
