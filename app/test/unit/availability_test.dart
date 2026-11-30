import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/features/availability/domain/availability.dart';

void main() {
  group('BusySlot', () {
    test('round-trips through JSON as UTC and parses back to local', () {
      final slot = BusySlot(
        start: DateTime(2026, 6, 15, 9),
        end: DateTime(2026, 6, 15, 14),
        reason: 'lunch',
      );
      final json = slot.toJson();
      // Serialized as absolute UTC (ends with Z), never an ambiguous local time.
      expect((json['start'] as String).endsWith('Z'), isTrue);
      final back = BusySlot.fromJson(json)!;
      expect(back.start, equals(slot.start));
      expect(back.end, equals(slot.end));
      expect(back.reason, 'lunch');
    });

    test('fromJson returns null on malformed input (no fabricated now)', () {
      expect(BusySlot.fromJson({'start': 'nonsense', 'end': ''}), isNull);
      expect(BusySlot.fromJson(const {}), isNull);
    });

    test('isOnDay matches only the slot date', () {
      final slot = BusySlot(
        start: DateTime(2026, 6, 15, 9),
        end: DateTime(2026, 6, 15, 14),
      );
      expect(slot.isOnDay(DateTime(2026, 6, 15)), isTrue);
      expect(slot.isOnDay(DateTime(2026, 6, 16)), isFalse);
    });
  });

  group('Availability per-day hours', () {
    // Monday a half day (8–12), Tuesday a different shift (13–18); the rest off.
    const a = Availability(
      workDays: [1, 2],
      slots: [
        WorkSlot(start: '08:00', end: '12:00', days: [1]),
        WorkSlot(start: '13:00', end: '18:00', days: [2]),
      ],
      vacationDays: [],
      isActive: true,
    );

    test('each weekday keeps its own distinct window', () {
      final mon = a.windowsForWeekday(1);
      final tue = a.windowsForWeekday(2);
      expect(mon.single.start, '08:00');
      expect(mon.single.end, '12:00');
      expect(tue.single.start, '13:00');
      expect(tue.single.end, '18:00');
      expect(a.windowsForWeekday(3), isEmpty); // Wednesday off
    });

    test('isOutsideHours respects the per-day window', () {
      // Monday 11:00 is inside (8–12); Monday 13:00 is outside.
      expect(a.isOutsideHours(DateTime(2026, 6, 15, 11)), isFalse); // Mon
      expect(a.isOutsideHours(DateTime(2026, 6, 15, 13)), isTrue); // Mon
      // Tuesday 13:00 is inside its own (13–18) window.
      expect(a.isOutsideHours(DateTime(2026, 6, 16, 13, 30)), isFalse); // Tue
    });

    test('a non-work day is always outside hours', () {
      expect(a.isOutsideHours(DateTime(2026, 6, 17, 10)), isTrue); // Wed off
    });
  });
}
