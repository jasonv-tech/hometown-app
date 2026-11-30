import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/core/sync/sync_coordinator.dart';
import 'package:hometown_workforce/core/sync/sync_operation.dart';
import 'package:hometown_workforce/features/availability/domain/availability.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'availability_repository.g.dart';

/// Offline-first store for the contractor's working availability. Reads stream
/// from the single Drift row; [save] writes Drift first then enqueues one
/// idempotent PUT so it syncs when online (docs/06).
class AvailabilityRepository {
  AvailabilityRepository(this._db, this._outbox, this._ref, this._ownerUserId);

  final AppDatabase _db;
  final Outbox _outbox;
  final Ref _ref;
  final String _ownerUserId;

  Stream<Availability> watch() => _db.watchAvailability(_ownerUserId).map(
    (row) => row == null ? Availability.defaults() : Availability.fromRow(row),
  );

  /// Whether the contractor has ever saved availability (a row exists) vs. still
  /// on the implicit defaults. Drives the setup checklist so a configured pro
  /// isn't asked to set it again.
  Stream<bool> watchConfigured() =>
      _db.watchAvailability(_ownerUserId).map((row) => row != null);

  Future<Availability> current() async {
    final row = await _db.availabilityByOwner(_ownerUserId);
    return row == null ? Availability.defaults() : Availability.fromRow(row);
  }

  /// Persist the whole record (work days + slots + vacation) locally, then
  /// enqueue the PUT. Last-write-wins via updatedAt.
  Future<void> save(Availability a) async {
    final now = DateTime.now();
    final busy = a.busySlots.map((b) => b.toJson()).toList();
    await _db.upsertAvailability(
      ContractorAvailabilityCompanion(
        ownerUserId: Value(_ownerUserId),
        workDaysJson: Value(jsonEncode(a.workDays)),
        slotsJson: Value(jsonEncode(a.slots.map((s) => s.toJson()).toList())),
        vacationDaysJson: Value(jsonEncode(a.vacationDays)),
        busySlotsJson: Value(jsonEncode(busy)),
        isActive: Value(a.isActive),
        updatedAt: Value(now),
      ),
    );
    await _outbox.enqueue(SyncOperation.availabilityUpdate, {
      'work_days': a.workDays,
      'slots': a.slots.map((s) => s.toJson()).toList(),
      'vacation_days': a.vacationDays,
      'busy_slots': busy,
      'is_active': a.isActive,
      'updated_at_ms': now.millisecondsSinceEpoch,
    });
    unawaited(_ref.read(syncCoordinatorProvider.notifier).syncNow());
  }
}

@riverpod
AvailabilityRepository availabilityRepository(Ref ref) =>
    AvailabilityRepository(
      ref.watch(appDatabaseProvider),
      ref.watch(outboxProvider),
      ref,
      ref.watch(ownerUserIdProvider),
    );

/// Live availability for the agenda + editor (manual StreamProvider — same
/// rationale as upcomingJobsProvider over Drift-generated types).
final StreamProvider<Availability> availabilityProvider =
    StreamProvider.autoDispose<Availability>(
      (ref) => ref.watch(availabilityRepositoryProvider).watch(),
    );

/// True once the contractor has saved availability at least once.
final availabilityConfiguredProvider = StreamProvider.autoDispose<bool>(
  (ref) => ref.watch(availabilityRepositoryProvider).watchConfigured(),
);
