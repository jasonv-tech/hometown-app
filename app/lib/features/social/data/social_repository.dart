import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/core/sync/sync_coordinator.dart';
import 'package:hometown_workforce/core/sync/sync_operation.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:hometown_workforce/features/social/data/blocked_users.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'social_repository.g.dart';

/// Feed infinite-scroll state for the list footer.
@immutable
class FeedPagination {
  const FeedPagination({required this.hasMore, required this.loadingMore});
  final bool hasMore;
  final bool loadingMore;

  @override
  bool operator ==(Object other) =>
      other is FeedPagination &&
      other.hasMore == hasMore &&
      other.loadingMore == loadingMore;

  @override
  int get hashCode => Object.hash(hasMore, loadingMore);
}

/// Offline-first social feed store (docs/06 Rule 2 + 4). The feed streams from
/// Drift so it is instant; refresh pulls the cloud feed into Drift. Likes and
/// comments write locally first (optimistic) and enqueue the cloud sync. Post
/// creation writes a published row and uploads multipart inline when online.
class SocialRepository {
  SocialRepository(this._client, this._db, this._outbox, this._ownerUserId);

  static const _uuid = Uuid();
  final ApiClient _client;
  final AppDatabase _db;
  final Outbox _outbox;
  final String _ownerUserId;

  String? _nextCursor;
  bool _loadingMore = false;

  /// A post that never reached the server: its id is the phone's own uuid,
  /// not the server's number. Only its author has it, nobody else can see it,
  /// and the server has nothing to delete or refresh for it.
  static bool isUnsent(String? remoteId) =>
      remoteId == null || int.tryParse(remoteId) == null;

  /// Posts on their way up right now, by the phone's id. Not failed, just not
  /// there yet: shown as posting, with nothing to retry or delete, so a retry
  /// cannot send a second copy while the first is still going.
  static final ValueNotifier<Set<String>> uploading = ValueNotifier(const {});

  static void _markUploading(String id, {required bool on}) {
    final next = {...uploading.value};
    on ? next.add(id) : next.remove(id);
    uploading.value = next;
  }

  /// Reactive pagination state for the feed footer (loading spinner vs.
  /// "all caught up"). Updated by [refreshFeed] and [loadMoreFeed].
  final ValueNotifier<FeedPagination> pagination = ValueNotifier(
    const FeedPagination(hasMore: true, loadingMore: false),
  );

  void _publishPagination() {
    pagination.value = FeedPagination(
      hasMore: _nextCursor != null,
      loadingMore: _loadingMore,
    );
  }

  /// The neighborhood feed, newest first (Drift-backed, offline).
  Stream<List<Post>> watchFeed({int limit = 50}) =>
      _db.feedDao.watchFeed(limit: limit);

  /// This owner's own posts (contractor portfolio).
  Stream<List<Post>> watchMyPosts() => _db.feedDao.watchMyPosts(_ownerUserId);

  /// A single cached post by its remote id.
  Stream<Post?> watchPost(String remoteId) =>
      _db.feedDao.watchPostByRemoteId(remoteId);

  /// Cached comments for a post, oldest first.
  Stream<List<Comment>> watchComments(String postRemoteId) =>
      _db.feedDao.watchComments(postRemoteId);

  /// Pull the first page of the cloud feed into Drift, prune the cache, and
  /// reset the pagination cursor. [loadMoreFeed] extends from here.
  Future<Result<Unit>> refreshFeed({String scope = 'discover'}) async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        ApiEndpoints.socialFeed,
        queryParameters: {'tab': scope},
      );
      final data = res.data ?? const {};
      final list = (data['data'] as List? ?? const [])
          .cast<Map<String, dynamic>>();
      for (final p in list) {
        await _upsertRemotePost(p);
      }
      _nextCursor = data['next_cursor'] as String?;
      _publishPagination();
      // Prune only on a fresh refresh so paged-in history survives scrolling.
      await _db.feedDao.pruneFeed(ownerUserId: _ownerUserId);
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('social.refreshFeed failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not load the feed.'),
      );
    }
  }

  /// Pull this owner's posts fresh from the server into Drift and RECONCILE:
  /// delete local rows whose server post no longer exists (e.g. a deleted post).
  /// This is what the portfolio pull-to-refresh calls so removed posts vanish.
  Future<Result<Unit>> refreshMyPosts() async {
    try {
      const limit = 100;
      final id = _ownerUserId.replaceFirst('user_', '');
      final res = await _client.dio.get<Map<String, dynamic>>(
        ApiEndpoints.socialUserPosts(id),
        queryParameters: {'limit': limit},
      );
      final data = res.data ?? const {};
      final list = ((data['data'] ?? data['posts']) as List? ?? const [])
          .cast<Map<String, dynamic>>();
      // An empty page is NOT trusted to mean "you have zero posts" — never
      // prune the cache to empty on it (avoids wiping the portfolio).
      if (list.isEmpty) return const Success(unit);
      final serverIds = <String>{};
      for (final p in list) {
        serverIds.add('${p['id']}');
        await _upsertRemotePost(p);
      }
      // Prune only when we KNOW we have the full set: the payload is complete
      // (carries media keys) AND not truncated by the limit (else there are
      // more posts we didn't fetch, and pruning would delete them).
      final complete = list.every(
        (p) =>
            p.containsKey('media') ||
            p.containsKey('before_photos') ||
            p.containsKey('after_photos'),
      );
      final truncated = list.length >= limit;
      if (complete && !truncated) {
        // Drop my synced posts the server no longer returns (deleted remotely).
        // pruneMyPostsNotIn keeps optimistic local_/clientId rows untouched.
        await _db.feedDao.pruneMyPostsNotIn(_ownerUserId, serverIds);
      }
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('social.refreshMyPosts failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not refresh your posts.'),
      );
    }
  }

  /// Infinite scroll: fetch the next cursor page and append it to the cache.
  /// No-ops while a page is in flight or when the feed is exhausted.
  Future<void> loadMoreFeed() async {
    final cursor = _nextCursor;
    if (cursor == null || _loadingMore) return;
    _loadingMore = true;
    _publishPagination();
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        ApiEndpoints.socialFeed,
        queryParameters: {'cursor': cursor},
      );
      final data = res.data ?? const {};
      final list = (data['data'] as List? ?? const [])
          .cast<Map<String, dynamic>>();
      for (final p in list) {
        await _upsertRemotePost(p);
      }
      _nextCursor = data['next_cursor'] as String?;
    } on DioException catch (e) {
      Log.w('social.loadMoreFeed failed: ${ApiClient.mapError(e)}');
    } on Object catch (e, st) {
      Log.e('social.loadMoreFeed failed', error: e, stackTrace: st);
    } finally {
      _loadingMore = false;
      _publishPagination();
    }
  }

  /// Optimistic like/unlike: flip the local flag instantly, enqueue the sync.
  Future<Result<Unit>> setLiked(
    String postRemoteId, {
    required bool liked,
  }) async {
    try {
      await _db.feedDao.setPostLiked(postRemoteId, liked: liked);
      await _outbox.enqueue(
        liked ? SyncOperation.postLike : SyncOperation.postUnlike,
        {'post_remote_id': postRemoteId},
      );
      return const Success(unit);
    } on Object catch (e, st) {
      Log.e('social.setLiked failed', error: e, stackTrace: st);
      return const Fail(Failure.storage(message: 'Could not update the like.'));
    }
  }

  /// Add a comment: write a pending local row, then send and reconcile by the
  /// server's real id so the "Sending" pill clears immediately — no dependence
  /// on a later refresh or body-text match. Offline/failed sends stay pending
  /// and the outbox retries.
  Future<Result<Unit>> comment(String postRemoteId, String body) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty) {
      return const Fail(Failure.validation(message: 'Write a comment first.'));
    }
    final localId = 'local_${_uuid.v4()}';
    try {
      await _db.feedDao.upsertComment(
        CommentsCompanion.insert(
          remoteId: Value(localId),
          postRemoteId: postRemoteId,
          ownerUserId: _ownerUserId,
          authorName: 'You',
          body: trimmed,
          pending: const Value(true),
          createdAt: DateTime.now(),
        ),
      );
      await _db.feedDao.bumpCommentCount(postRemoteId);
    } on Object catch (e, st) {
      Log.e('social.comment local write failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not post the comment.'),
      );
    }

    try {
      final res = await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.socialPostComments(postRemoteId),
        data: {'body': trimmed},
      );
      final c = res.data?['comment'];
      if (c is Map<String, dynamic> && c['id'] != null) {
        final author = c['author'];
        final name = author is Map
            ? [
                '${author['first_name'] ?? ''}',
                '${author['last_name'] ?? ''}',
              ].join(' ').trim()
            : '';
        await _db.feedDao.deleteCommentByRemoteId(localId);
        await _db.feedDao.upsertComment(
          CommentsCompanion.insert(
            remoteId: Value('${c['id']}'),
            postRemoteId: postRemoteId,
            ownerUserId: 'user_${author is Map ? author['id'] : ''}',
            authorName: name,
            body: (c['body'] as String?) ?? trimmed,
            pending: const Value(false),
            createdAt: DateTime.tryParse('')?.toLocal() ?? DateTime.now(),
          ),
        );
      } else {
        await refreshComments(postRemoteId);
      }
      return const Success(unit);
    } on DioException catch (e) {
      // Offline / transient: leave the pending row and let the outbox retry.
      await _outbox.enqueue(SyncOperation.postComment, {
        'post_remote_id': postRemoteId,
        'body': trimmed,
        'local_remote_id': localId,
      });
      Log.w('social.comment deferred to outbox: ${ApiClient.mapError(e)}');
      return const Success(unit);
    }
  }

  /// Delete a comment: hit the server (author or post-owner authorized) and
  /// remove the local row. A not-yet-synced (local_) row is removed locally
  /// Delete the user's own post from the server and local cache (Apple UGC
  /// Guideline 1.2 requires authors be able to remove their own content).
  Future<Result<Unit>> deletePost(String postRemoteId) async {
    // Still on its way up: deleting the phone's copy now would only bring the
    // post back when the upload lands.
    if (uploading.value.contains(postRemoteId)) return const Success(unit);
    try {
      // A post that never uploaded is only on this phone. Sending its uuid to
      // the server got a 404, the app said "Connection problem", and the post
      // stayed: Jason could not delete three of them (27-sep).
      if (!isUnsent(postRemoteId)) {
        try {
          await _client.dio.delete<void>(
            ApiEndpoints.socialPost(postRemoteId),
          );
        } on DioException catch (e) {
          // Already gone on the server: the phone's copy goes too.
          if (e.response?.statusCode != 404) rethrow;
        }
      }
      await _db.feedDao.deletePostByRemoteId(postRemoteId);
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('social.deletePost failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not delete the post.'),
      );
    }
  }

  /// only — there's nothing on the server to delete.
  Future<Result<Unit>> deleteComment(
    String postRemoteId,
    String commentRemoteId,
  ) async {
    try {
      if (!commentRemoteId.startsWith('local_')) {
        await _client.dio.delete<void>(
          ApiEndpoints.socialPostCommentDelete(postRemoteId, commentRemoteId),
        );
      }
      await _db.feedDao.deleteCommentByRemoteId(commentRemoteId);
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('social.deleteComment failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not delete the comment.'),
      );
    }
  }

  /// Pull a post's comments from the cloud into Drift. Server rows replace
  /// the optimistic pending copies once their body has landed, so the
  /// 'Sending' pill clears instead of duplicating.
  /// Pull a single post fresh from the server into Drift — used by the detail
  /// screen's pull-to-refresh so a still-encoding video flips to ready without
  /// leaving the page. No-op-safe for local-only (client_id) rows.
  Future<Result<Unit>> refreshPost(String postRemoteId) async {
    // Nothing on the server to refresh from; asking every 5 seconds only
    // collected 404s.
    if (isUnsent(postRemoteId)) return const Success(unit);
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        ApiEndpoints.socialPost(postRemoteId),
      );
      final post = res.data?['post'];
      if (post is Map<String, dynamic>) await _upsertRemotePost(post);
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('social.refreshPost failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not refresh the post.'),
      );
    }
  }

  Future<Result<Unit>> refreshComments(String postRemoteId) async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        ApiEndpoints.socialPostComments(postRemoteId),
      );
      final list = ((res.data?['data'] as List?) ?? const [])
          .cast<Map<String, dynamic>>();
      final serverBodies = <String>{};
      for (final c in list) {
        final author = c['author'];
        final name = author is Map
            ? [
                author['first_name'] ?? '',
                author['last_name'] ?? '',
              ].join(' ').trim()
            : '';
        final body = (c['body'] as String?) ?? '';
        serverBodies.add(body.trim());
        await _db.feedDao.upsertComment(
          CommentsCompanion.insert(
            remoteId: Value('${c['id']}'),
            postRemoteId: postRemoteId,
            ownerUserId: 'user_${author is Map ? author['id'] : ''}',
            // Persist '' when unknown so the UI localizes it via feedLocalPro
            // instead of storing a hardcoded English fallback.
            authorName: name,
            body: body,
            pending: const Value(false),
            createdAt: DateTime.tryParse('')?.toLocal() ?? DateTime.now(),
          ),
        );
      }
      await _db.feedDao.clearLandedPendingComments(
        postRemoteId,
        serverBodies,
      );
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('social.refreshComments failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not load comments.'),
      );
    }
  }

  /// Report a post for moderation. Enqueues the cloud report.
  Future<Result<Unit>> report(String postRemoteId, String reason) async {
    try {
      await _outbox.enqueue(SyncOperation.postReport, {
        'post_remote_id': postRemoteId,
        'reason': reason,
      });
      return const Success(unit);
    } on Object catch (e, st) {
      Log.e('social.report failed', error: e, stackTrace: st);
      return const Fail(Failure.storage(message: 'Could not report the post.'));
    }
  }

  /// Publish a before/after post to the feed. Writes a published Drift row,
  /// then uploads the photos + fields as multipart when online (best-effort).
  /// Linking a job is optional — a post is just media + caption and must NOT
  /// require scheduling/customer data (that would leak the customer's address).
  Future<Result<Unit>> createPost({
    int? jobId,
    String? caption,
    List<String> beforePaths = const [],
    List<String> afterPaths = const [],
    String? videoPath,
    PriceVisibility priceVisibility = PriceVisibility.ranged,
    PostAudience audience = PostAudience.local,
    ValueListenable<bool>? stillWaiting,
  }) async {
    // Guard: a post only needs at least one photo or video so the feed never
    // shows an empty card. No job required.
    final hasMedia =
        beforePaths.isNotEmpty || afterPaths.isNotEmpty || videoPath != null;
    if (!hasMedia) {
      return const Fail(
        Failure.validation(message: 'Add a photo or video to post.'),
      );
    }
    final clientId = _uuid.v4();
    try {
      final now = DateTime.now();
      // Show the author's own video immediately in an "encoding" state until
      // the server finishes transcoding (the public won't see it yet).
      final localVideoJson = videoPath == null
          ? null
          : jsonEncode([
              {
                'url': '',
                'thumbnail': null,
                'processing': true,
                'duration': null,
              },
            ]);
      await _db.feedDao.upsertPost(
        PostsCompanion.insert(
          remoteId: Value(clientId),
          ownerUserId: _ownerUserId,
          jobId: Value(jobId),
          caption: Value(caption),
          beforePhotosJson: Value(jsonEncode(beforePaths)),
          afterPhotosJson: Value(jsonEncode(afterPaths)),
          videoJson: Value(localVideoJson),
          priceVisibility: Value(priceVisibility),
          audience: Value(audience),
          status: const Value(PostStatus.published),
          createdAt: now,
          updatedAt: now,
        ),
      );
      _markUploading(clientId, on: true);
      try {
        await _uploadPost(
          clientId: clientId,
          jobId: jobId,
          caption: caption,
          beforePaths: beforePaths,
          afterPaths: afterPaths,
          videoPath: videoPath,
          priceVisibility: priceVisibility,
          audience: audience,
        );
      } finally {
        _markUploading(clientId, on: false);
      }
      return const Success(unit);
    } on DioException catch (e) {
      // Nothing reached the feed, so the phone's copy comes back out. Kept,
      // it showed only to its author, under "Pro #419", with an empty frame
      // for a photo, and could not be deleted; and every retry from the
      // still-open sheet left one more (Jason had three, 27-sep, after uploads
      // that timed out on a phone line). The sheet keeps the photos, so
      // posting again is one tap. If the sheet was closed while it uploaded,
      // nobody is there to read the error: the post stays, marked not posted,
      // with Retry and Delete.
      if (stillWaiting?.value ?? true) {
        await _db.feedDao.deletePostByRemoteId(clientId);
      }
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('social.createPost failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not publish the post.'),
      );
    }
  }

  /// Send a post that did not get through, from the photos still on this
  /// phone: one left behind when the app was closed mid-upload, or one of the
  /// uploads that failed before this version took them back out.
  Future<Result<Unit>> retryPost(Post post) async {
    final clientId = post.remoteId;
    if (clientId == null || !isUnsent(clientId)) return const Success(unit);
    if (uploading.value.contains(clientId)) return const Success(unit);
    List<String> onPhone(String? json) {
      if (json == null || json.isEmpty) return const [];
      final decoded = jsonDecode(json);
      if (decoded is! List) return const [];
      return [
        for (final p in decoded)
          if ('$p'.isNotEmpty && File('$p').existsSync()) '$p',
      ];
    }

    final before = onPhone(post.beforePhotosJson);
    final after = onPhone(post.afterPhotosJson);
    if (before.isEmpty && after.isEmpty) {
      return const Fail(
        Failure.validation(
          message:
              'These photos are no longer on this phone. Delete this post '
              'and share the job again.',
        ),
      );
    }
    _markUploading(clientId, on: true);
    try {
      await _uploadPost(
        clientId: clientId,
        jobId: post.jobId,
        caption: post.caption,
        beforePaths: before,
        afterPaths: after,
        priceVisibility: post.priceVisibility,
        audience: post.audience,
      );
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      // A photo removed between the check and the read, say.
      Log.e('social.retryPost failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not send the post again.'),
      );
    } finally {
      _markUploading(clientId, on: false);
    }
  }

  Future<void> _uploadPost({
    required String clientId,
    required int? jobId,
    required String? caption,
    required List<String> beforePaths,
    required List<String> afterPaths,
    required PriceVisibility priceVisibility,
    required PostAudience audience,
    String? videoPath,
  }) async {
    // The Laravel feed expects body / visibility / media[] (client_id and
    // pricing ride along for forward-compat; the server ignores extras).
    final visibility = switch (audience) {
      PostAudience.local => 'public',
      PostAudience.followers => 'connections',
      PostAudience.private => 'private',
    };
    // Build multipart manually: a Map can't hold multiple 'media[]' keys (it
    // dedups), so every file is added to .files as a separate MapEntry — the
    // only correct way to send several files under one field name in Dio.
    final form = FormData();
    form.fields
      ..add(MapEntry('client_id', clientId))
      ..add(const MapEntry('type', 'post'))
      ..add(MapEntry('visibility', visibility))
      ..add(MapEntry('price_visibility', priceVisibility.name));
    if (jobId != null) form.fields.add(MapEntry('job_id', '$jobId'));
    if (caption != null) form.fields.add(MapEntry('body', caption));
    for (final path in [...beforePaths, ...afterPaths]) {
      form.files.add(MapEntry('media[]', await MultipartFile.fromFile(path)));
    }
    if (videoPath != null) {
      form.files.add(
        MapEntry('media[]', await MultipartFile.fromFile(videoPath)),
      );
    }
    final res = await _client.dio.post<Map<String, dynamic>>(
      ApiEndpoints.socialPosts,
      data: form,
    );
    // Reconcile: the server assigns a real id (it doesn't echo client_id), so
    // the optimistic local row (keyed by clientId) would otherwise stay forever
    // in its "encoding" state. Replace it with the server post.
    final post = res.data?['post'];
    if (post is Map<String, dynamic>) {
      // Insert the real (numeric-id) row FIRST, then drop the optimistic
      // clientId row — so a concurrent refresh can never observe a window where
      // the post exists nowhere locally (avoids a flicker/transient vanish).
      await _upsertRemotePost(post);
      await _db.feedDao.deletePostByRemoteId(clientId);
    }
  }

  /// Map a Laravel FeedPost payload into the local row. The backend speaks
  /// the generic social-feed contract: body / media[] / likes_count /
  /// author_id / visibility — not the legacy caption / before+after keys
  /// (those are still read as fallbacks).
  Future<void> _upsertRemotePost(Map<String, dynamic> p) async {
    final remoteId = '${p['id']}';
    final existing = await _db.feedDao.postByRemoteId(remoteId);
    // Whether this payload carries USABLE media — guards against (a) a partial
    // payload with no media keys and (b) a present-but-empty media set (e.g. a
    // transient url=null from storage) wiping an existing post's photos/video.
    bool nonEmptyList(dynamic v) => v is List && v.isNotEmpty;
    final mediaHasContent =
        (p['media'] is List &&
            (p['media'] as List).any(
              (m) => m is Map && (m['url']?.toString().isNotEmpty ?? false),
            )) ||
        nonEmptyList(p['before_photos']) ||
        nonEmptyList(p['after_photos']);
    // If the post genuinely has no media keys at all, this is a partial payload
    // and we must not touch media columns. If it has keys but no usable content
    // AND we already cached media, keep the cache (treat as partial).
    final hasAnyMediaKey =
        p.containsKey('media') ||
        p.containsKey('before_photos') ||
        p.containsKey('after_photos');
    final existingHasMedia =
        existing != null &&
        ((existing.beforePhotosJson?.length ?? 2) > 2 ||
            (existing.afterPhotosJson?.length ?? 2) > 2 ||
            (existing.videoJson?.isNotEmpty ?? false));
    // Write media only when the payload actually carries content, OR when the
    // payload has keys and we had nothing cached anyway (so empty stays empty).
    final hasMediaKey =
        mediaHasContent || (hasAnyMediaKey && !existingHasMedia);
    final authorId = p['author_id'] ?? p['owner_id'] ?? p['user_id'];
    final author = p['author'];
    final authorName = author is Map
        ? [
            author['first_name'] ?? '',
            author['last_name'] ?? '',
          ].join(' ').trim()
        : '';
    // The list payload omits the viewer's reaction; never let a refresh
    // clobber the optimistic local like.
    final likedByMe = p.containsKey('my_reaction')
        ? Value(p['my_reaction'] == 'like')
        : p.containsKey('liked_by_me')
        ? Value(p['liked_by_me'] == true)
        : existing != null
        ? Value(existing.likedByMe)
        : const Value<bool>(false);
    await _db.feedDao.upsertPost(
      PostsCompanion(
        id: existing != null ? Value(existing.id) : const Value.absent(),
        remoteId: Value(remoteId),
        ownerUserId: Value(authorId == null ? remoteId : 'user_$authorId'),
        authorName: Value(authorName.isEmpty ? null : authorName),
        caption: Value((p['body'] ?? p['caption']) as String?),
        // Only touch the media columns when the payload actually carries media
        // keys; a partial payload (e.g. an endpoint that omits media) must NOT
        // wipe the existing images/video. Value.absent() leaves them unchanged.
        beforePhotosJson: hasMediaKey
            ? Value(_photoList(p['before_photos']))
            : (existing != null
                  ? Value(existing.beforePhotosJson)
                  : const Value.absent()),
        // A before/after post uses its real after_photos. Only a plain post
        // (no before/after split) falls back to the generic media[] — using
        // media[] for a before/after post would put the before image in the
        // after slot and show the same photo on both sides.
        afterPhotosJson: hasMediaKey
            ? Value(
                _hasBeforeAfter(p)
                    ? _photoList(p['after_photos'])
                    : (p['media'] is List
                          ? _mediaUrls(p['media'] as List)
                          : _photoList(p['after_photos'])),
              )
            : (existing != null
                  ? Value(existing.afterPhotosJson)
                  : const Value.absent()),
        videoJson: hasMediaKey
            ? Value(p['media'] is List ? _videoList(p['media'] as List) : null)
            : (existing != null
                  ? Value(existing.videoJson)
                  : const Value.absent()),
        priceBreakdownJson: Value(
          p['price_breakdown'] == null
              ? null
              : jsonEncode(p['price_breakdown']),
        ),
        priceVisibility: Value(_priceVisibility(p['price_visibility'])),
        audience: Value(_audience(p['visibility'] ?? p['audience'])),
        neighborhood: Value(p['neighborhood'] as String?),
        city: Value(p['city'] as String?),
        state: Value(p['state'] as String?),
        starRating: Value((p['star_rating'] as num?)?.toDouble()),
        likeCount: Value(
          ((p['likes_count'] ?? p['reactions_count'] ?? p['like_count'])
                      as num?)
                  ?.toInt() ??
              0,
        ),
        commentCount: Value(
          ((p['comments_count'] ?? p['comment_count']) as num?)?.toInt() ?? 0,
        ),
        shareCount: Value(
          ((p['shares_count'] ?? p['share_count']) as num?)?.toInt() ?? 0,
        ),
        likedByMe: likedByMe,
        // Rejected by review: shown to its author as not published, with a
        // way to delete it, and to nobody else.
        status: Value(
          p['moderation_status'] == 'rejected'
              ? PostStatus.removed
              : _status(p['status']),
        ),
        createdAt: Value(
          _date(p['published_at']) ?? _date(p['created_at']) ?? DateTime.now(),
        ),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Image URLs from the backend's media[] relation (videos go to [_videoList]).
  String _mediaUrls(List<dynamic> media) => jsonEncode([
    for (final m in media)
      if (m is Map && m['url'] != null && (m['kind'] ?? 'image') == 'image')
        '${m['url']}',
  ]);

  /// Video media from the backend's media[] relation, carrying the playback
  /// url, poster thumbnail, processing state, and duration. Returns null when
  /// the post has no video. Shape per item:
  /// {url, thumbnail, processing(bool), duration(int seconds)}.
  String? _videoList(List<dynamic> media) {
    final videos = [
      for (final m in media)
        if (m is Map && (m['kind'] == 'video'))
          {
            'url': '${m['url'] ?? ''}',
            'thumbnail': m['thumbnail_url'] == null
                ? null
                : '${m['thumbnail_url']}',
            'processing': (m['processing_status'] ?? 'ready') == 'processing',
            'failed': (m['processing_status'] ?? 'ready') == 'failed',
            'duration': (m['duration_seconds'] as num?)?.toInt(),
          },
    ];
    return videos.isEmpty ? null : jsonEncode(videos);
  }

  bool _hasBeforeAfter(Map<String, dynamic> p) =>
      (p['before_photos'] is List && (p['before_photos'] as List).isNotEmpty) ||
      (p['after_photos'] is List && (p['after_photos'] as List).isNotEmpty);

  String _photoList(Object? raw) {
    if (raw is! List) return jsonEncode(const <String>[]);
    return jsonEncode(raw.map((e) => '$e').toList());
  }

  PriceVisibility _priceVisibility(Object? raw) =>
      PriceVisibility.values.firstWhere(
        (v) => v.name == raw,
        orElse: () => PriceVisibility.ranged,
      );

  PostAudience _audience(Object? raw) => switch (raw) {
    'public' || 'local' => PostAudience.local,
    'connections' || 'followers' => PostAudience.followers,
    'private' => PostAudience.private,
    _ => PostAudience.local,
  };

  PostStatus _status(Object? raw) => PostStatus.values.firstWhere(
    (v) => v.name == raw,
    orElse: () => PostStatus.published,
  );

  DateTime? _date(Object? raw) =>
      raw is String ? DateTime.tryParse(raw)?.toLocal() : null;
}

@riverpod
SocialRepository socialRepository(Ref ref) {
  return SocialRepository(
    ref.watch(apiClientProvider),
    ref.watch(appDatabaseProvider),
    ref.watch(outboxProvider),
    ref.watch(ownerUserIdProvider),
  );
}

/// The neighborhood feed. Manual [StreamProvider]: [Post] is a Drift-generated
/// data class riverpod_generator cannot emit a provider over. Posts from
/// blocked authors and posts the user reported are filtered out on-device.
final StreamProvider<List<Post>> feedProvider =
    StreamProvider.autoDispose<List<Post>>((ref) {
      final blocked = ref.watch(blockedUsersProvider);
      final hidden = ref.watch(hiddenPostsProvider);
      return ref
          .watch(socialRepositoryProvider)
          .watchFeed(limit: 500)
          .map(
            (rows) => rows
                .where(
                  (p) =>
                      !blocked.contains(p.ownerUserId) &&
                      !hidden.contains(p.remoteId) &&
                      // The feed is what everyone sees; a post that never
                      // uploaded is in its author's portfolio, marked so.
                      !SocialRepository.isUnsent(p.remoteId),
                )
                .toList(),
          );
    });

/// Reactive feed pagination state for the list footer. Bridges the repo's
/// [ValueNotifier] into Riverpod so the footer rebuilds on load/exhaust.
final feedPaginationProvider = StreamProvider.autoDispose<FeedPagination>((
  ref,
) {
  final notifier = ref.watch(socialRepositoryProvider).pagination;
  late final void Function() listener;
  final controller = StreamController<FeedPagination>();
  controller.add(notifier.value);
  listener = () => controller.add(notifier.value);
  notifier.addListener(listener);
  ref.onDispose(() {
    notifier.removeListener(listener);
    unawaited(controller.close());
  });
  return controller.stream;
});

/// This owner's portfolio posts. Manual for the same reason as [feedProvider].
final StreamProvider<List<Post>> myPostsProvider =
    StreamProvider.autoDispose<List<Post>>(
      (ref) => ref.watch(socialRepositoryProvider).watchMyPosts(),
    );

/// A single post by remote id (detail screen). Manual family StreamProvider.
final postByRemoteIdProvider = StreamProvider.autoDispose.family<Post?, String>(
  (ref, remoteId) => ref.watch(socialRepositoryProvider).watchPost(remoteId),
);

/// Cached comments for a post. Manual family StreamProvider.
final commentsProvider = StreamProvider.autoDispose
    .family<List<Comment>, String>(
      (ref, postRemoteId) =>
          ref.watch(socialRepositoryProvider).watchComments(postRemoteId),
    );
