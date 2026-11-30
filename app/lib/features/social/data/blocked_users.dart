import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/storage/hive_service.dart';

/// The numeric id the API binds ('7'), from either id format.
String bareUserId(String id) => id.replaceFirst('user_', '');

/// The `user_<n>` owner-id format the feed and local stores compare with.
String prefixedUserId(String id) => id.startsWith('user_') ? id : 'user_$id';

/// Locally blocked feed authors (owner ids). Blocking is device-local and
/// instant — it hides every post by the author from the feed (Apple UGC
/// Guideline 1.2 requires a block mechanism for user-generated content).
class BlockedUsers extends Notifier<Set<String>> {
  static const _key = 'blocked_owner_ids';

  @override
  Set<String> build() {
    final raw = HiveService.settings.get(_key);
    return raw is List ? raw.map((e) => '$e').toSet() : <String>{};
  }

  Future<void> block(String ownerId) async {
    state = {...state, ownerId};
    await HiveService.settings.put(_key, state.toList());
  }

  Future<void> unblock(String ownerId) async {
    state = {...state}..remove(ownerId);
    await HiveService.settings.put(_key, state.toList());
  }
}

final blockedUsersProvider = NotifierProvider<BlockedUsers, Set<String>>(
  BlockedUsers.new,
);

/// Posts the user reported, hidden on their device immediately
/// (reporter-side auto-hide, docs/15).
class HiddenPosts extends Notifier<Set<String>> {
  static const _key = 'hidden_post_remote_ids';

  @override
  Set<String> build() {
    final raw = HiveService.settings.get(_key);
    return raw is List ? raw.map((e) => '$e').toSet() : <String>{};
  }

  Future<void> hide(String postRemoteId) async {
    state = {...state, postRemoteId};
    await HiveService.settings.put(_key, state.toList());
  }
}

final hiddenPostsProvider = NotifierProvider<HiddenPosts, Set<String>>(
  HiddenPosts.new,
);
