import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';

/// Sends in-app bug reports and suggestions (with an optional screenshot) to
/// the backend feedback queue.
class FeedbackRepository {
  FeedbackRepository(this._client);

  final ApiClient _client;

  Future<Result<Unit>> submit({
    required String type,
    required String message,
    String? screenshotPath,
    String? appVersion,
  }) async {
    try {
      final form = FormData.fromMap({
        'type': type,
        'message': message,
        'app_version': ?appVersion,
        'platform': defaultTargetPlatform.name,
        if (screenshotPath != null)
          'screenshot': await MultipartFile.fromFile(screenshotPath),
      });
      await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.feedback,
        data: form,
      );
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (_) {
      return const Fail(
        Failure.unexpected(message: 'Could not send your feedback. Please try again.'),
      );
    }
  }
}

final feedbackRepositoryProvider = Provider<FeedbackRepository>(
  (ref) => FeedbackRepository(ref.watch(apiClientProvider)),
);
