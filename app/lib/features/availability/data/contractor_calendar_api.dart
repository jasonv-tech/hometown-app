import 'package:dio/dio.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/storage/hive_service.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'contractor_calendar_api.g.dart';

/// A merged calendar event (a consumer appointment) the contractor sees on
/// their agenda alongside their own jobs.
class CalendarEvent {
  const CalendarEvent({
    required this.id,
    required this.title,
    required this.start,
    this.end,
    this.status = 'scheduled',
  });

  /// Null when the payload has no parseable start (filtered by callers) rather
  /// than fabricating a "now" event.
  static CalendarEvent? fromJson(Map<String, dynamic> j) {
    final start = DateTime.tryParse(j['start'] as String? ?? '')?.toLocal();
    if (start == null) return null;
    return CalendarEvent(
      id: '${j['id']}',
      title: (j['title'] as String?) ?? 'Appointment',
      start: start,
      end: j['end'] is String
          ? DateTime.tryParse(j['end'] as String)?.toLocal()
          : null,
      status: (j['status'] as String?) ?? 'scheduled',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'start': start.toIso8601String(),
    if (end != null) 'end': end!.toIso8601String(),
    'status': status,
  };

  final String id;
  final String title;
  final DateTime start;
  final DateTime? end;
  final String status;
}

/// Online-first client for the contractor's appointment feed, with a Hive
/// snapshot fallback so the agenda still shows the last-known appointments
/// offline. Fails soft (returns the snapshot or empty) — never throws into UI.
class ContractorCalendarApi {
  ContractorCalendarApi(this._dio);
  final Dio _dio;

  static String _cacheKey(DateTime month) =>
      'contractor_calendar_events_'
      '${month.year}-${month.month.toString().padLeft(2, '0')}';

  /// Fetches the padded range covering the month grid (7 leading + up to 14
  /// trailing adjacent-month cells) so busy dots at month edges stay correct.
  Future<List<CalendarEvent>> eventsForMonth(DateTime month) async {
    final first = DateTime(month.year, month.month);
    final start = first.subtract(const Duration(days: 7));
    final end = DateTime(
      month.year,
      month.month + 1,
      0,
    ).add(const Duration(days: 14));
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.contractorCalendarEvents,
        queryParameters: {
          'start': start.toIso8601String(),
          'end': end.toIso8601String(),
        },
      );
      final list = (res.data?['events'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(CalendarEvent.fromJson)
          .whereType<CalendarEvent>()
          .toList();
      await HiveService.cache.put(
        _cacheKey(first),
        [for (final e in list) e.toJson()],
      );
      return list;
    } on DioException catch (e) {
      Log.w('contractor calendar events failed: ${e.message}');
      return _snapshot(first);
    }
  }

  List<CalendarEvent> _snapshot(DateTime month) {
    final raw = HiveService.cache.get(_cacheKey(month));
    if (raw is! List) return const [];
    return raw
        .whereType<Map<dynamic, dynamic>>()
        .map((m) => CalendarEvent.fromJson(m.cast<String, dynamic>()))
        .whereType<CalendarEvent>()
        .toList();
  }
}

@riverpod
ContractorCalendarApi contractorCalendarApi(Ref ref) =>
    ContractorCalendarApi(ref.watch(apiClientProvider).dio);

/// Family keyed by normalized month (year+month, day 1) so each visible month
/// fetches and caches its own appointments.
@riverpod
Future<List<CalendarEvent>> contractorEvents(Ref ref, DateTime month) => ref
    .watch(contractorCalendarApiProvider)
    .eventsForMonth(DateTime(month.year, month.month));
