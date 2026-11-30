import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:hometown_workforce/core/config/app_config.dart';
import 'package:hometown_workforce/core/config/app_version.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/storage/secure_storage_service.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'api_client.g.dart';

/// Configured Dio client: base URL per flavor, bearer-token injection,
/// debug logging. Cert pinning + token refresh are layered in Phase C.
class ApiClient {
  ApiClient(
    this._storage, {
    void Function()? onSessionExpired,
    void Function(String storeUrl)? onUpgradeRequired,
  }) : _onSessionExpired = onSessionExpired,
       _onUpgradeRequired = onUpgradeRequired,
      _dio = Dio(
        BaseOptions(
          baseUrl: AppConfig.apiBaseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 20),
          // Uploads (a 1-min video) need a generous send window; without this
          // Dio aborts a large multipart mid-flight and the post silently fails.
          sendTimeout: const Duration(minutes: 3),
          headers: {'Accept': 'application/json'},
        ),
      ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.readToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          options.headers['X-App-Platform'] = AppVersion.platform;
          if (AppVersion.current.isNotEmpty) {
            options.headers['X-App-Version'] = AppVersion.current;
          }
          // Make every create/update safe to replay (offline outbox drains can
          // retry). The outbox passes its own stable key; other calls get one.
          final method = options.method.toUpperCase();
          if ((method == 'POST' || method == 'PATCH') &&
              !options.headers.containsKey('Idempotency-Key')) {
            options.headers['Idempotency-Key'] = const Uuid().v4();
          }
          handler.next(options);
        },
        onError: (e, handler) async {
          if (!AppConfig.isProd) {
            Log.w(
              'API ${e.requestOptions.method} '
              '${e.requestOptions.path} -> ${e.response?.statusCode}',
            );
          }
          // A 401 outside the auth endpoints means the Sanctum token was
          // revoked server-side: drop it and let the app force a re-login,
          // otherwise sync stays paused forever with a zombie session.
          if (isSessionExpiry(
            e.response?.statusCode,
            e.requestOptions.path,
          )) {
            await _storage.clearToken();
            _onSessionExpired?.call();
          }
          // 426: this version is no longer served; the app asks to update.
          final data = e.response?.data;
          if (e.response?.statusCode == 426 && data is Map) {
            _onUpgradeRequired?.call(data['store_url'] as String? ?? '');
          }
          handler.next(e);
        },
      ),
    );
    _applyCertPinning();
  }

  final Dio _dio;
  final SecureStorageService _storage;
  final void Function()? _onSessionExpired;
  final void Function(String storeUrl)? _onUpgradeRequired;

  static bool isSessionExpiry(int? status, String path) =>
      status == 401 &&
      !path.contains('/login') &&
      !path.contains('/logout') &&
      !path.contains('/register') &&
      !path.contains('/auth/') &&
      !path.contains('/password/');

  /// Pin the server's leaf certificate in the prod flavor when pins are
  /// configured (AppConfig.certPins). A connection is allowed only if the
  /// SHA-256 of the leaf certificate (DER), base64-encoded, matches a pin.
  /// Include a backup pin for renewal. Inert when not prod or no pins are set,
  /// so dev builds and un-pinned releases are unaffected.
  void _applyCertPinning() {
    final pins = AppConfig.certPins;
    if (!AppConfig.isProd || pins.isEmpty) return;
    _dio.httpClientAdapter = IOHttpClientAdapter(
      validateCertificate: (cert, host, port) {
        if (cert == null) return false;
        final fingerprint = base64.encode(sha256.convert(cert.der).bytes);
        return pins.contains(fingerprint);
      },
    );
  }

  Dio get dio => _dio;

  /// Maps a [DioException] to a domain [Failure].
  static Failure mapError(DioException e) {
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return const Failure.offline();
    }
    final status = e.response?.statusCode;
    final data = e.response?.data;
    final error = (data is Map && data['error'] is Map)
        ? data['error'] as Map<dynamic, dynamic>
        : null;
    // Resolve the human message across the shapes our APIs use:
    //  - { error: { message } }            (custom controllers)
    //  - { error: "..." }                  (auth + legacy controllers)
    //  - { message: "..." }                (Laravel validation / abort)
    //  - { errors: { field: [msg, ...] } } (Laravel 422 — surface first msg)
    // Falling straight to "Request failed" hid the real reason (e.g. an image
    // rejected as the wrong format), so the user only saw a useless error.
    var message = error?['message'] as String?;
    if (message == null && data is Map) {
      if (data['error'] is String) {
        message = data['error'] as String;
      } else if (data['message'] is String) {
        message = data['message'] as String;
      } else if (data['errors'] is Map) {
        final firstField = (data['errors'] as Map).values.first;
        if (firstField is List && firstField.isNotEmpty) {
          message = firstField.first.toString();
        }
      }
    }
    message ??= 'Request failed';
    return switch (status) {
      401 => Failure.unauthorized(message: message),
      403 => Failure.forbidden(message: message),
      409 => Failure.conflict(message: message),
      422 => Failure.validation(
        message: message,
        fields: _fields(data),
      ),
      _ => Failure.network(message: message, statusCode: status),
    };
  }

  static Map<String, List<String>>? _fields(Object? data) {
    if (data is! Map) return null;
    final error = data['error'];
    if (error is! Map) return null;
    final fields = error['fields'];
    if (fields is! Map) return null;
    return fields.map(
      (k, v) => MapEntry(
        k.toString(),
        (v as List).map((e) => e.toString()).toList(),
      ),
    );
  }
}

@Riverpod(keepAlive: true)
ApiClient apiClient(Ref ref) => ApiClient(
  ref.watch(secureStorageProvider),
  onSessionExpired: () => ref.read(sessionExpiredProvider.notifier).trigger(),
  onUpgradeRequired: (url) =>
      ref.read(upgradeRequiredProvider.notifier).require(url),
);
