import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:hometown_workforce/core/config/app_config.dart';

/// Remote ids of chat threads the user muted, mirrored into Hive settings so
/// the push handler — which runs outside Riverpod — can consult it
/// synchronously and suppress banners for muted threads. Drift stays the source
/// of truth for the inbox UI; this is just the notification-side view.
class MutedThreads {
  static const _key = 'muted_thread_remote_ids';

  static Set<String> _read() {
    final raw = Hive.box<dynamic>(HiveBoxes.settings).get(_key);
    return raw is List ? raw.map((e) => '$e').toSet() : <String>{};
  }

  static bool isMuted(String remoteId) => _read().contains(remoteId);

  static Future<void> setMuted(String remoteId, bool muted) async {
    final set = _read();
    if (muted) {
      set.add(remoteId);
    } else {
      set.remove(remoteId);
    }
    await Hive.box<dynamic>(HiveBoxes.settings).put(_key, set.toList());
  }
}
