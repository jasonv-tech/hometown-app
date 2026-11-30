import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_status.freezed.dart';

/// The coordinator's observable state, surfaced to UI for the sync indicator.
@freezed
sealed class SyncStatus with _$SyncStatus {
  const factory SyncStatus.idle() = SyncIdle;
  const factory SyncStatus.syncing() = SyncSyncing;
  const factory SyncStatus.success() = SyncSuccess;
  const factory SyncStatus.paused({required String reason}) = SyncPaused;
  const factory SyncStatus.failing({required String message}) = SyncFailing;
}
