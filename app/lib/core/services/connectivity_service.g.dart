// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connectivity_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Streams the raw connectivity result list from the OS.

@ProviderFor(connectivityChanges)
final connectivityChangesProvider = ConnectivityChangesProvider._();

/// Streams the raw connectivity result list from the OS.

final class ConnectivityChangesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ConnectivityResult>>,
          List<ConnectivityResult>,
          Stream<List<ConnectivityResult>>
        >
    with
        $FutureModifier<List<ConnectivityResult>>,
        $StreamProvider<List<ConnectivityResult>> {
  /// Streams the raw connectivity result list from the OS.
  ConnectivityChangesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectivityChangesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectivityChangesHash();

  @$internal
  @override
  $StreamProviderElement<List<ConnectivityResult>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ConnectivityResult>> create(Ref ref) {
    return connectivityChanges(ref);
  }
}

String _$connectivityChangesHash() =>
    r'47db3809209fab2489836c77fea1cd309e123dd3';

/// Whether the device currently has any network transport.
///
/// This is presence-of-transport, not reachability. The SyncCoordinator still
/// confirms real reachability before draining the outbox, but for UI banners
/// this is the right signal.

@ProviderFor(isOnline)
final isOnlineProvider = IsOnlineProvider._();

/// Whether the device currently has any network transport.
///
/// This is presence-of-transport, not reachability. The SyncCoordinator still
/// confirms real reachability before draining the outbox, but for UI banners
/// this is the right signal.

final class IsOnlineProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the device currently has any network transport.
  ///
  /// This is presence-of-transport, not reachability. The SyncCoordinator still
  /// confirms real reachability before draining the outbox, but for UI banners
  /// this is the right signal.
  IsOnlineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isOnlineProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isOnlineHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return isOnline(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$isOnlineHash() => r'52e003fa4e695f2d795ac988d4b0bbff0b821efa';
