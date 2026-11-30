// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entitlements_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(entitlementsService)
final entitlementsServiceProvider = EntitlementsServiceProvider._();

final class EntitlementsServiceProvider
    extends
        $FunctionalProvider<
          EntitlementsService,
          EntitlementsService,
          EntitlementsService
        >
    with $Provider<EntitlementsService> {
  EntitlementsServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'entitlementsServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$entitlementsServiceHash();

  @$internal
  @override
  $ProviderElement<EntitlementsService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  EntitlementsService create(Ref ref) {
    return entitlementsService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EntitlementsService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EntitlementsService>(value),
    );
  }
}

String _$entitlementsServiceHash() =>
    r'd5175f00f0937bde3e9d8653499ca93041cdc671';

/// The current entitlements, mirrored to Hive so gating is correct on the first
/// frame (docs/06 Rule 3) before RevenueCat refreshes in the background.

@ProviderFor(EntitlementsController)
final entitlementsControllerProvider = EntitlementsControllerProvider._();

/// The current entitlements, mirrored to Hive so gating is correct on the first
/// frame (docs/06 Rule 3) before RevenueCat refreshes in the background.
final class EntitlementsControllerProvider
    extends $NotifierProvider<EntitlementsController, Entitlements> {
  /// The current entitlements, mirrored to Hive so gating is correct on the first
  /// frame (docs/06 Rule 3) before RevenueCat refreshes in the background.
  EntitlementsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'entitlementsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$entitlementsControllerHash();

  @$internal
  @override
  EntitlementsController create() => EntitlementsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Entitlements value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Entitlements>(value),
    );
  }
}

String _$entitlementsControllerHash() =>
    r'b21ab147a0eac136f4e85df8a053f228e742591b';

/// The current entitlements, mirrored to Hive so gating is correct on the first
/// frame (docs/06 Rule 3) before RevenueCat refreshes in the background.

abstract class _$EntitlementsController extends $Notifier<Entitlements> {
  Entitlements build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<Entitlements, Entitlements>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Entitlements, Entitlements>,
              Entitlements,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Whether the user has Tier 1 (pro tools). Drives soft + hard gating.

@ProviderFor(hasTier1)
final hasTier1Provider = HasTier1Provider._();

/// Whether the user has Tier 1 (pro tools). Drives soft + hard gating.

final class HasTier1Provider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the user has Tier 1 (pro tools). Drives soft + hard gating.
  HasTier1Provider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hasTier1Provider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hasTier1Hash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return hasTier1(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$hasTier1Hash() => r'e8e7d84a2a311f5ab162905305ceebcb68d5dd85';

/// Whether the user has Tier 2 (business line).

@ProviderFor(hasTier2)
final hasTier2Provider = HasTier2Provider._();

/// Whether the user has Tier 2 (business line).

final class HasTier2Provider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the user has Tier 2 (business line).
  HasTier2Provider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hasTier2Provider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hasTier2Hash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return hasTier2(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$hasTier2Hash() => r'b61f3d422da2124873e894eefeaa45d92dd18f2d';

/// Whether the server opened [feature] for this account.

@ProviderFor(hasFeature)
final hasFeatureProvider = HasFeatureFamily._();

/// Whether the server opened [feature] for this account.

final class HasFeatureProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the server opened [feature] for this account.
  HasFeatureProvider._({
    required HasFeatureFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'hasFeatureProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$hasFeatureHash();

  @override
  String toString() {
    return r'hasFeatureProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    final argument = this.argument as String;
    return hasFeature(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is HasFeatureProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$hasFeatureHash() => r'61b82942a7211ca45c5588d406a00cfbcb8fd26e';

/// Whether the server opened [feature] for this account.

final class HasFeatureFamily extends $Family
    with $FunctionalFamilyOverride<bool, String> {
  HasFeatureFamily._()
    : super(
        retry: null,
        name: r'hasFeatureProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Whether the server opened [feature] for this account.

  HasFeatureProvider call(String feature) =>
      HasFeatureProvider._(argument: feature, from: this);

  @override
  String toString() => r'hasFeatureProvider';
}
