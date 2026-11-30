// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'punch_list_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(punchListRepository)
final punchListRepositoryProvider = PunchListRepositoryProvider._();

final class PunchListRepositoryProvider
    extends
        $FunctionalProvider<
          PunchListRepository,
          PunchListRepository,
          PunchListRepository
        >
    with $Provider<PunchListRepository> {
  PunchListRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'punchListRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$punchListRepositoryHash();

  @$internal
  @override
  $ProviderElement<PunchListRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PunchListRepository create(Ref ref) {
    return punchListRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PunchListRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PunchListRepository>(value),
    );
  }
}

String _$punchListRepositoryHash() =>
    r'7889ca58d3201841c00327f5768db71d58a327b8';
