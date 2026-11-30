// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_task_photo_sync.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(jobTaskPhotoSync)
final jobTaskPhotoSyncProvider = JobTaskPhotoSyncProvider._();

final class JobTaskPhotoSyncProvider
    extends
        $FunctionalProvider<
          JobTaskPhotoSync,
          JobTaskPhotoSync,
          JobTaskPhotoSync
        >
    with $Provider<JobTaskPhotoSync> {
  JobTaskPhotoSyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'jobTaskPhotoSyncProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$jobTaskPhotoSyncHash();

  @$internal
  @override
  $ProviderElement<JobTaskPhotoSync> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  JobTaskPhotoSync create(Ref ref) {
    return jobTaskPhotoSync(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(JobTaskPhotoSync value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<JobTaskPhotoSync>(value),
    );
  }
}

String _$jobTaskPhotoSyncHash() => r'66bce52a1cced35769e4b25f0cb043a6f796c0ac';
