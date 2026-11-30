// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'locale_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The user's language override, persisted in Hive settings. Null follows the
/// device locale (the default). The app ships full English + Spanish.

@ProviderFor(LocaleController)
final localeControllerProvider = LocaleControllerProvider._();

/// The user's language override, persisted in Hive settings. Null follows the
/// device locale (the default). The app ships full English + Spanish.
final class LocaleControllerProvider
    extends $NotifierProvider<LocaleController, Locale?> {
  /// The user's language override, persisted in Hive settings. Null follows the
  /// device locale (the default). The app ships full English + Spanish.
  LocaleControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localeControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localeControllerHash();

  @$internal
  @override
  LocaleController create() => LocaleController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Locale? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Locale?>(value),
    );
  }
}

String _$localeControllerHash() => r'45df67b9d296c9c1dfca7d2e081d018f7617fb6e';

/// The user's language override, persisted in Hive settings. Null follows the
/// device locale (the default). The app ships full English + Spanish.

abstract class _$LocaleController extends $Notifier<Locale?> {
  Locale? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<Locale?, Locale?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Locale?, Locale?>,
              Locale?,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
