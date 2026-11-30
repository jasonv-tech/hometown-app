import 'package:dio/dio.dart';
import 'package:hometown_workforce/core/config/app_config.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/storage/secure_storage_service.dart';

/// Posts an inline notification reply straight to the backend from whatever
/// isolate the notification action runs in (often a background one with no
/// Riverpod/Drift). It reads the bearer token from secure storage, hits the
/// same send endpoint the chat screen uses — so SMS opt-in/STOP rules are
/// honored identically — and lets the next foreground sync reconcile the local
/// copy. Returns true when the server accepted the message.
class NotificationReply {
  NotificationReply({Dio? dio, SecureStorageService? storage})
    : _dio = dio ??
          Dio(BaseOptions(
            baseUrl: AppConfig.apiBaseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 20),
            headers: {'Accept': 'application/json'},
          )),
      _storage = storage ?? SecureStorageService();

  final Dio _dio;
  final SecureStorageService _storage;

  Future<bool> send({
    required String threadRemoteId,
    required String text,
    String language = 'en',
  }) async {
    final body = text.trim();
    if (body.isEmpty) return false;
    final token = await _storage.readToken();
    if (token == null) return false;

    try {
      await _dio.post<void>(
        ApiEndpoints.chatMessages(threadRemoteId),
        data: {'message': body, 'language': language},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return true;
    } on DioException {
      return false;
    }
  }

  /// Clears the thread's unread state server-side from the notification's
  /// "Mark read" action. Best-effort; a failure just leaves the badge.
  Future<bool> markRead({required String threadRemoteId}) async {
    final token = await _storage.readToken();
    if (token == null) return false;
    try {
      await _dio.post<void>(
        ApiEndpoints.chatRead(threadRemoteId),
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return true;
    } on DioException {
      return false;
    }
  }
}
