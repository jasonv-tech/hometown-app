import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:hometown_workforce/core/config/app_config.dart';
import 'package:hometown_workforce/features/notifications/data/notification_channels.dart';

/// Per-channel notification toggles + quiet hours (docs/20), stored locally in
/// the settings Hive box. The display path checks [isChannelOn] before showing
/// non-critical notifications, and [inQuietHours] to defer them. Business-
/// critical channels (messages, appointments, alarms) ignore quiet hours.
class NotificationPrefs {
  NotificationPrefs(this._box);
  final Box<dynamic> _box;

  static String _key(String channel) => 'notif_$channel';
  static const _quietOnKey = 'notif_quiet_on';
  static const _quietStartKey = 'notif_quiet_start'; // minutes from midnight
  static const _quietEndKey = 'notif_quiet_end';
  static const _quietFollowsKey = 'notif_quiet_follows_hours';

  /// All channels default ON.
  bool isChannelOn(String channel) =>
      _box.get(_key(channel), defaultValue: true) as bool;
  void setChannel(String channel, {required bool on}) =>
      _box.put(_key(channel), on);

  /// On by default, matching the server's own default (App\Support\QuietHours).
  /// It used to ship off, so nothing stopped a 3am push.
  bool get quietHoursOn => _box.get(_quietOnKey, defaultValue: true) as bool;
  set quietHoursOn(bool v) => _box.put(_quietOnKey, v);

  /// Quiet window in minutes-from-midnight (default 21:00 → 08:00, same as the
  /// server; the two must agree or the app shows a window it isn't enforcing).
  int get quietStart => _box.get(_quietStartKey, defaultValue: 21 * 60) as int;
  set quietStart(int v) => _box.put(_quietStartKey, v);
  int get quietEnd => _box.get(_quietEndKey, defaultValue: 8 * 60) as int;
  set quietEnd(int v) => _box.put(_quietEndKey, v);

  /// The window is the pro's working hours with an hour either side, worked
  /// out by the server from the hours they set, and moves when those do.
  /// Picking a time turns it off.
  bool get quietFollowsHours =>
      _box.get(_quietFollowsKey, defaultValue: true) as bool;
  set quietFollowsHours(bool v) => _box.put(_quietFollowsKey, v);

  /// The only channel quiet hours never touch. A job alarm is a wake-up the
  /// contractor scheduled for their own 6am job; silencing it would break the
  /// feature outright. Messages and appointments used to sit here too, which
  /// left quiet hours applying to nothing that actually wakes anyone.
  static const _critical = {NotificationChannels.alarms};

  /// Whether [now] falls inside the quiet window (handles overnight wrap).
  bool inQuietHours([DateTime? now]) {
    if (!quietHoursOn) return false;
    final t = now ?? DateTime.now();
    final mins = t.hour * 60 + t.minute;
    final s = quietStart;
    final e = quietEnd;
    return s <= e ? (mins >= s && mins < e) : (mins >= s || mins < e);
  }

  /// Should a notification on [channel] be shown right now?
  bool shouldShow(String channel, [DateTime? now]) {
    if (!isChannelOn(channel)) return false;
    if (_critical.contains(channel)) return true;
    return !inQuietHours(now);
  }
}

final notificationPrefsProvider = Provider<NotificationPrefs>((ref) {
  return NotificationPrefs(Hive.box<dynamic>(HiveBoxes.settings));
});
