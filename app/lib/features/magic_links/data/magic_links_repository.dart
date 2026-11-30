import 'package:dio/dio.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'magic_links_repository.g.dart';

/// A generated magic link: a public URL the customer opens to upload photos.
class MagicLink {
  const MagicLink({required this.token, required this.url});
  final String token;
  final String url;
}

/// Generates magic links via the Laravel `/api/magic-links` endpoint. The link
/// is online-required (the server mints a signed token); offline shows a clear
/// error instead of a broken link.
class MagicLinksRepository {
  MagicLinksRepository(this._client);
  final ApiClient _client;

  Future<Result<MagicLink>> generate({int? customerId, String? note}) async {
    try {
      final res = await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.magicLinks,
        data: {
          'customer_id': ?customerId,
          'note': ?note,
        },
      );
      final data = res.data ?? const {};
      final body = (data['data'] as Map?)?.cast<String, dynamic>() ?? data;
      final token = body['token'] as String?;
      final url = body['url'] as String?;
      if (token == null || url == null) {
        return const Fail(
          Failure.unexpected(message: 'Could not create the link.'),
        );
      }
      return Success(MagicLink(token: token, url: url));
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('magicLink.generate failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not create the link.'),
      );
    }
  }
}

@riverpod
MagicLinksRepository magicLinksRepository(Ref ref) =>
    MagicLinksRepository(ref.watch(apiClientProvider));
