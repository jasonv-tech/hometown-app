// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_text_parser_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(jobTextParserRepository)
final jobTextParserRepositoryProvider = JobTextParserRepositoryProvider._();

final class JobTextParserRepositoryProvider
    extends
        $FunctionalProvider<
          JobTextParserRepository,
          JobTextParserRepository,
          JobTextParserRepository
        >
    with $Provider<JobTextParserRepository> {
  JobTextParserRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'jobTextParserRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$jobTextParserRepositoryHash();

  @$internal
  @override
  $ProviderElement<JobTextParserRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  JobTextParserRepository create(Ref ref) {
    return jobTextParserRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(JobTextParserRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<JobTextParserRepository>(value),
    );
  }
}

String _$jobTextParserRepositoryHash() =>
    r'c501ee3a7c79d70e460280274d61dada71b6b5c0';
