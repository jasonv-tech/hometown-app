import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';

/// Submits a contractor verification (KYC) application and reads its status.
/// Multipart upload for the ID + selfie + portfolio photos.
class VerificationRepository {
  VerificationRepository(this._client);

  final ApiClient _client;

  Future<Result<Unit>> submit({
    required String businessName,
    required String serviceAreaZip,
    required int serviceRadiusMi,
    required String idFrontPath,
    required String idBackPath,
    required String selfiePath,
    required bool agreed,
    String? ein,
    List<String> portfolioPaths = const [],
  }) async {
    try {
      final map = <String, dynamic>{
        'business_name': businessName,
        'ein': ?ein,
        'service_area_zip': serviceAreaZip,
        'service_radius_mi': serviceRadiusMi,
        'agreed': agreed,
        'id_front': await MultipartFile.fromFile(idFrontPath),
        'id_back': await MultipartFile.fromFile(idBackPath),
        'selfie': await MultipartFile.fromFile(selfiePath),
      };
      for (var i = 0; i < portfolioPaths.length; i++) {
        map['portfolio[$i]'] = await MultipartFile.fromFile(portfolioPaths[i]);
      }
      await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.verificationSubmit,
        data: FormData.fromMap(map),
      );
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (_) {
      return const Fail(
        Failure.unexpected(
          message: 'We could not submit your application. Please try again.',
        ),
      );
    }
  }

  /// Records (or revokes) the user's SMS opt-in consent for 10DLC compliance.
  Future<Result<Unit>> smsOptIn({
    required String phone,
    required bool consent,
  }) async {
    try {
      await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.smsOptIn,
        data: {'phone': phone, 'consent': consent},
      );
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (_) {
      return const Fail(
        Failure.unexpected(
          message: 'We could not save your SMS sign-up. Please try again.',
        ),
      );
    }
  }

  /// Current verification status string (e.g. `pending`, `approved`). On
  /// failure returns a [Failure] the UI can fall back on.
  Future<Result<String>> status() async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        ApiEndpoints.verificationStatus,
      );
      final data = res.data ?? const {};
      final status = (data['status'] as String?) ?? 'pending';
      return Success(status);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (_) {
      return const Fail(
        Failure.unexpected(message: 'Could not load verification status.'),
      );
    }
  }
}

final verificationRepositoryProvider = Provider<VerificationRepository>(
  (ref) => VerificationRepository(ref.watch(apiClientProvider)),
);
