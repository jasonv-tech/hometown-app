import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/utils/logger.dart';

/// One before/after showcase item in the consumer "explore" feed. A flattened
/// view of a feed post that carries the photo pair, the service it shows, the
/// pro behind it, and where it happened — everything the card + one-tap booking
/// need.
class BeforeAfterItem {
  const BeforeAfterItem({
    required this.postId,
    required this.contractorId,
    required this.contractorName,
    required this.serviceTitle,
    required this.serviceCategory,
    required this.beforePhotos,
    required this.afterPhotos,
    this.city,
    this.state,
  });

  factory BeforeAfterItem.fromJson(Map<String, dynamic> json) {
    List<String> photos(Object? raw) => raw is List
        ? raw.whereType<String>().toList()
        : const <String>[];
    final author = json['author'] as Map<String, dynamic>?;
    final name = [author?['first_name'], author?['last_name']]
        .whereType<String>()
        .where((s) => s.isNotEmpty)
        .join(' ')
        .trim();
    return BeforeAfterItem(
      postId: '${json['id']}',
      contractorId: '${json['author_id'] ?? author?['id'] ?? ''}',
      // Empty when unknown — discover_page/before_after_detail substitute the
      // localized 'local pro' label at render so it is never hardcoded English.
      contractorName: name,
      serviceTitle: (json['service_title'] as String?) ?? '',
      serviceCategory: (json['service_category'] as String?) ?? '',
      beforePhotos: photos(json['before_photos']),
      afterPhotos: photos(json['after_photos']),
      city: json['city'] as String?,
      state: json['state'] as String?,
    );
  }

  final String postId;
  final String contractorId;
  final String contractorName;
  final String serviceTitle;
  final String serviceCategory;
  final List<String> beforePhotos;
  final List<String> afterPhotos;
  final String? city;
  final String? state;

  String? get location {
    final parts = [
      if (city != null && city!.isNotEmpty) city,
      if (state != null && state!.isNotEmpty) state,
    ];
    return parts.isEmpty ? null : parts.join(', ');
  }

  /// Only items with both a before and an after photo make a real comparison.
  bool get hasPair => beforePhotos.isNotEmpty && afterPhotos.isNotEmpty;
}

/// Reads the nationwide "discover" feed for the before/after browse, filtered
/// by category and scope, and books a similar service in one tap.
class DiscoverRepository {
  DiscoverRepository(this._client);
  final ApiClient _client;

  /// Fetch the showcase feed. [category] is a canonical slug (null/"all" = any);
  /// [scope] is 'national' (default) or 'local' (the viewer's area).
  Future<Result<List<BeforeAfterItem>>> browse({
    String? category,
    String scope = 'national',
    String? cursor,
  }) async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        ApiEndpoints.socialFeed,
        queryParameters: {
          'tab': 'discover',
          if (category != null && category.isNotEmpty && category != 'all')
            'category': category,
          'scope': scope,
          'cursor': ?cursor,
        },
        // Fail fast into the empty state rather than spinning forever if the
        // network stalls or an auth redirect swallows the response.
        options: Options(
          receiveTimeout: const Duration(seconds: 12),
          sendTimeout: const Duration(seconds: 12),
        ),
      );
      final raw = (res.data?['data'] as List?) ?? const [];
      final items = raw
          .whereType<Map<String, dynamic>>()
          .map(BeforeAfterItem.fromJson)
          // Showcase only real pairs so the comparison never looks half-empty.
          .where((i) => i.hasPair)
          .toList();
      return Success(items);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('discover.browse failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not load before & after work.'),
      );
    }
  }

  /// One-tap "book a similar service": creates a pending appointment with the
  /// pro + service, returns its id so the caller can open the booking chat.
  Future<Result<String>> quickBook({
    required String contractorId,
    required String serviceTitle,
    String? serviceCategory,
  }) async {
    try {
      final res = await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.appointmentQuickBook,
        data: {
          'contractor_id': int.tryParse(contractorId) ?? contractorId,
          'service_title': serviceTitle,
          if (serviceCategory != null && serviceCategory.isNotEmpty)
            'service_intent': serviceCategory,
        },
      );
      final appt = res.data?['appointment'] as Map<String, dynamic>?;
      final id = appt?['id'];
      if (id == null) {
        return const Fail(
          Failure.unexpected(message: 'Could not start the booking.'),
        );
      }
      return Success('$id');
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('discover.quickBook failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not start the booking.'),
      );
    }
  }
}

final discoverRepositoryProvider = Provider<DiscoverRepository>(
  (ref) => DiscoverRepository(ref.watch(apiClientProvider)),
);

/// The active before/after filter (category slug + scope), driving the feed.
class DiscoverFilter {
  const DiscoverFilter({this.category, this.scope = 'national'});
  final String? category;
  final String scope;

  DiscoverFilter copyWith({String? category, bool clearCategory = false, String? scope}) =>
      DiscoverFilter(
        category: clearCategory ? null : (category ?? this.category),
        scope: scope ?? this.scope,
      );
}

class DiscoverFilterNotifier extends Notifier<DiscoverFilter> {
  @override
  DiscoverFilter build() => const DiscoverFilter();

  void setCategory(String? slug) => state = state.copyWith(
        category: slug,
        clearCategory: slug == null,
      );

  void setScope(String scope) => state = state.copyWith(scope: scope);
}

final discoverFilterProvider =
    NotifierProvider<DiscoverFilterNotifier, DiscoverFilter>(
  DiscoverFilterNotifier.new,
);

/// The before/after items for the current filter. Re-fetches when the filter
/// changes; surfaces errors via AsyncValue for the screen to render an empty
/// state.
final discoverFeedProvider =
    FutureProvider.autoDispose<List<BeforeAfterItem>>((ref) async {
  final filter = ref.watch(discoverFilterProvider);
  final result = await ref.watch(discoverRepositoryProvider).browse(
        category: filter.category,
        scope: filter.scope,
      );
  return switch (result) {
    Success(:final value) => value,
    // AsyncValue surfaces failures by throwing; the screen renders its empty
    // state on the error branch.
    // ignore: only_throw_errors
    Fail(:final failure) => throw failure,
  };
});
