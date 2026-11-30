// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'receipt_ocr_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(receiptOcrService)
final receiptOcrServiceProvider = ReceiptOcrServiceProvider._();

final class ReceiptOcrServiceProvider
    extends
        $FunctionalProvider<
          ReceiptOcrService,
          ReceiptOcrService,
          ReceiptOcrService
        >
    with $Provider<ReceiptOcrService> {
  ReceiptOcrServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'receiptOcrServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$receiptOcrServiceHash();

  @$internal
  @override
  $ProviderElement<ReceiptOcrService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReceiptOcrService create(Ref ref) {
    return receiptOcrService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReceiptOcrService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReceiptOcrService>(value),
    );
  }
}

String _$receiptOcrServiceHash() => r'9679caccc66830ddf52cba32925d48cfb3c421ac';
