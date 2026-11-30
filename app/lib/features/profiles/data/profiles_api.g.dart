// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profiles_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(profilesApi)
final profilesApiProvider = ProfilesApiProvider._();

final class ProfilesApiProvider
    extends $FunctionalProvider<ProfilesApi, ProfilesApi, ProfilesApi>
    with $Provider<ProfilesApi> {
  ProfilesApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profilesApiProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profilesApiHash();

  @$internal
  @override
  $ProviderElement<ProfilesApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ProfilesApi create(Ref ref) {
    return profilesApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProfilesApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProfilesApi>(value),
    );
  }
}

String _$profilesApiHash() => r'3481241b7229343824f2024330b885230bfc45b2';
