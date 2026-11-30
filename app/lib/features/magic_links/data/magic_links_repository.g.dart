// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'magic_links_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(magicLinksRepository)
final magicLinksRepositoryProvider = MagicLinksRepositoryProvider._();

final class MagicLinksRepositoryProvider
    extends
        $FunctionalProvider<
          MagicLinksRepository,
          MagicLinksRepository,
          MagicLinksRepository
        >
    with $Provider<MagicLinksRepository> {
  MagicLinksRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'magicLinksRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$magicLinksRepositoryHash();

  @$internal
  @override
  $ProviderElement<MagicLinksRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MagicLinksRepository create(Ref ref) {
    return magicLinksRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MagicLinksRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MagicLinksRepository>(value),
    );
  }
}

String _$magicLinksRepositoryHash() =>
    r'd555ff2765a8b40bb26843dfb562ec00bfe1e365';
