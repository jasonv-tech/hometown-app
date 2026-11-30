import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:hometown_workforce/core/config/app_config.dart';
import 'package:hometown_workforce/features/chat/data/manual_unread.dart';

/// Threads where the contractor just flipped the AI on or off, kept in Hive so
/// the 5s inbox poll can't undo the choice before the server has caught up.
///
/// Same shape as [ManualUnread], but this one self-clears: an override is a
/// *pending intent*, not a permanent local truth. Once a sync reports the value
/// the user asked for, the override is dropped and the server owns the state
/// again — otherwise the auto-resume cron could never bring the AI back, and a
/// toggle made from the web portal would never reach the phone.
///
/// It also expires. Settling needed a sync to see the echo, and the inbox poll
/// does not run while a conversation is open, so an echo the server had
/// already moved past was never seen: Jason switched the AI on, wrote a second
/// line, the server handed the conversation to him, and his phone read "AI is
/// replying for you" for days (10 October, thread 343104). A tap only has to
/// outlast the request and the poll already in flight; after [lifetime] the
/// server is in charge whatever it says.
class AiOverrides {
  static const _key = 'ai_active_overrides';

  /// Long enough for the POST and a 5s poll that started before it landed.
  static const lifetime = Duration(seconds: 30);

  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  /// The live overrides. Entries from before overrides expired (a bare bool,
  /// with no time on it) are as stale as they come and read as absent.
  static Map<String, ({bool active, int at})> _read() {
    final raw = Hive.box<dynamic>(HiveBoxes.settings).get(_key);
    if (raw is! Map) return <String, ({bool active, int at})>{};
    final oldest = clock().subtract(lifetime).millisecondsSinceEpoch;
    return {
      for (final e in raw.entries)
        if (e.value case {
          'active': final bool active,
          'at': final int at,
        } when at >= oldest)
          '${e.key}': (active: active, at: at),
    };
  }

  static Future<void> _write(Map<String, ({bool active, int at})> map) =>
      Hive.box<dynamic>(HiveBoxes.settings).put(_key, {
        for (final e in map.entries)
          e.key: {'active': e.value.active, 'at': e.value.at},
      });

  /// The pending choice for [remoteId], or null when the server is in charge.
  static bool? get(String remoteId) => _read()[remoteId]?.active;

  static Future<void> set(String remoteId, {required bool active}) => _write(
    _read()..[remoteId] = (active: active, at: clock().millisecondsSinceEpoch),
  );

  static Future<void> clear(String remoteId) =>
      _write(_read()..remove(remoteId));

  /// The value a sync should write for [remoteId] given the [server] value:
  /// the pending override while the server still disagrees, otherwise the
  /// server's own answer. Pure — the caller clears a settled override with
  /// [clear] (see [settled]).
  static bool resolve(String remoteId, {required bool server}) =>
      get(remoteId) ?? server;

  /// Whether the server has caught up with the pending override for
  /// [remoteId], so it can be dropped and the server put back in charge.
  static bool settled(String remoteId, {required bool server}) =>
      get(remoteId) == server;
}
