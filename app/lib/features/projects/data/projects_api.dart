import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/storage/hive_service.dart';
import 'package:hometown_workforce/core/utils/logger.dart';

const _cacheKey = 'consumer_projects_snapshot';

/// One step inside a consumer project (docs C-04). Steps start `planned`,
/// become `booked` once linked to an appointment, and end `done`.
class ProjectStep {
  const ProjectStep({
    required this.id,
    required this.title,
    required this.status,
    this.appointmentId,
    this.appointmentAt,
    this.providerName,
  });

  factory ProjectStep.fromJson(Map<String, dynamic> json) {
    final appt = (json['appointment'] as Map?)?.cast<String, dynamic>();
    return ProjectStep(
      id: (json['id'] as num).toInt(),
      title: (json['title'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'planned',
      appointmentId: appt == null ? null : '${appt['id']}',
      appointmentAt: appt?['scheduled_at'] is String
          ? DateTime.tryParse(appt!['scheduled_at'] as String)?.toLocal()
          : null,
      providerName: appt?['provider_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'status': status,
    if (appointmentId != null)
      'appointment': {
        'id': appointmentId,
        'scheduled_at': appointmentAt?.toIso8601String(),
        'provider_name': providerName,
        'status': null,
      },
  };

  final int id;
  final String title;
  final String status;
  final String? appointmentId;
  final DateTime? appointmentAt;
  final String? providerName;

  bool get isPlanned => status == 'planned';
  bool get isDone => status == 'done';
}

/// A consumer project: an umbrella over several bookable steps.
class ConsumerProject {
  const ConsumerProject({
    required this.id,
    required this.title,
    required this.status,
    required this.steps,
    required this.doneCount,
    required this.totalCount,
    this.description,
    this.nextVisitAt,
    this.nextVisitTitle,
  });

  factory ConsumerProject.fromJson(Map<String, dynamic> json) {
    return ConsumerProject(
      id: (json['id'] as num).toInt(),
      title: (json['title'] as String?) ?? '',
      description: json['description'] as String?,
      status: (json['status'] as String?) ?? 'active',
      steps: (json['steps'] as List? ?? const [])
          .whereType<Map<dynamic, dynamic>>()
          .map((m) => ProjectStep.fromJson(m.cast<String, dynamic>()))
          .toList(),
      doneCount: (json['done_count'] as num?)?.toInt() ?? 0,
      totalCount: (json['total_count'] as num?)?.toInt() ?? 0,
      nextVisitAt: json['next_visit_at'] is String
          ? DateTime.tryParse(json['next_visit_at'] as String)?.toLocal()
          : null,
      nextVisitTitle: json['next_visit_title'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'status': status,
    'steps': [for (final s in steps) s.toJson()],
    'done_count': doneCount,
    'total_count': totalCount,
    'next_visit_at': nextVisitAt?.toIso8601String(),
    'next_visit_title': nextVisitTitle,
  };

  final int id;
  final String title;
  final String? description;
  final String status;
  final List<ProjectStep> steps;
  final int doneCount;
  final int totalCount;
  final DateTime? nextVisitAt;
  final String? nextVisitTitle;

  bool get isActive => status == 'active';
}

/// The AI planner's proposal for a new project.
class ProjectPlan {
  const ProjectPlan({required this.title, required this.steps});
  final String title;
  final List<String> steps;
}

/// Online-first projects read, mirrored to Hive so the list stays available
/// offline (same pattern as the consumer schedule). Writes are online-only:
/// a project mutates server state shared with appointments.
class ProjectsApi {
  ProjectsApi(this._client);

  final ApiClient _client;

  Future<Result<List<ConsumerProject>>> list() async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        ApiEndpoints.projects,
      );
      final list = (res.data?['data'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ConsumerProject.fromJson)
          .toList();
      await HiveService.cache.put(_cacheKey, [
        for (final p in list) p.toJson(),
      ]);
      return Success(list);
    } on DioException catch (e) {
      final cached = cachedSnapshot();
      if (cached.isNotEmpty) return Success(cached);
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('projects.list failed', error: e, stackTrace: st);
      final cached = cachedSnapshot();
      if (cached.isNotEmpty) return Success(cached);
      return const Fail(
        Failure.unexpected(message: 'Could not load your projects.'),
      );
    }
  }

  List<ConsumerProject> cachedSnapshot() {
    final raw = HiveService.cache.get(_cacheKey);
    if (raw is! List) return const [];
    return raw
        .whereType<Map<dynamic, dynamic>>()
        .map((m) => ConsumerProject.fromJson(m.cast<String, dynamic>()))
        .toList();
  }

  /// AI planner: description -> proposed title + steps. Errors map to a
  /// single-step fallback server-side, so this only fails when offline.
  Future<Result<ProjectPlan>> plan(String description) async {
    try {
      final res = await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.projectsPlan,
        data: {'description': description},
      );
      final data = (res.data?['data'] as Map?)?.cast<String, dynamic>() ?? {};
      return Success(
        ProjectPlan(
          title: (data['title'] as String?) ?? '',
          steps: (data['steps'] as List? ?? const [])
              .whereType<Map<dynamic, dynamic>>()
              .map((s) => '${s['title']}')
              .where((t) => t.isNotEmpty)
              .toList(),
        ),
      );
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    }
  }

  Future<Result<ConsumerProject>> create({
    required String title,
    String? description,
    List<String> steps = const [],
  }) => _write(
    () => _client.dio.post<Map<String, dynamic>>(
      ApiEndpoints.projects,
      data: {
        'title': title,
        'description': description,
        'steps': [
          for (final s in steps) {'title': s},
        ],
      },
    ),
  );

  Future<Result<ConsumerProject>> setStatus(int id, String status) => _write(
    () => _client.dio.patch<Map<String, dynamic>>(
      ApiEndpoints.project(id),
      data: {'status': status},
    ),
  );

  Future<Result<Unit>> delete(int id) async {
    try {
      await _client.dio.delete<void>(ApiEndpoints.project(id));
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    }
  }

  Future<Result<ConsumerProject>> addStep(int id, String title) => _write(
    () => _client.dio.post<Map<String, dynamic>>(
      ApiEndpoints.projectSteps(id),
      data: {'title': title},
    ),
  );

  Future<Result<ConsumerProject>> updateStep(
    int id,
    int stepId, {
    String? status,
    String? appointmentId,
  }) => _write(
    () => _client.dio.patch<Map<String, dynamic>>(
      ApiEndpoints.projectStep(id, stepId),
      data: {
        'status': ?status,
        'appointment_id': ?(appointmentId == null
            ? null
            : int.tryParse(appointmentId)),
      },
    ),
  );

  Future<Result<ConsumerProject>> removeStep(int id, int stepId) => _write(
    () => _client.dio.delete<Map<String, dynamic>>(
      ApiEndpoints.projectStep(id, stepId),
    ),
  );

  Future<Result<ConsumerProject>> _write(
    Future<Response<Map<String, dynamic>>> Function() call,
  ) async {
    try {
      final res = await call();
      final data = (res.data?['data'] as Map?)?.cast<String, dynamic>();
      if (data == null) {
        return const Fail(
          Failure.unexpected(message: 'Malformed project response.'),
        );
      }
      return Success(ConsumerProject.fromJson(data));
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('projects.write failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not update the project.'),
      );
    }
  }
}

final projectsApiProvider = Provider<ProjectsApi>(
  (ref) => ProjectsApi(ref.watch(apiClientProvider)),
);

/// The consumer's projects. Online-first with a Hive snapshot fallback.
final consumerProjectsProvider =
    FutureProvider.autoDispose<List<ConsumerProject>>((ref) async {
      final result = await ref.watch(projectsApiProvider).list();
      return switch (result) {
        Success(:final value) => value,
        // AsyncValue surfaces errors by throwing; the projects page renders
        // its empty state on the error branch.
        // ignore: only_throw_errors
        Fail(:final failure) => throw failure,
      };
    });
