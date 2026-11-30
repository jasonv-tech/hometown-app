import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'job_showcase_repository.g.dart';

/// Whether a finished job can go on the public wall, and what is missing when
/// it cannot.
///
/// [blockedBecause] carries one sentence, not a list. A contractor who is told
/// four things are wrong closes the screen; one thing is something they can go
/// and do, and the next answer names the next one.
class ShowcaseState {
  const ShowcaseState({
    required this.showcased,
    required this.canShow,
    this.blockedBecause,
    this.finalPrice,
    this.state,
  });

  factory ShowcaseState.fromJson(Map<String, dynamic> j) => ShowcaseState(
    showcased: j['showcased'] == true,
    canShow: j['can_show'] == true,
    blockedBecause: j['blocked_because'] as String?,
    finalPrice: (j['final_price'] as num?)?.toDouble(),
    state: j['state'] as String?,
  );

  final bool showcased;
  final bool canShow;
  final String? blockedBecause;

  /// What the job actually came to: labour plus materials, or the estimate
  /// when there are no totals. The same number a stranger will read.
  final double? finalPrice;

  /// Two letters, read off the job's address.
  final String? state;
}

/// Putting finished work on the public wall, and taking it back down.
///
/// Online only, deliberately. Publishing somebody's house to the open internet
/// is not a write to queue and forget about: the contractor has to be told it
/// actually happened, and a refusal has to arrive while they are still looking
/// at the job.
class JobShowcaseRepository {
  JobShowcaseRepository(this._client);
  final ApiClient _client;

  Future<Result<ShowcaseState>> status(String jobClientId) async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        ApiEndpoints.jobShowcase(jobClientId),
      );
      final body = res.data?['data'];
      if (body is! Map) {
        return const Fail(Failure.unexpected(message: 'Could not read that.'));
      }
      return Success(ShowcaseState.fromJson(body.cast<String, dynamic>()));
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('jobShowcase.status failed', error: e, stackTrace: st);
      return const Fail(Failure.unexpected(message: 'Could not read that.'));
    }
  }

  Future<Result<Unit>> publish(String jobClientId) async {
    try {
      await _client.dio.post<void>(ApiEndpoints.jobShowcase(jobClientId));
      return const Success(unit);
    } on DioException catch (e) {
      // The server checks the job again before it publishes, so a 422 here is
      // its reason and not an outage: it is what the contractor needs to read.
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('jobShowcase.publish failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not publish that job.'),
      );
    }
  }

  Future<Result<Unit>> withdraw(String jobClientId) async {
    try {
      await _client.dio.delete<void>(ApiEndpoints.jobShowcase(jobClientId));
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('jobShowcase.withdraw failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not take that job down.'),
      );
    }
  }
}

@riverpod
JobShowcaseRepository jobShowcaseRepository(Ref ref) =>
    JobShowcaseRepository(ref.watch(apiClientProvider));

/// The showcase state for one job.
///
/// Keyed on the job's client id AND its updatedAt, because the price and the
/// state are computed server-side from the row: edit the job and both change.
/// Keyed on the id alone the answer was cached across an edit, and since the
/// job detail page stays mounted behind the edit sheet, the card kept showing
/// the old figures. A contractor could preview $2,600 in Texas, change the
/// materials and the address, and publish $5,650 in Mississippi — the screen
/// this feature calls the consent showing neither number.
///
/// It also un-sticks the other direction: "Add a before photo." stops being
/// the answer the moment the photo is added.
typedef ShowcaseKey = ({String clientId, int version});

final jobShowcaseProvider = FutureProvider.autoDispose
    .family<ShowcaseState, ShowcaseKey>((ref, key) async {
      final result = await ref
          .watch(jobShowcaseRepositoryProvider)
          .status(key.clientId);
      return result.fold(
        (s) => s,
        (f) => throw Exception(f.toString()),
      );
    });
