import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/utils/logger.dart';

/// Sentinel so an optional field can distinguish "not provided" (omit) from an
/// explicit `null` (clear the value server-side).
const Object kOmit = Object();

/// Thin wrapper over the account endpoints (profile, avatar, password, delete,
/// and the password-reset flow). Returns [Result] so callers never deal with a
/// raw [DioException].
class AccountRepository {
  AccountRepository(this._client);

  final ApiClient _client;

  Future<Result<Unit>> updateProfile({
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? businessName,
    double? hourlyRate,
    String? serviceAreaZip,
    int? serviceRadiusMi,
    String? language,
    String? timezone,
    List<String>? trades,
    Object? minLeadMinutes = kOmit,
  }) => _send(
    () => _client.dio.put<Map<String, dynamic>>(
      ApiEndpoints.profile,
      data: {
        'first_name': ?firstName,
        'last_name': ?lastName,
        'email': ?email,
        'phone': ?phone,
        'business_name': ?businessName,
        'hourly_rate': ?hourlyRate,
        'service_area_zip': ?serviceAreaZip,
        'service_radius_mi': ?serviceRadiusMi,
        'language': ?language,
        'timezone': ?timezone,
        'trades': ?trades,
        // Sent only when the caller opts in. `null` clears it (reset to
        // default); the kOmit sentinel omits it so nothing changes.
        if (!identical(minLeadMinutes, kOmit))
          'min_lead_minutes': minLeadMinutes,
      },
    ),
  );

  /// The public social profile (headline, bio, years, collab) — PATCH
  /// /social/me/profile. Separate from the account [updateProfile] above.
  Future<Result<Unit>> updateSocialProfile({
    String? headline,
    String? bioLong,
    int? yearsExperience,
    bool? availableForCollab,
  }) => _send(
    () => _client.dio.patch<Map<String, dynamic>>(
      ApiEndpoints.socialMeProfile,
      data: {
        'headline': ?headline,
        'bio_long': ?bioLong,
        'years_experience': ?yearsExperience,
        'available_for_collab': ?availableForCollab,
      },
    ),
  );

  /// Returns the new absolute avatar URL from the server so the caller can
  /// apply it immediately (the cloud is the source of truth).
  Future<Result<String?>> uploadAvatar(String path) async {
    try {
      final form = FormData.fromMap({
        'avatar': await MultipartFile.fromFile(path),
      });
      final res = await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.avatar,
        data: form,
      );
      return Success(res.data?['avatar_url'] as String?);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('account.uploadAvatar failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not update your photo.'),
      );
    }
  }

  Future<Result<Unit>> uploadCover(String path) => _send(() async {
    final form = FormData.fromMap({
      'cover': await MultipartFile.fromFile(path),
    });
    return _client.dio.post<Map<String, dynamic>>(
      ApiEndpoints.socialMeCover,
      data: form,
    );
  });

  Future<Result<Unit>> changePassword(String current, String next) => _send(
    () => _client.dio.put<Map<String, dynamic>>(
      ApiEndpoints.password,
      data: {'current_password': current, 'password': next},
    ),
  );

  Future<Result<Unit>> deleteAccount() => _send(
    () => _client.dio.delete<Map<String, dynamic>>(ApiEndpoints.accountDelete),
  );

  Future<Result<Unit>> sendResetCode(String email) => _send(
    () => _client.dio.post<Map<String, dynamic>>(
      ApiEndpoints.passwordSendCode,
      data: {'email': email},
    ),
  );

  Future<Result<Unit>> verifyResetCode({
    required String email,
    required String code,
    required String password,
  }) => _send(
    () => _client.dio.post<Map<String, dynamic>>(
      ApiEndpoints.passwordVerifyCode,
      data: {'email': email, 'code': code, 'password': password},
    ),
  );

  /// Runs an HTTP call and folds any error into a [Failure].
  Future<Result<Unit>> _send(
    Future<Response<Map<String, dynamic>>> Function() call,
  ) async {
    try {
      await call();
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (_) {
      return const Fail(
        Failure.unexpected(message: 'Something went wrong. Please try again.'),
      );
    }
  }
}

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => AccountRepository(ref.watch(apiClientProvider)),
);
