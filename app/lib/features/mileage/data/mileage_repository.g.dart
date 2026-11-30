// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mileage_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(mileageRepository)
final mileageRepositoryProvider = MileageRepositoryProvider._();

final class MileageRepositoryProvider
    extends
        $FunctionalProvider<
          MileageRepository,
          MileageRepository,
          MileageRepository
        >
    with $Provider<MileageRepository> {
  MileageRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mileageRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mileageRepositoryHash();

  @$internal
  @override
  $ProviderElement<MileageRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MileageRepository create(Ref ref) {
    return mileageRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MileageRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MileageRepository>(value),
    );
  }
}

String _$mileageRepositoryHash() => r'79f71b9b15ed6cc9f731d2a75d5669a88cf612fa';
