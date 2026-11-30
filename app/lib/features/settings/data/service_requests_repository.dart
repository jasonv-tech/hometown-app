import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/utils/logger.dart';

/// A trade the pro can file a new service under.
class SpecialtyOption {
  const SpecialtyOption({required this.slug, required this.name});
  final String slug;
  final String name;
}

/// A service the pro asked Hometown to price, and where it stands.
class OwnServiceRequest {
  const OwnServiceRequest({required this.name, required this.status});
  final String name;

  /// submitted, approved or rejected.
  final String status;
}

/// What the "Propose a service" form offers, and the pro's earlier requests.
class ServiceRequestForm {
  const ServiceRequestForm({
    required this.specialties,
    required this.regions,
    required this.mine,
    this.home,
  });

  factory ServiceRequestForm.fromJson(Map<String, dynamic> json) =>
      ServiceRequestForm(
        specialties: (json['specialties'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(
              (s) => SpecialtyOption(
                slug: '${s['slug']}',
                name: '${s['name']}',
              ),
            )
            .toList(),
        regions: (json['regions'] as List<dynamic>? ?? const [])
            .map((r) => '$r')
            .toList(),
        home: json['home'] as String?,
        mine: (json['mine'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(
              (r) => OwnServiceRequest(
                name: '${r['name']}',
                status: '${r['status']}',
              ),
            )
            .toList(),
      );

  final List<SpecialtyOption> specialties;

  /// Pricing region codes, like US-MS.
  final List<String> regions;

  /// The pro's own region, checked by default; null when it is not offered.
  final String? home;
  final List<OwnServiceRequest> mine;
}

/// Reads the form's choices and sends a proposal; the team answers by email.
class ServiceRequestsRepository {
  ServiceRequestsRepository(this._client);
  final ApiClient _client;

  Future<Result<ServiceRequestForm>> form() async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        ApiEndpoints.serviceRequests,
      );
      return Success(
        ServiceRequestForm.fromJson(
          (res.data?['data'] as Map<String, dynamic>?) ?? const {},
        ),
      );
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('serviceRequests.form failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not load the form.'),
      );
    }
  }

  /// [pricedBy] is how the service is counted: each, linear_foot, sq_ft,
  /// room, hour or job.
  Future<Result<Unit>> propose({
    required String name,
    required String specialtySlug,
    required String pricedBy,
    required List<String> regions,
  }) async {
    try {
      await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.serviceRequests,
        data: {
          'proposed_name': name,
          'specialty_slug': specialtySlug,
          'unit': pricedBy,
          'regions': regions,
        },
      );
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('serviceRequests.propose failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not send the proposal.'),
      );
    }
  }
}

final serviceRequestsRepositoryProvider = Provider<ServiceRequestsRepository>(
  (ref) => ServiceRequestsRepository(ref.watch(apiClientProvider)),
);

final serviceRequestFormProvider =
    FutureProvider.autoDispose<ServiceRequestForm>((ref) async {
      final result = await ref.watch(serviceRequestsRepositoryProvider).form();
      return switch (result) {
        Success(:final value) => value,
        // ignore: only_throw_errors — AsyncValue surfaces errors by throwing.
        Fail(:final failure) => throw failure,
      };
    });
