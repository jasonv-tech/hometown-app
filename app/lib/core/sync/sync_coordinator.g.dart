// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_coordinator.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides the [Outbox] over the shared database.

@ProviderFor(outbox)
final outboxProvider = OutboxProvider._();

/// Provides the [Outbox] over the shared database.

final class OutboxProvider extends $FunctionalProvider<Outbox, Outbox, Outbox>
    with $Provider<Outbox> {
  /// Provides the [Outbox] over the shared database.
  OutboxProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'outboxProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$outboxHash();

  @$internal
  @override
  $ProviderElement<Outbox> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Outbox create(Ref ref) {
    return outbox(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Outbox value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Outbox>(value),
    );
  }
}

String _$outboxHash() => r'46faf006a228482cca22e8cb673360a3af122232';

/// The single brain that pushes the outbox to the cloud and pulls deltas back.
///
/// Drains FIFO with idempotency keys (safe replay), parks an entry after
/// [_maxAttempts] failures, then pulls cloud deltas. Runs when online + signed
/// in; offline or anonymous, the outbox simply accumulates locally (docs/06).

@ProviderFor(SyncCoordinator)
final syncCoordinatorProvider = SyncCoordinatorProvider._();

/// The single brain that pushes the outbox to the cloud and pulls deltas back.
///
/// Drains FIFO with idempotency keys (safe replay), parks an entry after
/// [_maxAttempts] failures, then pulls cloud deltas. Runs when online + signed
/// in; offline or anonymous, the outbox simply accumulates locally (docs/06).
final class SyncCoordinatorProvider
    extends $NotifierProvider<SyncCoordinator, SyncStatus> {
  /// The single brain that pushes the outbox to the cloud and pulls deltas back.
  ///
  /// Drains FIFO with idempotency keys (safe replay), parks an entry after
  /// [_maxAttempts] failures, then pulls cloud deltas. Runs when online + signed
  /// in; offline or anonymous, the outbox simply accumulates locally (docs/06).
  SyncCoordinatorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncCoordinatorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncCoordinatorHash();

  @$internal
  @override
  SyncCoordinator create() => SyncCoordinator();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncStatus value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncStatus>(value),
    );
  }
}

String _$syncCoordinatorHash() => r'3ee273b524f3910d5faf39ac676eae89a9b8bdab';

/// The single brain that pushes the outbox to the cloud and pulls deltas back.
///
/// Drains FIFO with idempotency keys (safe replay), parks an entry after
/// [_maxAttempts] failures, then pulls cloud deltas. Runs when online + signed
/// in; offline or anonymous, the outbox simply accumulates locally (docs/06).

abstract class _$SyncCoordinator extends $Notifier<SyncStatus> {
  SyncStatus build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<SyncStatus, SyncStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SyncStatus, SyncStatus>,
              SyncStatus,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
