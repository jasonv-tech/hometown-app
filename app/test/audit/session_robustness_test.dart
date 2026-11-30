import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/storage/first_run_guard.dart';
import 'package:hometown_workforce/core/storage/secure_storage_service.dart';
import 'package:hometown_workforce/features/auth/data/auth_api.dart';

class _MemoryStorage extends SecureStorageService {
  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> writeToken(String token) async => this.token = token;

  @override
  Future<void> clearToken() async => token = null;
}

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.status, this.body);

  final int status;
  final String body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    body,
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

DioException _err(int status, Object? data, {String path = '/api/login'}) {
  final options = RequestOptions(path: path);
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: status,
      data: data,
    ),
  );
}

void main() {
  group('mapError', () {
    test('404 with a string error body surfaces the message', () {
      final f = ApiClient.mapError(
        _err(404, {'error': 'User not found or inactive'}),
      );
      expect(f, isA<NetworkFailure>());
      final n = f as NetworkFailure;
      expect(n.message, 'User not found or inactive');
      expect(n.statusCode, 404);
    });

    test('401 with a string error body surfaces the message', () {
      final f = ApiClient.mapError(_err(401, {'error': 'Invalid credentials'}));
      expect(f, isA<UnauthorizedFailure>());
      expect((f as UnauthorizedFailure).message, 'Invalid credentials');
    });

    test('nested error map shape still wins', () {
      final f = ApiClient.mapError(
        _err(409, {
          'error': {'message': 'Already exists'},
        }),
      );
      expect(f, isA<ConflictFailure>());
      expect((f as ConflictFailure).message, 'Already exists');
    });

    test('Laravel message shape still resolves', () {
      final f = ApiClient.mapError(_err(500, {'message': 'Server exploded'}));
      expect(f, isA<NetworkFailure>());
      expect((f as NetworkFailure).message, 'Server exploded');
    });

    test('Laravel 422 errors shape surfaces the first field message', () {
      final f = ApiClient.mapError(
        _err(422, {
          'errors': {
            'email': ['The email has already been taken.'],
          },
        }),
      );
      expect(f, isA<ValidationFailure>());
      expect(
        (f as ValidationFailure).message,
        'The email has already been taken.',
      );
    });
  });

  group('login credential mapping', () {
    test('old backend 404 becomes UnauthorizedFailure', () async {
      final client = ApiClient(_MemoryStorage())
        ..dio.httpClientAdapter = _StubAdapter(
          404,
          '{"error":"User not found or inactive"}',
        );
      final result = await AuthApi(client).login('a@b.com', 'nope');
      expect(result, isA<Fail<AuthSession>>());
      expect((result as Fail<AuthSession>).failure, isA<UnauthorizedFailure>());
    });

    test('new backend 401 becomes UnauthorizedFailure', () async {
      final client = ApiClient(_MemoryStorage())
        ..dio.httpClientAdapter = _StubAdapter(
          401,
          '{"error":"Invalid credentials"}',
        );
      final result = await AuthApi(client).login('a@b.com', 'nope');
      expect(result, isA<Fail<AuthSession>>());
      expect((result as Fail<AuthSession>).failure, isA<UnauthorizedFailure>());
    });

    test('403 contractor rejection passes through untouched', () async {
      final client = ApiClient(_MemoryStorage())
        ..dio.httpClientAdapter = _StubAdapter(
          403,
          '{"error":"Your contractor application was rejected"}',
        );
      final result = await AuthApi(client).login('a@b.com', 'pw');
      expect(result, isA<Fail<AuthSession>>());
      final failure = (result as Fail<AuthSession>).failure;
      expect(failure, isA<ForbiddenFailure>());
      expect(
        (failure as ForbiddenFailure).message,
        'Your contractor application was rejected',
      );
    });
  });

  group('global 401 session expiry', () {
    test('isSessionExpiry only fires for authenticated endpoints', () {
      expect(ApiClient.isSessionExpiry(401, '/api/jobs'), isTrue);
      expect(ApiClient.isSessionExpiry(401, '/api/sync/all'), isTrue);
      expect(ApiClient.isSessionExpiry(401, '/api/login'), isFalse);
      expect(ApiClient.isSessionExpiry(401, '/api/logout'), isFalse);
      expect(ApiClient.isSessionExpiry(401, '/api/register'), isFalse);
      expect(ApiClient.isSessionExpiry(401, '/api/auth/google'), isFalse);
      expect(ApiClient.isSessionExpiry(401, '/api/auth/apple'), isFalse);
      expect(
        ApiClient.isSessionExpiry(401, '/api/password/send-code'),
        isFalse,
      );
      expect(ApiClient.isSessionExpiry(403, '/api/jobs'), isFalse);
      expect(ApiClient.isSessionExpiry(null, '/api/jobs'), isFalse);
    });

    test('401 on a protected call clears the token and notifies', () async {
      final storage = _MemoryStorage()..token = 'revoked';
      var expired = false;
      final client = ApiClient(storage, onSessionExpired: () => expired = true)
        ..dio.httpClientAdapter = _StubAdapter(
          401,
          '{"error":"Unauthenticated."}',
        );
      await expectLater(
        client.dio.get<dynamic>('/api/jobs'),
        throwsA(isA<DioException>()),
      );
      expect(storage.token, isNull);
      expect(expired, isTrue);
    });

    test('401 on login never expires the session', () async {
      final storage = _MemoryStorage()..token = 'live';
      var expired = false;
      final client = ApiClient(storage, onSessionExpired: () => expired = true)
        ..dio.httpClientAdapter = _StubAdapter(
          401,
          '{"error":"Invalid credentials"}',
        );
      await expectLater(
        client.dio.post<dynamic>('/api/login'),
        throwsA(isA<DioException>()),
      );
      expect(storage.token, 'live');
      expect(expired, isFalse);
    });
  });

  group('first-run keychain reconciliation', () {
    late Box<dynamic> box;

    setUp(() async {
      Hive.init('./.dart_tool/hive_test_session_robustness');
      box = await Hive.openBox<dynamic>(
        'session_${DateTime.now().microsecondsSinceEpoch}',
      );
    });

    tearDown(() async => box.deleteFromDisk());

    test('fresh install purges a leftover keychain token', () async {
      final storage = _MemoryStorage()..token = 'previous-owner';
      await reconcileFirstRunToken(box, storage);
      expect(storage.token, isNull);
      expect(box.get('first_run_done'), isTrue);
    });

    test('upgrade of a signed-in install keeps the token', () async {
      await box.put('is_signed_in', true);
      final storage = _MemoryStorage()..token = 'live';
      await reconcileFirstRunToken(box, storage);
      expect(storage.token, 'live');
      expect(box.get('first_run_done'), isTrue);
    });

    test('subsequent runs never touch the token', () async {
      await box.put('first_run_done', true);
      final storage = _MemoryStorage()..token = 'live';
      await reconcileFirstRunToken(box, storage);
      expect(storage.token, 'live');
    });
  });
}
