import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/config/app_config.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'profiles_api.g.dart';

/// A public contractor profile assembled from the social profile + portfolio
/// endpoints. Read-only and online-only; the page degrades to an error empty
/// state when offline.
class ContractorProfile {
  const ContractorProfile({
    required this.userId,
    required this.name,
    this.avatarUrl,
    this.coverUrl,
    this.verified = false,
    this.rating,
    this.reviewCount = 0,
    this.bio,
    this.headline,
    this.yearsExperience,
    this.availableForCollab = false,
    this.isFollowing = false,
    this.isSelf = false,
    this.followers = 0,
    this.following = 0,
    this.portfolioPhotos = const [],
    this.reviews = const [],
  });

  final String userId;
  final String name;
  final String? avatarUrl;
  final String? coverUrl;
  final bool verified;
  final double? rating;
  final int reviewCount;
  final String? bio;
  final String? headline;
  final int? yearsExperience;
  final bool availableForCollab;
  final bool isFollowing;
  final bool isSelf;
  final int followers;
  final int following;
  final List<String> portfolioPhotos;
  final List<ProfileReview> reviews;
}

/// One review on a contractor's public profile.
class ProfileReview {
  const ProfileReview({
    required this.author,
    required this.body,
    this.rating,
  });

  final String author;
  final String body;
  final double? rating;
}

/// Reads public contractor profiles for the consumer-facing profile screen.
class ProfilesApi {
  ProfilesApi(this._client);

  final ApiClient _client;

  Future<Result<ContractorProfile>> profile(String userId) async {
    // The session stores ids as 'user_<n>'; the API binds a numeric id, so
    // strip the prefix or every profile fetch 404s (and the header shows no
    // cover/stats).
    final apiId = userId.replaceFirst('user_', '');
    try {
      final results = await Future.wait([
        _client.dio.get<Map<String, dynamic>>(
          ApiEndpoints.socialUserProfile(apiId),
        ),
        _client.dio.get<Map<String, dynamic>>(
          ApiEndpoints.socialUserPortfolio(apiId),
        ),
      ]);
      final profile =
          (results[0].data?['data'] as Map?)?.cast<String, dynamic>() ??
          results[0].data ??
          const {};
      final portfolio = (results[1].data?['data'] as List? ?? const [])
          .cast<dynamic>();
      return Success(_map(userId, profile, portfolio));
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('profiles.profile failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not load this profile.'),
      );
    }
  }

  ContractorProfile _map(
    String userId,
    Map<String, dynamic> p,
    List<dynamic> portfolio,
  ) {
    final reviews = (p['reviews'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(
          (r) => ProfileReview(
            author: (r['author'] as String?) ?? 'Customer',
            body: (r['body'] as String?) ?? '',
            rating: (r['rating'] as num?)?.toDouble(),
          ),
        )
        .toList();
    final photos = <String>[
      for (final item in portfolio)
        if (item is Map && item['photo_url'] != null)
          '${item['photo_url']}'
        else if (item is String)
          item,
    ];
    final extras = p['extras'] is Map
        ? (p['extras'] as Map).cast<String, dynamic>()
        : const <String, dynamic>{};
    final counts = p['counts'] is Map
        ? (p['counts'] as Map).cast<String, dynamic>()
        : const <String, dynamic>{};
    // Empty when the API has no name — the UI substitutes the localized
    // 'local pro' label so the fallback is never hardcoded English.
    final name =
        (p['display_name'] as String?) ??
        (p['business_name'] as String?) ??
        (p['name'] as String?) ??
        '';
    // cover_path is a storage-relative path; build the absolute URL the same
    // way the server's Storage::url() would.
    final coverPath = extras['cover_path'] as String?;
    final coverUrl = (coverPath != null && coverPath.isNotEmpty)
        ? '${AppConfig.apiBaseUrl}/storage/$coverPath'
        : null;
    return ContractorProfile(
      userId: userId,
      name: name,
      avatarUrl: p['avatar_url'] as String? ?? p['profile_picture'] as String?,
      coverUrl: coverUrl,
      verified:
          p['verified'] == true || p['verification_status'] == 'verified',
      rating: (p['rating'] as num?)?.toDouble(),
      reviewCount: (p['review_count'] as num?)?.toInt() ?? reviews.length,
      bio:
          (extras['bio_long'] ?? extras['headline'] ?? p['bio']) as String?,
      headline: extras['headline'] as String?,
      yearsExperience: (extras['years_experience'] as num?)?.toInt(),
      availableForCollab: extras['available_for_collab'] == true,
      isFollowing: p['is_following'] == true,
      isSelf: p['is_self'] == true,
      followers: (counts['followers'] as num?)?.toInt() ?? 0,
      following: (counts['following'] as num?)?.toInt() ?? 0,
      portfolioPhotos: photos,
      reviews: reviews,
    );
  }
}

@riverpod
ProfilesApi profilesApi(Ref ref) => ProfilesApi(ref.watch(apiClientProvider));

/// The public profile for a contractor by user id. Online-only.
///
/// Manual [FutureProvider]: a generated provider would need a `.g.dart`; this
/// thin family future is just as clear declared by hand.
final contractorProfileProvider = FutureProvider.autoDispose
    .family<ContractorProfile, String>((ref, userId) async {
      final result = await ref.watch(profilesApiProvider).profile(userId);
      return switch (result) {
        Success(:final value) => value,
        // AsyncValue surfaces errors by throwing; the page reads the typed
        // Failure back via `error is Failure`.
        // ignore: only_throw_errors
        Fail(:final failure) => throw failure,
      };
    });
