// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Which UI surface the user is currently in (contractor vs consumer).

@ProviderFor(ActiveSurface)
final activeSurfaceProvider = ActiveSurfaceProvider._();

/// Which UI surface the user is currently in (contractor vs consumer).
final class ActiveSurfaceProvider
    extends $NotifierProvider<ActiveSurface, UserRole> {
  /// Which UI surface the user is currently in (contractor vs consumer).
  ActiveSurfaceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeSurfaceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeSurfaceHash();

  @$internal
  @override
  ActiveSurface create() => ActiveSurface();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UserRole value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UserRole>(value),
    );
  }
}

String _$activeSurfaceHash() => r'8d3e72485739dd4196d1688faadd6f3ab5913175';

/// Which UI surface the user is currently in (contractor vs consumer).

abstract class _$ActiveSurface extends $Notifier<UserRole> {
  UserRole build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<UserRole, UserRole>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<UserRole, UserRole>,
              UserRole,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// The local owner id used to scope every Drift row. For anonymous users this
/// is a stable temporary `local_<uuid>`; on sign-in it is replaced with the
/// real account id and existing rows are reassigned (docs/06 Rule 4).
/// Repositories watch this provider so they never touch a notifier directly.

@ProviderFor(ownerUserId)
final ownerUserIdProvider = OwnerUserIdProvider._();

/// The local owner id used to scope every Drift row. For anonymous users this
/// is a stable temporary `local_<uuid>`; on sign-in it is replaced with the
/// real account id and existing rows are reassigned (docs/06 Rule 4).
/// Repositories watch this provider so they never touch a notifier directly.

final class OwnerUserIdProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// The local owner id used to scope every Drift row. For anonymous users this
  /// is a stable temporary `local_<uuid>`; on sign-in it is replaced with the
  /// real account id and existing rows are reassigned (docs/06 Rule 4).
  /// Repositories watch this provider so they never touch a notifier directly.
  OwnerUserIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ownerUserIdProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ownerUserIdHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return ownerUserId(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$ownerUserIdHash() => r'496fee78a03b318ff02ac2883df444f2606d591b';

/// Whether onboarding has been completed. Gates the initial route.

@ProviderFor(OnboardingStatus)
final onboardingStatusProvider = OnboardingStatusProvider._();

/// Whether onboarding has been completed. Gates the initial route.
final class OnboardingStatusProvider
    extends $NotifierProvider<OnboardingStatus, bool> {
  /// Whether onboarding has been completed. Gates the initial route.
  OnboardingStatusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onboardingStatusProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onboardingStatusHash();

  @$internal
  @override
  OnboardingStatus create() => OnboardingStatus();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$onboardingStatusHash() => r'428e27013ecf04f5e5972352936e2e6386664673';

/// Whether onboarding has been completed. Gates the initial route.

abstract class _$OnboardingStatus extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Latched when the API returns 401 for an authenticated call (Sanctum token
/// revoked server-side). app.dart listens and forces a local re-login.

@ProviderFor(SessionExpired)
final sessionExpiredProvider = SessionExpiredProvider._();

/// Latched when the API returns 401 for an authenticated call (Sanctum token
/// revoked server-side). app.dart listens and forces a local re-login.
final class SessionExpiredProvider
    extends $NotifierProvider<SessionExpired, bool> {
  /// Latched when the API returns 401 for an authenticated call (Sanctum token
  /// revoked server-side). app.dart listens and forces a local re-login.
  SessionExpiredProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionExpiredProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionExpiredHash();

  @$internal
  @override
  SessionExpired create() => SessionExpired();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$sessionExpiredHash() => r'de94603f298ec31761d9f294d8a2921efb746389';

/// Latched when the API returns 401 for an authenticated call (Sanctum token
/// revoked server-side). app.dart listens and forces a local re-login.

abstract class _$SessionExpired extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// The store link of the update the server requires, or null while the app
/// version is still served (a 426 from any call sets it).

@ProviderFor(UpgradeRequired)
final upgradeRequiredProvider = UpgradeRequiredProvider._();

/// The store link of the update the server requires, or null while the app
/// version is still served (a 426 from any call sets it).
final class UpgradeRequiredProvider
    extends $NotifierProvider<UpgradeRequired, String?> {
  /// The store link of the update the server requires, or null while the app
  /// version is still served (a 426 from any call sets it).
  UpgradeRequiredProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'upgradeRequiredProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$upgradeRequiredHash();

  @$internal
  @override
  UpgradeRequired create() => UpgradeRequired();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$upgradeRequiredHash() => r'441f173455a1bcb36191007bb582683ea5efcd25';

/// The store link of the update the server requires, or null while the app
/// version is still served (a 426 from any call sets it).

abstract class _$UpgradeRequired extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Whether a real (non-anonymous) account is signed in. Phase C wires the
/// actual auth state; for now it reflects the presence of a stored flag.

@ProviderFor(IsSignedIn)
final isSignedInProvider = IsSignedInProvider._();

/// Whether a real (non-anonymous) account is signed in. Phase C wires the
/// actual auth state; for now it reflects the presence of a stored flag.
final class IsSignedInProvider extends $NotifierProvider<IsSignedIn, bool> {
  /// Whether a real (non-anonymous) account is signed in. Phase C wires the
  /// actual auth state; for now it reflects the presence of a stored flag.
  IsSignedInProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isSignedInProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isSignedInHash();

  @$internal
  @override
  IsSignedIn create() => IsSignedIn();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$isSignedInHash() => r'02be73797d1ac5c0ea07848e739dcc8ab3259e6f';

/// Whether a real (non-anonymous) account is signed in. Phase C wires the
/// actual auth state; for now it reflects the presence of a stored flag.

abstract class _$IsSignedIn extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
