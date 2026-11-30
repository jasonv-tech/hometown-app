import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';

/// Saves how the pro arranged the home: which tools stay and in what order.
/// The server keeps New job and the store on it whatever is sent.
class HomeTilesRepository {
  const HomeTilesRepository(this._dio);

  final Dio _dio;

  Future<List<String>> save(List<String> tiles) async {
    final res = await _dio.put<Map<String, dynamic>>(
      ApiEndpoints.homeTiles,
      data: {'tiles': tiles},
    );
    final saved = res.data?['tiles'];
    return saved is List ? saved.whereType<String>().toList() : tiles;
  }
}

final homeTilesRepositoryProvider = Provider<HomeTilesRepository>(
  (ref) => HomeTilesRepository(ref.watch(apiClientProvider).dio),
);
