import 'package:drift/drift.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/db/tables.dart';

part 'feed_dao.g.dart';

/// Social feed reads/writes: cached posts + comments for offline-first feed.
@DriftAccessor(tables: [Posts, Comments])
class FeedDao extends DatabaseAccessor<AppDatabase> with _$FeedDaoMixin {
  FeedDao(super.attachedDatabase);

  /// The cached feed, newest first. Pruned to the last 50 by [pruneFeed].
  Stream<List<Post>> watchFeed({int limit = 50}) =>
      (select(posts)
            ..where((p) => p.status.equalsValue(PostStatus.published))
            ..orderBy([(p) => OrderingTerm.desc(p.createdAt)])
            ..limit(limit))
          .watch();

  /// This owner's own posts (contractor portfolio).
  Stream<List<Post>> watchMyPosts(String ownerUserId) =>
      (select(posts)
            ..where((p) => p.ownerUserId.equals(ownerUserId))
            ..orderBy([(p) => OrderingTerm.desc(p.createdAt)]))
          .watch();

  Stream<Post?> watchPostByRemoteId(String remoteId) => (select(
    posts,
  )..where((p) => p.remoteId.equals(remoteId))).watchSingleOrNull();

  Future<Post?> postByRemoteId(String remoteId) => (select(
    posts,
  )..where((p) => p.remoteId.equals(remoteId))).getSingleOrNull();

  Future<int> upsertPost(PostsCompanion entry) =>
      into(posts).insertOnConflictUpdate(entry);

  Future<void> deletePostByRemoteId(String remoteId) =>
      (delete(posts)..where((p) => p.remoteId.equals(remoteId))).go();

  /// Delete this owner's already-synced posts (numeric remoteId) that the
  /// server no longer returns. Optimistic rows (non-numeric clientId/local_
  /// uuid) are kept so an in-flight upload isn't wiped.
  Future<void> pruneMyPostsNotIn(String ownerUserId, Set<String> keep) async {
    final mine = await (select(posts)
          ..where((p) => p.ownerUserId.equals(ownerUserId)))
        .get();
    final toDelete = mine
        .where((p) {
          final r = p.remoteId;
          if (r == null) return false;
          final isSynced = int.tryParse(r) != null;
          return isSynced && !keep.contains(r);
        })
        .map((p) => p.id)
        .toList();
    if (toDelete.isEmpty) return;
    await (delete(posts)..where((p) => p.id.isIn(toDelete))).go();
  }

  Future<void> setPostLiked(String remoteId, {required bool liked}) async {
    final post = await postByRemoteId(remoteId);
    if (post == null) return;
    final delta = liked && !post.likedByMe
        ? 1
        : (!liked && post.likedByMe ? -1 : 0);
    await (update(posts)..where((p) => p.remoteId.equals(remoteId))).write(
      PostsCompanion(
        likedByMe: Value(liked),
        likeCount: Value((post.likeCount + delta).clamp(0, 1 << 30)),
      ),
    );
  }

  /// Keep only the [keep] newest posts so the cache stays bounded.
  /// Trim the discover-feed cache to the newest [keep] rows, but NEVER delete
  /// the signed-in user's own posts (their portfolio reads the same table) nor
  /// optimistic in-flight rows (non-numeric remoteId). [ownerUserId] is the
  /// current owner so their work is protected from a feed-only prune.
  Future<void> pruneFeed({int keep = 50, String? ownerUserId}) async {
    final rows = await (select(posts)
          ..orderBy([(p) => OrderingTerm.desc(p.createdAt)])
          ..limit(1000, offset: keep))
        .get();
    final ids = rows
        .where((p) {
          if (ownerUserId != null && p.ownerUserId == ownerUserId) return false;
          final r = p.remoteId;
          // Keep optimistic rows (clientId/local_ uuid — non-numeric).
          if (r == null || int.tryParse(r) == null) return false;
          return true;
        })
        .map((p) => p.id)
        .toList();
    if (ids.isEmpty) return;
    await (delete(posts)..where((p) => p.id.isIn(ids))).go();
  }

  // --- Comments ---
  Stream<List<Comment>> watchComments(String postRemoteId) =>
      (select(comments)
            ..where((c) => c.postRemoteId.equals(postRemoteId))
            ..orderBy([(c) => OrderingTerm.asc(c.createdAt)]))
          .watch();

  Future<int> upsertComment(CommentsCompanion entry) =>
      into(comments).insertOnConflictUpdate(entry);

  Future<void> deleteCommentByRemoteId(String remoteId) =>
      (delete(comments)..where((c) => c.remoteId.equals(remoteId))).go();

  /// Optimistic comment-count bump so the UI updates before the server echo.
  Future<void> bumpCommentCount(String postRemoteId, {int by = 1}) async {
    final post = await postByRemoteId(postRemoteId);
    if (post == null) return;
    await (update(posts)..where((p) => p.remoteId.equals(postRemoteId))).write(
      PostsCompanion(
        commentCount: Value((post.commentCount + by).clamp(0, 1 << 30)),
      ),
    );
  }

  /// Drop optimistic pending comments whose body now exists on the server
  /// copy (the cloud echo replaced them).
  Future<void> clearLandedPendingComments(
    String postRemoteId,
    Set<String> serverBodies,
  ) async {
    final pendingRows = await (select(comments)
          ..where(
            (c) => c.postRemoteId.equals(postRemoteId) & c.pending.equals(true),
          ))
        .get();
    for (final row in pendingRows) {
      if (serverBodies.contains(row.body.trim())) {
        await (delete(comments)..where((c) => c.id.equals(row.id))).go();
      }
    }
  }
}
