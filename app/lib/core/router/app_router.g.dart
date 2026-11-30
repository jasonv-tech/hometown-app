// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app router. Two StatefulShellRoutes (contractor / consumer) plus shared
/// pushes. The top-level redirect implements the no-login-on-open and
/// onboarding gate from docs/04 + docs/06 (Rule 1).

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

/// The app router. Two StatefulShellRoutes (contractor / consumer) plus shared
/// pushes. The top-level redirect implements the no-login-on-open and
/// onboarding gate from docs/04 + docs/06 (Rule 1).

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// The app router. Two StatefulShellRoutes (contractor / consumer) plus shared
  /// pushes. The top-level redirect implements the no-login-on-open and
  /// onboarding gate from docs/04 + docs/06 (Rule 1).
  AppRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appRouterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return appRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$appRouterHash() => r'082e47053f5416144f9139f153a79183e3fc966b';
