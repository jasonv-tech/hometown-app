import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';

/// Drive info is read at a glance while a contractor decides whether a job is
/// worth the trip, so the numbers must stay legible: one decimal only when it
/// changes the decision, and an hour that reads like an hour.
void main() {
  group('driveDistanceMiles', () {
    test('under ten miles keeps one decimal', () {
      // 5 mi = 8046.72 m, 3.2 mi = 5149.9 m.
      expect(Fmt.driveDistanceMiles(8047), '5.0 mi');
      expect(Fmt.driveDistanceMiles(5150), '3.2 mi');
    });

    test('ten miles and over rounds to a whole number', () {
      // 12 mi = 19312.1 m, 24.6 mi = 39590 m rounds to 25.
      expect(Fmt.driveDistanceMiles(19312), '12 mi');
      expect(Fmt.driveDistanceMiles(39590), '25 mi');
    });

    test('a next-door job reads as a small fraction, not zero mislabelled', () {
      expect(Fmt.driveDistanceMiles(0), '0.0 mi');
      expect(Fmt.driveDistanceMiles(322), '0.2 mi'); // ~0.2 mi
    });
  });

  group('driveMinutes', () {
    test('under an hour is plain minutes', () {
      expect(Fmt.driveMinutes(720), '12 min');
      expect(Fmt.driveMinutes(30), '1 min'); // rounds up from half a minute
    });

    test('an hour or more splits into hours and minutes', () {
      expect(Fmt.driveMinutes(3900), '1 hr 5 min'); // 65 min
      expect(Fmt.driveMinutes(7860), '2 hr 11 min'); // 131 min
    });

    test('an exact hour drops the trailing zero minutes', () {
      expect(Fmt.driveMinutes(3600), '1 hr');
      expect(Fmt.driveMinutes(7200), '2 hr');
    });
  });
}
