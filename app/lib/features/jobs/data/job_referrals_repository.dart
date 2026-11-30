import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/utils/logger.dart';

/// A pro the current contractor can hand a job off to.
class NearbyPro {
  const NearbyPro({
    required this.ownerUserId,
    required this.companyName,
    this.companyId,
    this.rating,
    this.earliestAvailable,
    this.favorite = false,
  });

  factory NearbyPro.fromJson(Map<String, dynamic> json) {
    // earliest_available may arrive as a string, or as a slot object (e.g.
    // {label/start/...}); accept either and never crash the whole list on it.
    final ea = json['earliest_available'];
    final earliest = switch (ea) {
      final String s => s,
      final Map<dynamic, dynamic> m =>
        (m['label'] ?? m['display'] ?? m['start'] ?? m['starts_at'])
            ?.toString(),
      _ => null,
    };
    return NearbyPro(
      ownerUserId: '${json['owner_user_id']}',
      companyName: (json['company_name'] as String?) ?? 'A local pro',
      companyId: (json['company_id'] as num?)?.toInt(),
      rating: (json['rating'] as num?)?.toDouble(),
      earliestAvailable: earliest,
      favorite: json['favorite'] == true,
    );
  }

  final String ownerUserId;
  final String companyName;
  final int? companyId;

  /// Starred by this pro: listed first whatever the distance.
  final bool favorite;
  final double? rating;
  final String? earliestAvailable;
}

/// A job another pro has handed to me and is waiting on an answer for.
class IncomingReferral {
  const IncomingReferral({
    required this.id,
    required this.serviceTitle,
    this.address,
    this.scheduledAt,
    this.priceMin,
    this.priceMax,
    this.reason,
    this.commissionBps = 0,
  });

  factory IncomingReferral.fromJson(Map<String, dynamic> json) {
    final appt = (json['appointment'] as Map<String, dynamic>?) ?? const {};
    return IncomingReferral(
      id: (json['id'] as num).toInt(),
      serviceTitle: (appt['service_title'] as String?) ?? 'A job',
      address: appt['service_address'] as String?,
      scheduledAt: DateTime.tryParse('${appt['scheduled_at'] ?? ''}'),
      priceMin: (appt['price_min'] as num?)?.toDouble(),
      priceMax: (appt['price_max'] as num?)?.toDouble(),
      reason: json['reason'] as String?,
      commissionBps: (json['commission_bps'] as num?)?.toInt() ?? 0,
    );
  }

  final int id;
  final String serviceTitle;
  final String? address;
  final DateTime? scheduledAt;
  final double? priceMin;
  final double? priceMax;
  final String? reason;

  /// The cut the pro who passed it asks for, in basis points (500 = 5 %).
  final int commissionBps;

  /// "5" for 500 basis points, "7.5" for 750.
  String get commissionPercent => commissionBps % 100 == 0
      ? '${commissionBps ~/ 100}'
      : (commissionBps / 100).toStringAsFixed(1);
}

/// A commission between two pros for a referred job, once its invoice is paid.
class ReferralSettlement {
  const ReferralSettlement({
    required this.id,
    required this.owe,
    required this.amountCents,
    required this.currency,
    required this.status,
    this.dueAt,
    this.settledAt,
  });

  factory ReferralSettlement.fromJson(Map<String, dynamic> json) =>
      ReferralSettlement(
        id: (json['id'] as num).toInt(),
        owe: json['owe'] == true,
        amountCents: (json['amount_cents'] as num?)?.toInt() ?? 0,
        currency: (json['currency'] as String?) ?? 'usd',
        status: (json['status'] as String?) ?? 'pending',
        dueAt: DateTime.tryParse('${json['due_at'] ?? ''}'),
        settledAt: DateTime.tryParse('${json['settled_at'] ?? ''}'),
      );

  final int id;

  /// True when this pro pays it; false when it is owed to them.
  final bool owe;
  final int amountCents;
  final String currency;
  final String status;
  final DateTime? dueAt;
  final DateTime? settledAt;

  bool get isSettled => settledAt != null;
}

/// Lists nearby pros for a job and records a referral hand-off. All calls fail
/// soft so a flaky network never crashes the job detail.
class JobReferralsRepository {
  JobReferralsRepository(this._client);
  final ApiClient _client;

  Future<Result<List<NearbyPro>>> nearbyPros(String appointmentId) async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        ApiEndpoints.jobReferralNearby(appointmentId),
      );
      final raw = (res.data?['pros'] as List?) ?? const [];
      return Success(
        raw.whereType<Map<String, dynamic>>().map(NearbyPro.fromJson).toList(),
      );
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('jobReferrals.nearbyPros failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not find pros near you.'),
      );
    }
  }

  /// Any pro on Hometown by name, for the ones outside the job's area.
  Future<Result<List<NearbyPro>>> searchPros(String query) async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        ApiEndpoints.prosSearch,
        queryParameters: {'q': query},
      );
      final raw = (res.data?['pros'] as List?) ?? const [];
      return Success(
        raw.whereType<Map<String, dynamic>>().map(NearbyPro.fromJson).toList(),
      );
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('jobReferrals.searchPros failed', error: e, stackTrace: st);
      return const Fail(Failure.unexpected(message: 'Could not search pros.'));
    }
  }

  /// Star a pro to keep at hand for referrals, or unstar them.
  Future<Result<Unit>> setFavorite(
    int companyId, {
    required bool favorite,
  }) async {
    try {
      if (favorite) {
        await _client.dio.post<Map<String, dynamic>>(
          ApiEndpoints.proFavorites,
          data: {'company_id': companyId},
        );
      } else {
        await _client.dio.delete<Map<String, dynamic>>(
          ApiEndpoints.proFavorite(companyId),
        );
      }
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('jobReferrals.setFavorite failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not save that pro.'),
      );
    }
  }

  /// Hand the job to the Hometown team to place by hand.
  ///
  /// Jason, 6 September: "If no contractor is 'signed up' in that service area
  /// then it would work like the website. The contractor just pushes a 'Refer'
  /// button and our staff will manually find someone."
  ///
  /// Most areas have no signed-up pro nearby yet, so the screen that exists to
  /// pass a job on ended in an empty list — a dead end exactly where a pro
  /// needed it, leaving the job on the calendar of someone who had already said
  /// they could not do it.
  Future<Result<Unit>> referToStaff({
    required String appointmentId,
    String? reason,
  }) async {
    try {
      await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.jobReferralToStaff,
        data: {
          'appointment_id': int.tryParse(appointmentId) ?? appointmentId,
          if (reason != null && reason.isNotEmpty) 'reason': reason,
        },
      );
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('jobReferrals.referToStaff failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not hand the job over.'),
      );
    }
  }

  /// Hand the job to [toUserId], asking [commissionBps] (0 to 2000) of what
  /// their invoice is paid; the server caps it at the referral terms' 20 %.
  Future<Result<Unit>> refer({
    required String appointmentId,
    required String toUserId,
    required int commissionBps,
    String? reason,
  }) async {
    try {
      await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.jobReferrals,
        data: {
          'appointment_id': int.tryParse(appointmentId) ?? appointmentId,
          'to_user_id': int.tryParse(toUserId) ?? toUserId,
          'commission_bps': commissionBps,
          if (reason != null && reason.isNotEmpty) 'reason': reason,
        },
      );
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('jobReferrals.refer failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not refer the job.'),
      );
    }
  }

  /// Jobs other pros have passed to me and are waiting on.
  Future<Result<List<IncomingReferral>>> inbox() async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        ApiEndpoints.jobReferralInbox,
      );
      final list = (res.data?['data'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(IncomingReferral.fromJson)
          .toList();
      return Success(list);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('jobReferrals.inbox failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not load your referrals.'),
      );
    }
  }

  /// What I owe or am owed for referred jobs, newest first.
  Future<Result<List<ReferralSettlement>>> settlements() async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        ApiEndpoints.jobReferralSettlements,
      );
      final list = (res.data?['data'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ReferralSettlement.fromJson)
          .toList();
      return Success(list);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('jobReferrals.settlements failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not load your referral payments.'),
      );
    }
  }

  /// Take the job. The appointment moves to my company server-side.
  Future<Result<Unit>> accept(int referralId) =>
      _answer(ApiEndpoints.jobReferralAccept(referralId), 'accept');

  /// Pass, so the pro who offered it can hand it to someone else.
  Future<Result<Unit>> decline(int referralId) =>
      _answer(ApiEndpoints.jobReferralDecline(referralId), 'decline');

  Future<Result<Unit>> _answer(String url, String what) async {
    try {
      await _client.dio.post<Map<String, dynamic>>(url);
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('jobReferrals.$what failed', error: e, stackTrace: st);
      return Fail(
        Failure.unexpected(message: 'Could not $what the referral.'),
      );
    }
  }
}

final jobReferralsRepositoryProvider = Provider<JobReferralsRepository>(
  (ref) => JobReferralsRepository(ref.watch(apiClientProvider)),
);

/// The pro's referral payments, for the Earnings screen. Empty on a failure:
/// the section is extra, and Earnings itself must still load.
final referralSettlementsProvider =
    FutureProvider.autoDispose<List<ReferralSettlement>>((ref) async {
      final result = await ref
          .watch(jobReferralsRepositoryProvider)
          .settlements();
      return switch (result) {
        Success(:final value) => value,
        Fail() => const <ReferralSettlement>[],
      };
    });

/// Nearby pros for a given appointment, fetched on demand by the refer sheet.
final nearbyProsProvider = FutureProvider.autoDispose
    .family<List<NearbyPro>, String>((ref, appointmentId) async {
      final result = await ref
          .watch(jobReferralsRepositoryProvider)
          .nearbyPros(appointmentId);
      return switch (result) {
        Success(:final value) => value,
        // ignore: only_throw_errors — AsyncValue surfaces errors by throwing.
        Fail(:final failure) => throw failure,
      };
    });
