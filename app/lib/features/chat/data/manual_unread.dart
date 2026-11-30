import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:hometown_workforce/core/config/app_config.dart';

/// Remote ids of threads the user manually marked unread. Kept in Hive so the
/// 5s inbox poll — which overwrites unreadCount from the server — can preserve
/// the local unread badge until the user actually opens the thread. Cleared on
/// read (open) so it never sticks.
class ManualUnread {
  static const _key = 'manual_unread_thread_remote_ids';

  static Set<String> _read() {
    final raw = Hive.box<dynamic>(HiveBoxes.settings).get(_key);
    return raw is List ? raw.map((e) => '$e').toSet() : <String>{};
  }

  static bool contains(String remoteId) => _read().contains(remoteId);

  static Future<void> add(String remoteId) async {
    final set = _read()..add(remoteId);
    await Hive.box<dynamic>(HiveBoxes.settings).put(_key, set.toList());
  }

  static Future<void> remove(String remoteId) async {
    final set = _read()..remove(remoteId);
    await Hive.box<dynamic>(HiveBoxes.settings).put(_key, set.toList());
  }
}
