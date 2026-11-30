// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_photo_sync.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(jobPhotoSync)
final jobPhotoSyncProvider = JobPhotoSyncProvider._();

final class JobPhotoSyncProvider
    extends $FunctionalProvider<JobPhotoSync, JobPhotoSync, JobPhotoSync>
    with $Provider<JobPhotoSync> {
  JobPhotoSyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'jobPhotoSyncProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$jobPhotoSyncHash();

  @$internal
  @override
  $ProviderElement<JobPhotoSync> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  JobPhotoSync create(Ref ref) {
    return jobPhotoSync(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(JobPhotoSync value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<JobPhotoSync>(value),
    );
  }
}

String _$jobPhotoSyncHash() => r'71d3b9176641cd44bf41b1ad741cd35cf75b2bf4';
