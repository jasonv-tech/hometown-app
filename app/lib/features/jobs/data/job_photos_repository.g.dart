// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_photos_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(jobPhotosRepository)
final jobPhotosRepositoryProvider = JobPhotosRepositoryProvider._();

final class JobPhotosRepositoryProvider
    extends
        $FunctionalProvider<
          JobPhotosRepository,
          JobPhotosRepository,
          JobPhotosRepository
        >
    with $Provider<JobPhotosRepository> {
  JobPhotosRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'jobPhotosRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$jobPhotosRepositoryHash();

  @$internal
  @override
  $ProviderElement<JobPhotosRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  JobPhotosRepository create(Ref ref) {
    return jobPhotosRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(JobPhotosRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<JobPhotosRepository>(value),
    );
  }
}

String _$jobPhotosRepositoryHash() =>
    r'8de8c9b9bf3802dadb42307ee8c2b5e9cbdc5d1b';
