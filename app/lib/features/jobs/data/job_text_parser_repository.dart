import 'package:dio/dio.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'job_text_parser_repository.g.dart';

/// One parsed punch-list task: just a title and an optional room. The app
/// assigns the stable id and done=false when it turns these into real tasks.
class ParsedTask {
  const ParsedTask({required this.title, this.section});

  final String title;
  final String? section;
}

/// Structured job fields extracted from a free-text message. Every field is
/// optional — the contractor reviews and edits before saving the job.
class ParsedJob {
  const ParsedJob({
    this.serviceTitle,
    this.serviceDescription,
    this.address,
    this.contactName,
    this.contactPhone,
    this.contactEmail,
    this.scheduledAt,
    this.tasks = const [],
    this.confidence = 0,
  });

  factory ParsedJob.fromJson(Map<String, dynamic> j) => ParsedJob(
    serviceTitle: _str(j['service_title']),
    serviceDescription: _str(j['service_description']),
    address: _str(j['address']),
    contactName: _str(j['contact_name']),
    contactPhone: _str(j['contact_phone']),
    scheduledAt: DateTime.tryParse(
      _str(j['scheduled_at_iso']) ?? '',
    )?.toLocal(),
    tasks: [
      if (j['tasks'] is List)
        for (final t in (j['tasks'] as List).whereType<Map<String, dynamic>>())
          if (_str(t['title']) case final title?)
            ParsedTask(title: title, section: _str(t['section'])),
    ],
    confidence: (j['confidence'] as num?)?.toDouble() ?? 0,
  );

  static String? _str(Object? v) =>
      (v is String && v.trim().isNotEmpty) ? v.trim() : null;

  final String? serviceTitle;
  final String? serviceDescription;
  final String? address;
  final String? contactName;
  final String? contactPhone;
  final String? contactEmail;
  final DateTime? scheduledAt;
  final List<ParsedTask> tasks;
  final double confidence;

  /// True when there's at least a service title or a punch list to pre-fill.
  bool get hasContent =>
      serviceTitle != null || serviceDescription != null || tasks.isNotEmpty;

  /// Enough to identify a person. A phone alone is enough to file the job
  /// under someone, and a name alone is enough to stop calling them nobody.
  bool get hasContact => contactName != null || contactPhone != null;
}

/// Calls the Laravel `/api/jobs/parse-text` endpoint to turn a message the
/// contractor received into structured job fields. Online-required (the LLM
/// runs server-side); offline returns a clear failure.
class JobTextParserRepository {
  JobTextParserRepository(this._client);
  final ApiClient _client;

  Future<Result<ParsedJob>> parse(String text) async {
    try {
      final res = await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.jobParseText,
        data: {
          'text': text,
          'now': DateTime.now().toIso8601String(),
        },
      );
      final body = res.data?['data'];
      if (body is! Map) {
        return const Fail(
          Failure.unexpected(message: "Couldn't read that message."),
        );
      }
      return Success(ParsedJob.fromJson(body.cast<String, dynamic>()));
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('jobTextParser.parse failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: "Couldn't read that message."),
      );
    }
  }
}

@riverpod
JobTextParserRepository jobTextParserRepository(Ref ref) =>
    JobTextParserRepository(ref.watch(apiClientProvider));
