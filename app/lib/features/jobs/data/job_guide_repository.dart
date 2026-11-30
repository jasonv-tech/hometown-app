import 'package:dio/dio.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:hometown_workforce/features/jobs/domain/job_guide.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'job_guide_repository.g.dart';

/// The How To Guide button on the New Job form.
///
/// Online only, and deliberately not queued for later: this fills a box the
/// contractor is looking at right now, and a guide that arrives after they
/// have saved the job is worse than a message saying it did not.
class JobGuideRepository {
  JobGuideRepository(this._client);

  /// Two model calls happen behind this — classify the scope, then write the
  /// method — so the default 20s receive timeout is not enough. It is the same
  /// cap that produced the estimator's old "request failed".
  static final _aiOptions = Options(
    receiveTimeout: const Duration(seconds: 90),
    sendTimeout: const Duration(seconds: 90),
  );

  final ApiClient _client;

  Future<Result<JobGuide>> forJob({
    required String serviceTitle,
    String? notes,
  }) async {
    try {
      final res = await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.jobHowTo,
        data: {'service_title': serviceTitle, 'notes': ?notes},
        options: _aiOptions,
      );

      final body = res.data?['data'];
      if (body is! Map) {
        return const Fail(
          Failure.unexpected(message: "Couldn't write the guide."),
        );
      }

      return Success(JobGuide.fromJson(body.cast<String, dynamic>()));
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('jobGuide.forJob failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: "Couldn't write the guide."),
      );
    }
  }
}

@riverpod
JobGuideRepository jobGuideRepository(Ref ref) =>
    JobGuideRepository(ref.watch(apiClientProvider));
