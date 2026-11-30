import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:hometown_workforce/core/config/app_config.dart';
import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/services/connectivity_service.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/storage/hive_service.dart';
import 'package:hometown_workforce/core/sync/link_backfill.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/core/sync/outbox_sender.dart';
import 'package:hometown_workforce/core/sync/pull_worker.dart';
import 'package:hometown_workforce/core/sync/sync_conflicts.dart';
import 'package:hometown_workforce/core/sync/sync_status.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:hometown_workforce/features/jobs/data/job_photo_sync.dart';
import 'package:hometown_workforce/features/jobs/data/job_task_photo_sync.dart';
import 'package:hometown_workforce/features/receipts/data/receipt_photo_sync.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sync_coordinator.g.dart';

/// Provides the [Outbox] over the shared database.
@Riverpod(keepAlive: true)
Outbox outbox(Ref ref) => Outbox(ref.watch(appDatabaseProvider));

/// Live count of writes waiting to reach the cloud. Drives the dashboard sync
/// dot and the settings sync row. Manual provider (Stream of a primitive).
final StreamProvider<int> pendingSyncCountProvider =
    StreamProvider.autoDispose<int>(
      (ref) => ref.watch(outboxProvider).watchPendingCount(),
    );

/// Live count of writes parked as failed after exhausting their retries.
/// Never dropped silently: the sync indicator turns red and offers a manual
/// retry that requeues them.
final StreamProvider<int> failedSyncCountProvider =
    StreamProvider.autoDispose<int>(
      (ref) => ref.watch(outboxProvider).watchFailedCount(),
    );

/// Max delivery attempts before an outbox entry is parked as failed.
const _maxAttempts = 5;

/// The single brain that pushes the outbox to the cloud and pulls deltas back.
///
/// Drains FIFO with idempotency keys (safe replay), parks an entry after
/// [_maxAttempts] failures, then pulls cloud deltas. Runs when online + signed
/// in; offline or anonymous, the outbox simply accumulates locally (docs/06).
@Riverpod(keepAlive: true)
class SyncCoordinator extends _$SyncCoordinator {
  bool _running = false;
  Timer? _debounce;

  @override
  SyncStatus build() {
    // Auto-sync whenever connectivity returns while signed in.
    ref.listen(isOnlineProvider, (_, online) {
      if (online && ref.read(isSignedInProvider)) {
        unawaited(syncNow());
      }
    });
    // Auto-sync shortly after new writes land while online — without this,
    // writes made while online sit in the outbox until the next restart or
    // connectivity flap.
    ref.listen(pendingSyncCountProvider, (prev, next) {
      final before = prev?.value ?? 0;
      final after = next.value ?? 0;
      if (after > before) _scheduleSync();
    });
    ref.onDispose(() => _debounce?.cancel());
    return const SyncStatus.idle();
  }

  void _scheduleSync() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 2), () => unawaited(syncNow()));
  }

  /// Number of writes waiting to reach the cloud. Drives the UI sync dot.
  Stream<int> watchPendingCount() =>
      ref.read(outboxProvider).watchPendingCount();

  /// Push the outbox then pull deltas. No-op when offline or anonymous.
  Future<void> syncNow() async {
    if (_running) return;
    if (!ref.read(isSignedInProvider)) {
      state = const SyncStatus.paused(reason: 'signed_out');
      return;
    }
    if (!ref.read(isOnlineProvider)) {
      state = const SyncStatus.paused(reason: 'offline');
      return;
    }

    _running = true;
    state = const SyncStatus.syncing();
    try {
      final canContinue = await _drainOutbox();
      if (!canContinue) return; // Auth pause: state already set.
      // After the outbox, so the job exists server-side and its photos have
      // somewhere to attach; before the pull, so they come back as URLs.
      await ref.read(jobPhotoSyncProvider).pushAll();
      // Task photos re-enqueue a jobUpdate carrying their hosted URLs, so this
      // runs after the outbox drain and rides the next cycle to the server.
      await ref.read(jobTaskPhotoSyncProvider).pushAll();
      await ref.read(receiptPhotoSyncProvider).pushAll();
      await _pull();
      await _sendJobLinksOnce();
      state = const SyncStatus.success();
    } on Object catch (e, st) {
      Log.e('sync failed', error: e, stackTrace: st);
      state = const SyncStatus.failing(message: 'Sync will retry.');
    } finally {
      _running = false;
    }
  }

  /// Returns false when the pass must stop entirely (auth failure).
  Future<bool> _drainOutbox() async {
    final db = ref.read(appDatabaseProvider);
    final outbox = ref.read(outboxProvider);
    final sender = OutboxSender(ref.read(apiClientProvider).dio);

    final pending = await outbox.pending();
    for (final entry in pending) {
      try {
        await sender.send(entry);
        await outbox.markSent(entry.id);
      } on DioException catch (e) {
        final code = e.response?.statusCode ?? 0;
        // Auth problem: the whole queue would fail. Stop without consuming
        // anything — the writes survive until the user signs back in.
        if (code == 401 || code == 403) {
          state = const SyncStatus.paused(reason: 'auth');
          return false;
        }
        // 409 = server has a newer copy. LWW keeps the server's version, but
        // we surface the user's rejected write so they can reapply it on top
        // of the latest instead of losing it silently. Updates only — creates
        // can't conflict, and replaying them would duplicate.
        if (code == 409) {
          if (entry.operation.endsWith('.update')) {
            ref.read(syncConflictsProvider).add(
                  SyncConflict(
                    operation: entry.operation,
                    payloadJson: entry.payloadJson,
                    at: DateTime.now(),
                  ),
                );
          }
          await outbox.markSent(entry.id);
          continue;
        }
        // Other 4xx (except 429) won't succeed on retry: record the rejection
        // instead of silently marking it sent; pruning bounds the retries.
        if (code >= 400 && code < 500 && code != 429) {
          await outbox.markFailed(entry.id, 'rejected $code');
          continue;
        }
        // Transient (network / 5xx / 429): record and stop the push pass to
        // preserve FIFO ordering — but let the pull below still run.
        await outbox.markFailed(entry.id, e.message ?? 'network');
        break;
      }
    }
    // Park entries that exhausted their attempts as `failed` so the queue can
    // progress; they stay visible in the sync indicator until retried.
    await db.pruneFailedOutbox(_maxAttempts);
    return true;
  }

  /// Requeue parked writes and kick a sync pass (manual retry from the UI).
  Future<void> retryFailed() async {
    await ref.read(outboxProvider).retryFailed();
    await syncNow();
  }

  /// After the pull, so each row it rewrites is this phone's latest copy.
  /// Never fails the sync: the links are worth having, not worth a red dot.
  Future<void> _sendJobLinksOnce() async {
    try {
      final queued = await LinkBackfill(
        ref.read(appDatabaseProvider),
        ref.read(outboxProvider),
        ref.read(ownerUserIdProvider),
        Hive.isBoxOpen(HiveBoxes.settings) ? HiveService.settings : null,
      ).runOnce();
      if (queued != null) Log.i('job links queued for $queued rows');
    } on Object catch (e, st) {
      Log.e('job link backfill failed', error: e, stackTrace: st);
    }
  }

  Future<void> _pull() async {
    final worker = PullWorker(
      ref.read(apiClientProvider).dio,
      ref.read(appDatabaseProvider),
      ref.read(ownerUserIdProvider),
    );
    await worker.pull();
  }
}
