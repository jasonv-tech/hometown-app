import 'package:dio/dio.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:hometown_workforce/features/ai_estimator/domain/estimate_draft.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'estimator_repository.g.dart';

/// Calls the AI photo estimator (docs/13). Multipart upload happens inline
/// (online only); the offline path is handled by the caller, which saves a
/// draft and shows `errorOfflineEstimate`.
class EstimatorRepository {
  EstimatorRepository(this._client);

  /// AI generation (vision + GPT) routinely runs longer than the default
  /// 20s receive timeout, especially the photo path on mobile networks —
  /// that 20s cap was the 'request failed' users hit. Give it room.
  static final _aiOptions = Options(
    receiveTimeout: const Duration(seconds: 90),
    sendTimeout: const Duration(seconds: 90),
  );
  final ApiClient _client;

  Future<Result<EstimateDraft>> analyze({
    required List<String> photoPaths,
    String? note,
    int? customerId,
    double? hourlyRate,
  }) async {
    try {
      final form = FormData.fromMap({
        'note': ?note,
        'customer_id': ?customerId,
        'hourly_rate': ?hourlyRate,
        'photos[]': [
          for (final path in photoPaths) await MultipartFile.fromFile(path),
        ],
      });
      final res = await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.estimatorPhoto,
        data: form,
        options: _aiOptions,
      );
      final data = res.data ?? const {};
      final body = (data['data'] as Map?)?.cast<String, dynamic>() ?? data;
      return Success(EstimateDraft.fromJson(body));
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('estimator.analyze failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not analyze the photos.'),
      );
    }
  }

  /// Text-only estimate (Describe tab): same endpoint, no photos.
  Future<Result<EstimateDraft>> analyzeText({
    required String description,
    int? customerId,
    double? hourlyRate,
  }) async {
    try {
      final res = await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.estimatorPhoto,
        data: {
          'note': description,
          'customer_id': ?customerId,
          'hourly_rate': ?hourlyRate,
        },
        options: _aiOptions,
      );
      final data = res.data ?? const {};
      final body = (data['data'] as Map?)?.cast<String, dynamic>() ?? data;
      return Success(EstimateDraft.fromJson(body));
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('estimator.analyzeText failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not build the estimate.'),
      );
    }
  }
}

@riverpod
EstimatorRepository estimatorRepository(Ref ref) =>
    EstimatorRepository(ref.watch(apiClientProvider));
