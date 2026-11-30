import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/features/prospects/domain/prospect.dart';

/// Contractor prospecting: find local businesses to sign up, then work the list.
///
/// Online-only on purpose, unlike the rest of the app. The business details
/// come from Google Places and may not be stored (Maps Platform terms §3.2.3),
/// so there is nothing to cache offline — only the server holds the place id
/// and our own status/notes against it.
class ProspectsRepository {
  ProspectsRepository(this._client);
  final ApiClient _client;

  /// Live search: a trade ("roofer") near a city or ZIP.
  Future<Result<List<Prospect>>> search({
    required String trade,
    required String location,
    int radiusMiles = 25,
  }) async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        ApiEndpoints.prospectSearch,
        queryParameters: {
          'trade': trade.trim(),
          'location': location.trim(),
          'radius_miles': radiusMiles,
        },
      );
      return Success(_list(res.data));
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    }
  }

  /// The saved list, with each business's details refreshed from Places.
  Future<Result<List<Prospect>>> list({ProspectStatus? status}) async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        ApiEndpoints.prospects,
        queryParameters: {if (status != null) 'status': status.wire},
      );
      return Success(_list(res.data));
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    }
  }

  /// Put a business on the list. Idempotent server-side on the place id.
  Future<Result<Prospect>> save(Prospect prospect, {String? trade}) async {
    try {
      final res = await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.prospects,
        data: {
          'place_id': prospect.placeId,
          if (trade != null && trade.trim().isNotEmpty) 'trade': trade.trim(),
        },
      );
      final data = (res.data?['data'] as Map?)?.cast<String, dynamic>();
      if (data == null) {
        return const Fail(Failure.unexpected(message: 'Could not save.'));
      }
      return Success(Prospect.fromJson(data));
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    }
  }

  Future<Result<Unit>> setStatus(int id, ProspectStatus status) async {
    try {
      await _client.dio.patch<Map<String, dynamic>>(
        ApiEndpoints.prospect(id),
        data: {'status': status.wire},
      );
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    }
  }

  Future<Result<Unit>> addNote(int id, String body) async {
    try {
      await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.prospectNotes(id),
        data: {'body': body.trim()},
      );
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    }
  }

  Future<Result<Unit>> remove(int id) async {
    try {
      await _client.dio.delete<Map<String, dynamic>>(ApiEndpoints.prospect(id));
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    }
  }

  List<Prospect> _list(Map<String, dynamic>? body) => [
    for (final r in (body?['data'] as List?) ?? const [])
      Prospect.fromJson((r as Map).cast<String, dynamic>()),
  ];
}

/// Declared by hand rather than generated: this feature has no `.g.dart`, and
/// the wiring is a single line either way.
final prospectsRepositoryProvider = Provider<ProspectsRepository>(
  (ref) => ProspectsRepository(ref.watch(apiClientProvider)),
);

/// The saved prospect list, optionally filtered by status.
final savedProspectsProvider = FutureProvider.autoDispose
    .family<List<Prospect>, ProspectStatus?>((ref, status) async {
      final result = await ref
          .watch(prospectsRepositoryProvider)
          .list(status: status);
      return switch (result) {
        Success(:final value) => value,
        // AsyncValue surfaces errors by throwing; the page renders the message
        // on the error branch.
        // ignore: only_throw_errors
        Fail(:final failure) => throw failure,
      };
    });
