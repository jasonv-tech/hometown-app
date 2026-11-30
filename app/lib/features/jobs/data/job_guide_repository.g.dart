// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_guide_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(jobGuideRepository)
final jobGuideRepositoryProvider = JobGuideRepositoryProvider._();

final class JobGuideRepositoryProvider
    extends
        $FunctionalProvider<
          JobGuideRepository,
          JobGuideRepository,
          JobGuideRepository
        >
    with $Provider<JobGuideRepository> {
  JobGuideRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'jobGuideRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$jobGuideRepositoryHash();

  @$internal
  @override
  $ProviderElement<JobGuideRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  JobGuideRepository create(Ref ref) {
    return jobGuideRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(JobGuideRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<JobGuideRepository>(value),
    );
  }
}

String _$jobGuideRepositoryHash() =>
    r'd45dabca46a5a8953565cc35fd27ff57a081e705';
