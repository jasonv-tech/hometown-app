// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'theme_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The user's theme-mode preference, persisted in Hive `settings_box`.
/// Defaults to system. Dark is the design-system default look, but we respect
/// the OS unless the user explicitly overrides.

@ProviderFor(ThemeModeController)
final themeModeControllerProvider = ThemeModeControllerProvider._();

/// The user's theme-mode preference, persisted in Hive `settings_box`.
/// Defaults to system. Dark is the design-system default look, but we respect
/// the OS unless the user explicitly overrides.
final class ThemeModeControllerProvider
    extends $NotifierProvider<ThemeModeController, ThemeMode> {
  /// The user's theme-mode preference, persisted in Hive `settings_box`.
  /// Defaults to system. Dark is the design-system default look, but we respect
  /// the OS unless the user explicitly overrides.
  ThemeModeControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'themeModeControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$themeModeControllerHash();

  @$internal
  @override
  ThemeModeController create() => ThemeModeController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeMode>(value),
    );
  }
}

String _$themeModeControllerHash() =>
    r'd7f3e965d9b0ce5e7d4cba73695c268f6089aa2c';

/// The user's theme-mode preference, persisted in Hive `settings_box`.
/// Defaults to system. Dark is the design-system default look, but we respect
/// the OS unless the user explicitly overrides.

abstract class _$ThemeModeController extends $Notifier<ThemeMode> {
  ThemeMode build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<ThemeMode, ThemeMode>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ThemeMode, ThemeMode>,
              ThemeMode,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
