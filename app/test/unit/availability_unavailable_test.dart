import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/features/availability/domain/availability.dart';

/// Jason's calendar legend needs red to mean "not available". The calendar only
/// ever painted the explicit blocks, so a vacation day looked exactly like a
/// wide-open one. Unavailable is really the inverse of the work windows.
void main() {
  Availability weekdays8to6({
    List<BusySlot> busy = const [],
    List<String> vacation = const [],
  }) => Availability(
    workDays: const [1, 2, 3, 4, 5],
    slots: const [WorkSlot(start: '08:00', end: '18:00')],
    vacationDays: vacation,
    busySlots: busy,
    isActive: true,
  );

  // 2026-08-07 is a Friday; 2026-08-08 a Saturday.
  final friday = DateTime(2026, 8, 7);
  final saturday = DateTime(2026, 8, 8);

  group('offHoursSpansOn', () {
    test('a work day is unavailable before and after the window', () {
      expect(weekdays8to6().offHoursSpansOn(friday), [
        (0, 8 * 60),
        (18 * 60, 1440),
      ]);
    });

    test('a non-work day is unavailable end to end', () {
      expect(weekdays8to6().offHoursSpansOn(saturday), [(0, 1440)]);
    });

    test('a vacation day on a work day is unavailable end to end', () {
      final a = weekdays8to6(vacation: ['2026-08-07']);
      expect(a.offHoursSpansOn(friday), [(0, 1440)]);
    });

    test('two windows leave the lunch gap unavailable', () {
      const a = Availability(
        workDays: [1, 2, 3, 4, 5],
        slots: [
          WorkSlot(start: '08:00', end: '12:00'),
          WorkSlot(start: '13:00', end: '17:00'),
        ],
        vacationDays: [],
        isActive: true,
      );
      expect(a.offHoursSpansOn(friday), [
        (0, 8 * 60),
        (12 * 60, 13 * 60),
        (17 * 60, 1440),
      ]);
    });
  });

  group('BusySlot spanning midnight', () {
    final overnight = BusySlot(
      start: DateTime(2026, 8, 7, 22),
      end: DateTime(2026, 8, 8, 6),
      id: 'x',
    );

    test('shows on the day it ends on, not only the day it starts', () {
      // Comparing only the start date made the second day lose it entirely.
      expect(overnight.isOnDay(friday), isTrue);
      expect(overnight.isOnDay(saturday), isTrue);
    });

    test('is clipped to each day it touches', () {
      expect(overnight.minutesOn(friday), (22 * 60, 1440));
      expect(overnight.minutesOn(saturday), (0, 6 * 60));
    });

    test('does not bleed onto an untouched day', () {
      expect(overnight.isOnDay(DateTime(2026, 8, 9)), isFalse);
    });
  });

  group('blocks vs personal appointments', () {
    final block = BusySlot(
      start: DateTime(2026, 8, 7, 9),
      end: DateTime(2026, 8, 7, 14),
      id: 'b',
    );
    final dentist = BusySlot(
      start: DateTime(2026, 8, 7, 15),
      end: DateTime(2026, 8, 7, 16),
      id: 'p',
      kind: BusyKind.personal,
      reason: 'Dentist',
    );

    test('each lands in its own bucket', () {
      final a = weekdays8to6(busy: [block, dentist]);
      expect(a.blocksOn(friday).map((b) => b.id), ['b']);
      expect(a.personalEventsOn(friday).map((b) => b.id), ['p']);
    });

    test('a personal appointment is not painted as a red block', () {
      // It gets its own colour and a name; a wall of red would hide that.
      final a = weekdays8to6(busy: [dentist]);
      expect(a.blocksOn(friday), isEmpty);
    });

    test('round-trips through JSON, kind and id included', () {
      final back = BusySlot.fromJson(dentist.toJson());
      expect(back?.kind, BusyKind.personal);
      expect(back?.id, 'p');
      expect(back?.reason, 'Dentist');
    });

    test('a row written before kind existed reads as a plain block', () {
      final legacy = BusySlot.fromJson({
        'start': DateTime(2026, 8, 7, 9).toUtc().toIso8601String(),
        'end': DateTime(2026, 8, 7, 14).toUtc().toIso8601String(),
        'reason': '',
      });
      expect(legacy?.kind, BusyKind.block);
      expect(legacy?.id, isNull);
    });
  });
}
