// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointments_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appointmentsApi)
final appointmentsApiProvider = AppointmentsApiProvider._();

final class AppointmentsApiProvider
    extends
        $FunctionalProvider<AppointmentsApi, AppointmentsApi, AppointmentsApi>
    with $Provider<AppointmentsApi> {
  AppointmentsApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appointmentsApiProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appointmentsApiHash();

  @$internal
  @override
  $ProviderElement<AppointmentsApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppointmentsApi create(Ref ref) {
    return appointmentsApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppointmentsApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppointmentsApi>(value),
    );
  }
}

String _$appointmentsApiHash() => r'796c5e9245f616e7ac88f2ca9581e29c536d65e9';
