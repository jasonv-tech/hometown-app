import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/config/app_config.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/features/store/domain/plugin_card.dart';
import 'package:uuid/uuid.dart';

/// The add-ons the server lists for this pro, and turning one on or off.
class StoreRepository {
  const StoreRepository(this._dio);

  final Dio _dio;

  Future<List<PluginCard>> list(String locale) async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.plugins,
      queryParameters: {'locale': locale},
    );
    final data = res.data?['data'];
    if (data is! List) return const [];
    return [
      for (final item in data)
        if (item is Map) PluginCard.fromMap(item.cast<String, dynamic>()),
    ];
  }

  /// Throws [PluginNeedsSubscription] when the add-on must be bought first.
  Future<void> activate(String slug) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.pluginActivate(slug),
        options: Options(headers: {'Idempotency-Key': const Uuid().v4()}),
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      if (e.response?.statusCode == 402 && data is Map) {
        final web = (data['checkout'] as Map?)?['web_url'] as String? ?? '';
        throw PluginNeedsSubscription(
          web.startsWith('http') ? web : '${AppConfig.apiBaseUrl}$web',
        );
      }
      rethrow;
    }
  }

  /// The add-on's page on the pro portal, where a pro pays for it or its AI.
  String webPage(String slug) =>
      '${AppConfig.apiBaseUrl}/portal/contractor/store/$slug';

  Future<void> deactivate(String slug) =>
      _dio.post<Map<String, dynamic>>(ApiEndpoints.pluginDeactivate(slug));
}

final storeRepositoryProvider = Provider<StoreRepository>(
  (ref) => StoreRepository(ref.watch(apiClientProvider).dio),
);

final storeCatalogProvider = FutureProvider.autoDispose
    .family<List<PluginCard>, String>(
      (ref, locale) => ref.watch(storeRepositoryProvider).list(locale),
    );
