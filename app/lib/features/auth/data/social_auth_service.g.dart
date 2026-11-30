// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'social_auth_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(socialAuthService)
final socialAuthServiceProvider = SocialAuthServiceProvider._();

final class SocialAuthServiceProvider
    extends
        $FunctionalProvider<
          SocialAuthService,
          SocialAuthService,
          SocialAuthService
        >
    with $Provider<SocialAuthService> {
  SocialAuthServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'socialAuthServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$socialAuthServiceHash();

  @$internal
  @override
  $ProviderElement<SocialAuthService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SocialAuthService create(Ref ref) {
    return socialAuthService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SocialAuthService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SocialAuthService>(value),
    );
  }
}

String _$socialAuthServiceHash() => r'0778a000ee9dcf187269ac70928b0b0048546f6b';
