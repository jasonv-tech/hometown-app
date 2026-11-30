// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'estimates_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(estimatesRepository)
final estimatesRepositoryProvider = EstimatesRepositoryProvider._();

final class EstimatesRepositoryProvider
    extends
        $FunctionalProvider<
          EstimatesRepository,
          EstimatesRepository,
          EstimatesRepository
        >
    with $Provider<EstimatesRepository> {
  EstimatesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'estimatesRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$estimatesRepositoryHash();

  @$internal
  @override
  $ProviderElement<EstimatesRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  EstimatesRepository create(Ref ref) {
    return estimatesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EstimatesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EstimatesRepository>(value),
    );
  }
}

String _$estimatesRepositoryHash() =>
    r'a98ddd690f6e0a4a0aee29e9a41eb3ce340eb309';
