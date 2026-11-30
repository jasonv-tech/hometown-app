import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:hometown_workforce/features/notifications/data/notification_channels.dart';
import 'package:hometown_workforce/features/notifications/data/notification_prefs.dart';

void main() {
  late Box<dynamic> box;
  late NotificationPrefs prefs;

  setUp(() async {
    Hive.init('./.dart_tool/hive_test_notif');
    box = await Hive.openBox<dynamic>(
      'notif_test_${DateTime.now().microsecondsSinceEpoch}',
    );
    prefs = NotificationPrefs(box);
  });

  tearDown(() async => box.deleteFromDisk());

  test('channels default on; toggling persists', () {
    expect(prefs.isChannelOn(NotificationChannels.social), isTrue);
    prefs.setChannel(NotificationChannels.social, on: false);
    expect(prefs.isChannelOn(NotificationChannels.social), isFalse);
  });

  test('off channel never shows', () {
    prefs.setChannel(NotificationChannels.digest, on: false);
    expect(prefs.shouldShow(NotificationChannels.digest), isFalse);
  });

  test('quiet hours silence the channels that actually wake you', () {
    prefs
      ..quietHoursOn = true
      ..quietStart =
          21 *
          60 // 21:00
      ..quietEnd = 8 * 60; // 08:00
    final night = DateTime(2026, 1, 1, 23); // inside quiet window
    expect(prefs.inQuietHours(night), isTrue);
    expect(prefs.shouldShow(NotificationChannels.social, night), isFalse);
    // Messages and appointments were exempt, which left quiet hours applying
    // to nothing anyone is woken by. They are silenced now.
    expect(prefs.shouldShow(NotificationChannels.messages, night), isFalse);
    expect(prefs.shouldShow(NotificationChannels.appointments, night), isFalse);
    // A job alarm is a wake-up the contractor scheduled for their own job.
    expect(prefs.shouldShow(NotificationChannels.alarms, night), isTrue);
  });

  test('quiet hours default on, 21:00 to 08:00, matching the server', () {
    // They shipped off, so nothing stopped a 3am push. The window must also
    // match App\Support\QuietHours or the app shows a rule it isn't enforcing.
    final fresh = NotificationPrefs(box);
    expect(fresh.quietHoursOn, isTrue);
    expect(fresh.quietStart, 21 * 60);
    expect(fresh.quietEnd, 8 * 60);
    expect(fresh.inQuietHours(DateTime(2026, 1, 1, 3)), isTrue);
    expect(fresh.inQuietHours(DateTime(2026, 1, 1, 7, 59)), isTrue);
    expect(fresh.inQuietHours(DateTime(2026, 1, 1, 8)), isFalse);
  });

  test('outside quiet window everything (on) shows', () {
    prefs
      ..quietHoursOn = true
      ..quietStart = 21 * 60
      ..quietEnd = 7 * 60;
    final day = DateTime(2026, 1, 1, 12);
    expect(prefs.inQuietHours(day), isFalse);
    expect(prefs.shouldShow(NotificationChannels.social, day), isTrue);
  });
}
