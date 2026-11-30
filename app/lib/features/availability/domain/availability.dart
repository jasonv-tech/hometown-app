import 'dart:convert';

import 'package:hometown_workforce/core/db/database.dart';

/// One work window (wall-clock, the company's local time — NOT an instant).
class WorkSlot {
  const WorkSlot({required this.start, required this.end, this.days});

  factory WorkSlot.fromJson(Map<String, dynamic> j) => WorkSlot(
    start: (j['start'] as String?) ?? '08:00',
    end: (j['end'] as String?) ?? '18:00',
    days: (j['days'] as List?)?.map((e) => (e as num).toInt()).toList(),
  );

  /// 'HH:mm'
  final String start;
  final String end;

  /// ISO weekdays (1=Mon..7=Sun) this window applies to; null = all work days.
  final List<int>? days;

  Map<String, dynamic> toJson() => {
    'start': start,
    'end': end,
    if (days != null) 'days': days,
  };

  int get startMinutes => _toMinutes(start);
  int get endMinutes => _toMinutes(end);

  static int _toMinutes(String hhmm) {
    final parts = hhmm.split(':');
    return (int.tryParse(parts.first) ?? 0) * 60 +
        (parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0);
  }
}

/// What a [BusySlot] represents on the calendar. Both make the contractor
/// unavailable; they differ in what the calendar shows and in the colour.
enum BusyKind {
  /// "Tuesday I'm out 9am-2pm." Drawn red - simply not available.
  block,

  /// A personal appointment the contractor wants ON the calendar, with a name:
  /// the dentist, a kid's game. Drawn orange, and it can be dragged and edited
  /// like a job.
  personal;

  static BusyKind parse(String? raw) =>
      raw == 'personal' ? BusyKind.personal : BusyKind.block;
}

/// A one-off block of unavailable time on a specific date — e.g. "Tuesday I'm
/// out 9am–2pm" without taking the whole day off, or a personal appointment.
/// start/end are ISO instants.
class BusySlot {
  const BusySlot({
    required this.start,
    required this.end,
    this.reason = '',
    this.id,
    this.kind = BusyKind.block,
  });

  /// Parses an ISO instant pair to LOCAL DateTimes. Returns null on malformed
  /// input (callers filter these out) rather than fabricating a "now" block.
  static BusySlot? fromJson(Map<String, dynamic> j) {
    final start = DateTime.tryParse(j['start'] as String? ?? '')?.toLocal();
    final end = DateTime.tryParse(j['end'] as String? ?? '')?.toLocal();
    if (start == null || end == null) return null;
    return BusySlot(
      start: start,
      end: end,
      reason: (j['reason'] as String?) ?? '',
      id: j['id'] as String?,
      kind: BusyKind.parse(j['kind'] as String?),
    );
  }

  final DateTime start;
  final DateTime end;
  final String reason;

  /// Stable identity so a slot survives being edited or dragged. Null on rows
  /// written before this field existed; those fall back to matching on time.
  final String? id;

  final BusyKind kind;

  /// Serialized as absolute UTC instants so the server (and any timezone) reads
  /// the same moment — a local-without-offset ISO string would be ambiguous.
  /// Availability syncs as an opaque JSON blob, so new keys travel on their own
  /// with no migration.
  Map<String, dynamic> toJson() => {
    'start': start.toUtc().toIso8601String(),
    'end': end.toUtc().toIso8601String(),
    'reason': reason,
    if (id != null) 'id': id,
    'kind': kind.name,
  };

  BusySlot copyWith({
    DateTime? start,
    DateTime? end,
    String? reason,
    BusyKind? kind,
  }) => BusySlot(
    start: start ?? this.start,
    end: end ?? this.end,
    reason: reason ?? this.reason,
    id: id,
    kind: kind ?? this.kind,
  );

  /// Whether this slot touches [day] at all. Comparing only the START day made
  /// a block that runs past midnight vanish from the day it ends on.
  bool isOnDay(DateTime day) {
    final dayStart = DateTime(day.year, day.month, day.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    return start.isBefore(dayEnd) && end.isAfter(dayStart);
  }

  /// The slot's minutes-from-midnight span WITHIN [day], clipped to that day so
  /// a block crossing midnight draws correctly on both sides.
  (int, int) minutesOn(DateTime day) {
    final dayStart = DateTime(day.year, day.month, day.day);
    final from = start.isBefore(dayStart)
        ? 0
        : start.difference(dayStart).inMinutes;
    final to = end.difference(dayStart).inMinutes;
    return (from.clamp(0, 1440), to.clamp(0, 1440));
  }
}

/// The contractor's working availability, decoded from the Drift cache. Pure
/// helpers (isWorkDay / workWindowsFor / isOutsideHours) drive the agenda
/// shading without storing derived state.
class Availability {
  const Availability({
    required this.workDays,
    required this.slots,
    required this.vacationDays,
    required this.isActive,
    this.busySlots = const [],
  });

  factory Availability.fromRow(ContractorAvailabilityData row) {
    List<T> decode<T>(String? s, T Function(dynamic) map) {
      if (s == null || s.isEmpty) return <T>[];
      return (jsonDecode(s) as List).map(map).toList();
    }

    return Availability(
      workDays: decode<int>(row.workDaysJson, (e) => (e as num).toInt()),
      slots: decode<WorkSlot>(
        row.slotsJson,
        (e) => WorkSlot.fromJson((e as Map).cast<String, dynamic>()),
      ),
      vacationDays: decode<String>(row.vacationDaysJson, (e) => e as String),
      busySlots: decode<BusySlot?>(
        row.busySlotsJson,
        (e) => BusySlot.fromJson((e as Map).cast<String, dynamic>()),
      ).whereType<BusySlot>().toList(),
      isActive: row.isActive,
    );
  }

  /// Sensible default before the contractor has set anything: Mon–Fri, 8–6.
  factory Availability.defaults() => const Availability(
    workDays: [1, 2, 3, 4, 5],
    slots: [WorkSlot(start: '08:00', end: '18:00')],
    vacationDays: [],
    isActive: true,
  );

  final List<int> workDays; // ISO 1..7
  final List<WorkSlot> slots;
  final List<String> vacationDays; // 'yyyy-MM-dd'
  final List<BusySlot> busySlots; // one-off partial blocks
  final bool isActive;

  /// Per-weekday work windows, derived from [slots]. A day with no day-specific
  /// or global slot is treated as off. Lets each day carry its own hours.
  List<WorkSlot> windowsForWeekday(int weekday) =>
      slots.where((s) => s.days == null || s.days!.contains(weekday)).toList();

  Availability copyWith({
    List<int>? workDays,
    List<WorkSlot>? slots,
    List<String>? vacationDays,
    List<BusySlot>? busySlots,
  }) => Availability(
    workDays: workDays ?? this.workDays,
    slots: slots ?? this.slots,
    vacationDays: vacationDays ?? this.vacationDays,
    busySlots: busySlots ?? this.busySlots,
    isActive: isActive,
  );

  static String _dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  bool isVacation(DateTime day) => vacationDays.contains(_dateKey(day));

  bool isWorkDay(DateTime day) =>
      workDays.contains(day.weekday) && !isVacation(day);

  /// The work windows that apply on [day] (those with no day filter, or whose
  /// days include this weekday). Empty on non-work days.
  List<WorkSlot> workWindowsFor(DateTime day) {
    if (!isWorkDay(day)) return const [];
    return slots
        .where((s) => s.days == null || s.days!.contains(day.weekday))
        .toList();
  }

  /// True when a scheduled time falls outside every work window for its day —
  /// the agenda flags these with an amber "outside hours" badge.
  bool isOutsideHours(DateTime at) {
    final windows = workWindowsFor(at);
    if (windows.isEmpty) return true;
    final mins = at.hour * 60 + at.minute;
    return !windows.any((w) => mins >= w.startMinutes && mins < w.endMinutes);
  }

  /// The minutes of [day] outside every work window, as merged (start, end)
  /// spans from midnight. A non-work day or a vacation day is the whole day.
  ///
  /// The calendar only ever painted the explicit [busySlots], so a vacation day
  /// and a wide-open day looked exactly alike. Unavailable is really the
  /// INVERSE of the work windows; this derives it instead of storing it.
  List<(int, int)> offHoursSpansOn(DateTime day) {
    final windows = workWindowsFor(day);
    if (windows.isEmpty) return const [(0, 1440)];

    // The gaps between the day's work windows, in order: before the first,
    // between each pair, and after the last.
    final sorted = [...windows]
      ..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
    final spans = <(int, int)>[];
    var cursor = 0;
    for (final w in sorted) {
      if (w.startMinutes > cursor) spans.add((cursor, w.startMinutes));
      if (w.endMinutes > cursor) cursor = w.endMinutes;
    }
    if (cursor < 1440) spans.add((cursor, 1440));
    return _merge(spans);
  }

  /// Hours blocked off by hand on [day] — "I'm out 9 to 2". Drawn with more
  /// weight than [offHoursSpansOn]: a deliberate block is not the same as the
  /// routine gap outside the working day.
  List<BusySlot> blocksOn(DateTime day) => busySlots
      .where((b) => b.kind == BusyKind.block && b.isOnDay(day))
      .toList();

  /// Personal appointments touching [day] — drawn in their own colour.
  List<BusySlot> personalEventsOn(DateTime day) => busySlots
      .where((b) => b.kind == BusyKind.personal && b.isOnDay(day))
      .toList();

  /// Collapse overlapping/adjacent spans so the calendar paints one band
  /// instead of stacking translucent rectangles into a darker smear.
  static List<(int, int)> _merge(List<(int, int)> spans) {
    final valid = spans.where((s) => s.$2 > s.$1).toList()
      ..sort((a, b) => a.$1.compareTo(b.$1));
    final out = <(int, int)>[];
    for (final s in valid) {
      if (out.isNotEmpty && s.$1 <= out.last.$2) {
        out[out.length - 1] = (
          out.last.$1,
          s.$2 > out.last.$2 ? s.$2 : out.last.$2,
        );
      } else {
        out.add(s);
      }
    }
    return out;
  }
}
