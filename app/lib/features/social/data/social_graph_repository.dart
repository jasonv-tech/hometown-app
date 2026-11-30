import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/utils/logger.dart';

/// A person in the social graph (follower, connection, blocked user, search hit).
class SocialUser {
  const SocialUser({
    required this.userId,
    required this.name,
    this.avatarUrl,
    this.connectionId,
    this.subtitle,
  });

  factory SocialUser.fromJson(Map<String, dynamic> j) => SocialUser(
        userId: '${j['id'] ?? j['user_id'] ?? ''}',
        name: (j['name'] ?? j['display_name'] ?? '').toString().trim(),
        avatarUrl: (j['avatar'] ?? j['profile_picture']) as String?,
        connectionId: (j['connection_id'] as num?)?.toInt(),
        subtitle: j['headline'] as String?,
      );

  final String userId;
  final String name;
  final String? avatarUrl;

  /// Set for pending connection requests so they can be accepted/declined.
  final int? connectionId;
  final String? subtitle;
}

/// Follow / connect / block / save actions over the social graph. Online-only;
/// each call returns a [Result] so the UI can show a precise failure.
class SocialGraphRepository {
  SocialGraphRepository(this._client);

  final ApiClient _client;

  // --- Follow ---
  Future<Result<int>> follow(String userId) =>
      _act(() => _client.dio.post<Map<String, dynamic>>(
            ApiEndpoints.socialUserFollow(userId),
          ));

  Future<Result<int>> unfollow(String userId) =>
      _act(() => _client.dio.delete<Map<String, dynamic>>(
            ApiEndpoints.socialUserFollow(userId),
          ));

  Future<Result<List<SocialUser>>> followers(String userId) =>
      _list(ApiEndpoints.socialUserFollowers(userId));

  Future<Result<List<SocialUser>>> following(String userId) =>
      _list(ApiEndpoints.socialUserFollowing(userId));

  // --- Connections ---
  Future<Result<Unit>> requestConnection(String userId) =>
      _ok(() => _client.dio.post<Map<String, dynamic>>(
            ApiEndpoints.socialConnectionRequest(userId),
          ));

  Future<Result<List<SocialUser>>> connections() =>
      _list(ApiEndpoints.socialConnections);

  Future<Result<List<SocialUser>>> connectionRequests() =>
      _list(ApiEndpoints.socialConnectionRequests);

  Future<Result<Unit>> acceptConnection(int id) =>
      _ok(() => _client.dio.post<Map<String, dynamic>>(
            ApiEndpoints.socialConnectionAccept(id),
          ));

  Future<Result<Unit>> declineConnection(int id) =>
      _ok(() => _client.dio.delete<Map<String, dynamic>>(
            ApiEndpoints.socialConnectionDecline(id),
          ));

  // --- Block ---
  Future<Result<Unit>> block(String userId) =>
      _ok(() => _client.dio.post<Map<String, dynamic>>(
            ApiEndpoints.socialUserBlock(userId),
          ));

  Future<Result<Unit>> unblock(String userId) =>
      _ok(() => _client.dio.delete<Map<String, dynamic>>(
            ApiEndpoints.socialUserBlock(userId),
          ));

  Future<Result<List<SocialUser>>> blockedUsers() =>
      _list(ApiEndpoints.socialMeBlocks);

  // --- Save / bookmark ---
  Future<Result<Unit>> savePost(String postId) =>
      _ok(() => _client.dio.post<Map<String, dynamic>>(
            ApiEndpoints.socialPostSave(postId),
          ));

  Future<Result<Unit>> unsavePost(String postId) =>
      _ok(() => _client.dio.delete<Map<String, dynamic>>(
            ApiEndpoints.socialPostSave(postId),
          ));

  /// The posts the user has saved, as raw server maps (the saved list isn't
  /// cached in Drift; it's a small online-only collection).
  Future<Result<List<Map<String, dynamic>>>> savedPosts() async {
    try {
      final res =
          await _client.dio.get<Map<String, dynamic>>(ApiEndpoints.socialMeSaved);
      final raw = (res.data?['data'] as List?) ?? const [];
      return Success(raw.whereType<Map<String, dynamic>>().toList());
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('socialGraph saved failed', error: e, stackTrace: st);
      return const Fail(Failure.unexpected(message: 'Could not load saved.'));
    }
  }

  // --- Helpers ---

  /// POST/DELETE that returns the new follower count (or 0).
  Future<Result<int>> _act(Future<Response<Map<String, dynamic>>> Function() f) async {
    try {
      final res = await f();
      return Success((res.data?['followers'] as num?)?.toInt() ?? 0);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('socialGraph action failed', error: e, stackTrace: st);
      return const Fail(Failure.unexpected(message: 'Action failed.'));
    }
  }

  Future<Result<Unit>> _ok(Future<Response<Map<String, dynamic>>> Function() f) async {
    try {
      await f();
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('socialGraph action failed', error: e, stackTrace: st);
      return const Fail(Failure.unexpected(message: 'Action failed.'));
    }
  }

  Future<Result<List<SocialUser>>> _list(String path) async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(path);
      final raw = (res.data?['data'] as List?) ??
          (res.data?['users'] as List?) ??
          const [];
      final list = raw
          .whereType<Map<String, dynamic>>()
          .map(SocialUser.fromJson)
          .toList();
      return Success(list);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('socialGraph list failed', error: e, stackTrace: st);
      return const Fail(Failure.unexpected(message: 'Could not load.'));
    }
  }
}

final socialGraphRepositoryProvider = Provider<SocialGraphRepository>(
  (ref) => SocialGraphRepository(ref.watch(apiClientProvider)),
);

/// People with an incoming pending connection request (for the badge + list).
final connectionRequestsProvider =
    FutureProvider.autoDispose<List<SocialUser>>((ref) async {
  final result = await ref.watch(socialGraphRepositoryProvider).connectionRequests();
  return switch (result) {
    Success(:final value) => value,
    Fail() => const <SocialUser>[],
  };
});
