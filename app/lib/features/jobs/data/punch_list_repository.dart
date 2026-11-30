import 'package:dio/dio.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:hometown_workforce/features/jobs/data/job_text_parser_repository.dart'
    show ParsedTask;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'punch_list_repository.g.dart';

/// Reads a photo of a punch list into structured tasks via the server vision
/// endpoint (Tier 1, online only). Returns [ParsedTask]s — the caller assigns
/// each a stable id and done=false when it drops them into the editor.
class PunchListRepository {
  PunchListRepository(this._client);

  /// Vision runs longer than the default receive timeout, like the estimator.
  static final _aiOptions = Options(
    receiveTimeout: const Duration(seconds: 90),
    sendTimeout: const Duration(seconds: 90),
  );
  final ApiClient _client;

  Future<Result<List<ParsedTask>>> parsePhotos(List<String> photoPaths) async {
    if (photoPaths.isEmpty) return const Success([]);
    try {
      final form = FormData.fromMap({
        'photos[]': [
          for (final path in photoPaths) await MultipartFile.fromFile(path),
        ],
      });
      final res = await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.punchListParsePhoto,
        data: form,
        options: _aiOptions,
      );
      final tasks = (res.data?['data'] as Map?)?['tasks'];
      return Success([
        if (tasks is List)
          for (final t in tasks.whereType<Map<String, dynamic>>())
            if (_str(t['title']) case final title?)
              ParsedTask(title: title, section: _str(t['section'])),
      ]);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('punchList.parsePhotos failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: "Couldn't read that list."),
      );
    }
  }

  static String? _str(Object? v) =>
      (v is String && v.trim().isNotEmpty) ? v.trim() : null;
}

@riverpod
PunchListRepository punchListRepository(Ref ref) =>
    PunchListRepository(ref.watch(apiClientProvider));
