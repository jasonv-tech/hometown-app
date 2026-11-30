// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'receipt_photo_sync.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(receiptPhotoSync)
final receiptPhotoSyncProvider = ReceiptPhotoSyncProvider._();

final class ReceiptPhotoSyncProvider
    extends
        $FunctionalProvider<
          ReceiptPhotoSync,
          ReceiptPhotoSync,
          ReceiptPhotoSync
        >
    with $Provider<ReceiptPhotoSync> {
  ReceiptPhotoSyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'receiptPhotoSyncProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$receiptPhotoSyncHash();

  @$internal
  @override
  $ProviderElement<ReceiptPhotoSync> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ReceiptPhotoSync create(Ref ref) {
    return receiptPhotoSync(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReceiptPhotoSync value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReceiptPhotoSync>(value),
    );
  }
}

String _$receiptPhotoSyncHash() => r'd3fca461dfda5ae894f70a4f338e8b8a733c9d16';
