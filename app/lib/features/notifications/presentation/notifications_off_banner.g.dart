// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notifications_off_banner.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether this device may show notifications. Re-read on resume, so coming
/// back from the OS settings updates the UI instead of showing a stale state.

@ProviderFor(NotificationPermission)
final notificationPermissionProvider = NotificationPermissionProvider._();

/// Whether this device may show notifications. Re-read on resume, so coming
/// back from the OS settings updates the UI instead of showing a stale state.
final class NotificationPermissionProvider
    extends $AsyncNotifierProvider<NotificationPermission, bool> {
  /// Whether this device may show notifications. Re-read on resume, so coming
  /// back from the OS settings updates the UI instead of showing a stale state.
  NotificationPermissionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationPermissionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationPermissionHash();

  @$internal
  @override
  NotificationPermission create() => NotificationPermission();
}

String _$notificationPermissionHash() =>
    r'e0dddce373c67d2acd50127eb260916279710df9';

/// Whether this device may show notifications. Re-read on resume, so coming
/// back from the OS settings updates the UI instead of showing a stale state.

abstract class _$NotificationPermission extends $AsyncNotifier<bool> {
  FutureOr<bool> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
