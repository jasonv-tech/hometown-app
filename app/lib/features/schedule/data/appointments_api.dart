import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/storage/hive_service.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/core/sync/sync_coordinator.dart';
import 'package:hometown_workforce/core/sync/sync_operation.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'appointments_api.g.dart';

const _cacheKey = 'consumer_appointments';

/// A consumer-facing appointment row, flattened for the schedule list/detail.
class ConsumerAppointment {
  const ConsumerAppointment({
    required this.id,
    required this.serviceTitle,
    required this.contractorName,
    required this.status,
    this.startsAt,
    this.address,
    this.priceLabel,
    this.rating,
  });

  factory ConsumerAppointment.fromJson(Map<String, dynamic> json) {
    // The /api/appointments index returns the raw model (scheduled_at, details),
    // so accept those plus the flattened aliases (starts_at, address) for
    // forward-compat. Times are parsed to local.
    String? str(List<String> keys) {
      for (final k in keys) {
        final v = json[k];
        if (v is String && v.isNotEmpty) return v;
      }
      return null;
    }

    final startRaw = str(['starts_at', 'scheduled_at']);
    return ConsumerAppointment(
      id: '${json['id']}',
      serviceTitle: str(['service_title']) ?? 'Appointment',
      contractorName: str(['contractor_name', 'company_name']) ?? '',
      status: str(['status']) ?? 'scheduled',
      startsAt: startRaw == null
          ? null
          : DateTime.tryParse(startRaw)?.toLocal(),
      address: str(['service_address', 'address', 'details']),
      priceLabel: str(['price_label', 'price_range']),
      rating: (json['rating'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'service_title': serviceTitle,
    'contractor_name': contractorName,
    'status': status,
    'starts_at': startsAt?.toIso8601String(),
    'address': address,
    'price_label': priceLabel,
    'rating': rating,
  };

  final String id;
  final String serviceTitle;
  final String contractorName;
  final String status;
  final DateTime? startsAt;
  final String? address;
  final String? priceLabel;

  /// The star rating the client already left (1-5), or null if not yet rated.
  final int? rating;

  bool get isRated => (rating ?? 0) > 0;
}

/// Online-first appointments read for the consumer schedule, mirrored to Hive
/// so the list + detail stay available offline. Cancels write through the
/// outbox (docs/06 Rule 5).
class AppointmentsApi {
  AppointmentsApi(this._client, this._outbox);

  final ApiClient _client;
  final Outbox _outbox;

  /// Pull appointments, cache the snapshot, and return it. Falls back to the
  /// cached snapshot when the request fails (offline).
  Future<Result<List<ConsumerAppointment>>> list() async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        ApiEndpoints.appointments,
      );
      // The endpoint returns {"appointments": [...]}; accept {"data": [...]}
      // too for forward-compat. (Reading only 'data' is why the agenda was
      // always empty.)
      final raw =
          (res.data?['appointments'] ?? res.data?['data']) as List? ?? const [];
      final list = raw
          .whereType<Map<String, dynamic>>()
          .map(ConsumerAppointment.fromJson)
          .toList();
      await _cache(list);
      return Success(list);
    } on DioException catch (e) {
      final cached = cachedSnapshot();
      if (cached.isNotEmpty) return Success(cached);
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('appointments.list failed', error: e, stackTrace: st);
      final cached = cachedSnapshot();
      if (cached.isNotEmpty) return Success(cached);
      return const Fail(
        Failure.unexpected(message: 'Could not load your schedule.'),
      );
    }
  }

  /// Read a single appointment from the cached snapshot (offline-safe).
  ConsumerAppointment? cachedById(String id) {
    for (final a in cachedSnapshot()) {
      if (a.id == id) return a;
    }
    return null;
  }

  /// The server-side chat thread id linked to this appointment (the show
  /// endpoint eager-loads `thread`; the index does not). Null when the
  /// appointment has no thread or the request fails.
  Future<String?> threadRemoteId(String id) async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        ApiEndpoints.appointment(id),
      );
      final appt = res.data?['appointment'] as Map<String, dynamic>?;
      final thread = appt?['thread'] as Map<String, dynamic>?;
      final threadId = thread?['id'];
      return threadId == null ? null : '$threadId';
    } on DioException catch (e) {
      Log.w('appointments.threadRemoteId failed: ${ApiClient.mapError(e)}');
      return null;
    } on Object catch (e, st) {
      Log.e('appointments.threadRemoteId failed', error: e, stackTrace: st);
      return null;
    }
  }

  /// Cancel an appointment: hit the cloud, then enqueue the offline sync.
  Future<Result<Unit>> cancel(String id) async {
    try {
      await _client.dio.post<void>(ApiEndpoints.appointmentCancel(id));
    } on DioException catch (e) {
      // Keep going: the outbox will retry the cancel when back online.
      Log.w('appointments.cancel online failed: ${ApiClient.mapError(e)}');
    } on Object catch (e, st) {
      Log.e('appointments.cancel failed', error: e, stackTrace: st);
    }
    try {
      await _outbox.enqueue(SyncOperation.appointmentCancel, {
        'appointment_remote_id': id,
      });
      return const Success(unit);
    } on Object catch (e, st) {
      Log.e('appointments.cancel enqueue failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not cancel the appointment.'),
      );
    }
  }

  /// Reschedule an appointment to a new start time: hit the cloud, then
  /// enqueue the offline sync (same resilience pattern as [cancel]).
  Future<Result<Unit>> reschedule(String id, DateTime startsAt) async {
    final iso = startsAt.toUtc().toIso8601String();
    try {
      await _client.dio.post<void>(
        ApiEndpoints.appointmentReschedule(id),
        data: {'starts_at': iso},
      );
      // The move landed. Queueing it as well would post it a second time —
      // the endpoint does not honour Idempotency-Key — which spends the
      // second of the two allowed reschedules and then comes back 409 against
      // the reservation the first call just made.
      return const Success(unit);
    } on DioException catch (e) {
      // A refusal is not an outage. The server checks whether anyone is
      // already booked at the new time and answers 409; queueing that for
      // later retry would replay a move it has already rejected, and the
      // sheet would close saying "Job saved" while the calendar disagreed.
      // Only an unreachable server earns the offline path.
      //
      // 429 is the exception: it means "not now", not "no". sync_coordinator
      // carves it out of the same rule for exactly this reason.
      final status = e.response?.statusCode;
      if (status != null && status >= 400 && status < 500 && status != 429) {
        return Fail(ApiClient.mapError(e));
      }
      Log.w('appointments.reschedule online failed: ${ApiClient.mapError(e)}');
    } on Object catch (e, st) {
      Log.e('appointments.reschedule failed', error: e, stackTrace: st);
    }
    try {
      await _outbox.enqueue(SyncOperation.appointmentReschedule, {
        'appointment_remote_id': id,
        'starts_at': iso,
      });
      return const Success(unit);
    } on Object catch (e, st) {
      Log.e('appointments.reschedule enqueue failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not reschedule the appointment.'),
      );
    }
  }

  /// Rate a completed appointment (1-5 stars + optional review). Online
  /// call + outbox fallback, like [cancel].
  Future<Result<Unit>> rate(String id, int rating, String? review) async {
    try {
      await _client.dio.post<void>(
        ApiEndpoints.appointmentRate(id),
        data: {'rating': rating, 'review': review},
      );
    } on DioException catch (e) {
      Log.w('appointments.rate online failed: ${ApiClient.mapError(e)}');
    } on Object catch (e, st) {
      Log.e('appointments.rate failed', error: e, stackTrace: st);
    }
    try {
      await _outbox.enqueue(SyncOperation.appointmentRate, {
        'appointment_remote_id': id,
        'rating': rating,
        'review': review,
      });
      return const Success(unit);
    } on Object catch (e, st) {
      Log.e('appointments.rate enqueue failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not submit the review.'),
      );
    }
  }

  List<ConsumerAppointment> cachedSnapshot() {
    final raw = HiveService.cache.get(_cacheKey);
    if (raw is! List) return const [];
    return raw
        .whereType<Map<dynamic, dynamic>>()
        .map((m) => ConsumerAppointment.fromJson(m.cast<String, dynamic>()))
        .toList();
  }

  Future<void> _cache(List<ConsumerAppointment> list) =>
      HiveService.cache.put(_cacheKey, [for (final a in list) a.toJson()]);
}

@riverpod
AppointmentsApi appointmentsApi(Ref ref) =>
    AppointmentsApi(ref.watch(apiClientProvider), ref.watch(outboxProvider));

/// The consumer's appointments. Online-first with a Hive snapshot fallback.
///
/// Manual [FutureProvider]: a generated provider would need a `.g.dart`; the
/// thin unwrap reads just as clearly declared by hand.
final consumerAppointmentsProvider =
    FutureProvider.autoDispose<List<ConsumerAppointment>>((ref) async {
      final result = await ref.watch(appointmentsApiProvider).list();
      return switch (result) {
        Success(:final value) => value,
        // AsyncValue surfaces errors by throwing; the schedule page renders its
        // empty state on the error branch.
        // ignore: only_throw_errors
        Fail(:final failure) => throw failure,
      };
    });
