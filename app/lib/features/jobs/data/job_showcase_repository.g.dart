// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_showcase_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(jobShowcaseRepository)
final jobShowcaseRepositoryProvider = JobShowcaseRepositoryProvider._();

final class JobShowcaseRepositoryProvider
    extends
        $FunctionalProvider<
          JobShowcaseRepository,
          JobShowcaseRepository,
          JobShowcaseRepository
        >
    with $Provider<JobShowcaseRepository> {
  JobShowcaseRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'jobShowcaseRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$jobShowcaseRepositoryHash();

  @$internal
  @override
  $ProviderElement<JobShowcaseRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  JobShowcaseRepository create(Ref ref) {
    return jobShowcaseRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(JobShowcaseRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<JobShowcaseRepository>(value),
    );
  }
}

String _$jobShowcaseRepositoryHash() =>
    r'53b4167ce6811b4469e4a7188879fbc05922227e';
