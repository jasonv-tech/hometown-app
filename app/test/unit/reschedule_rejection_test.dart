import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/storage/secure_storage_service.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/features/schedule/data/appointments_api.dart';

/// What the app does when the server refuses a reschedule.
///
/// Jason, 26 Aug 2026: two jobs ended up on tomorrow's calendar at the same
/// hour. The server had no conflict check, which is fixed on the backend, but
/// the app was the second half of the bug: it caught every DioException,
/// logged it, queued the move for later retry anyway, and returned Success.
/// The sheet closed saying the job was saved.
///
/// So a 409 would have been swallowed, replayed by the outbox, and the
/// contractor would have been told twice that a booking the server had
/// already rejected went through.
///
/// The distinction that matters: a refusal is not an outage. Only an
/// unreachable server earns the offline path.
class _StubAdapter implements HttpClientAdapter {
  _StubAdapter.status(this.statusCode) : throwType = null;
  _StubAdapter.throws(this.throwType) : statusCode = null;

  final int? statusCode;
  final DioExceptionType? throwType;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    if (throwType != null) {
      throw DioException(requestOptions: options, type: throwType!);
    }
    final body = jsonEncode({
      'error': 'That time is no longer available.',
      'message': 'Someone is already booked then. Pick another time.',
    });
    return ResponseBody.fromString(
      body,
      statusCode!,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Without this the token read in ApiClient's request interceptor throws a
  // MissingPluginException and the request never leaves, so every stubbed
  // status arrives as an unknown error with no response attached.
  FlutterSecureStorage.setMockInitialValues({});

  late AppDatabase db;
  late Outbox outbox;
  final at = DateTime(2026, 9, 15, 9);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    outbox = Outbox(db);
  });
  tearDown(() => db.close());

  Future<int> queuedCount() async =>
      (await db.select(db.outboxEntries).get()).length;

  AppointmentsApi apiWith(HttpClientAdapter adapter) {
    final client = ApiClient(SecureStorageService());
    client.dio.httpClientAdapter = adapter;
    return AppointmentsApi(client, outbox);
  }

  group('the server refused it', () {
    test('a 409 comes back as a failure and is never queued', () async {
      final adapter = _StubAdapter.status(409);
      final result = await apiWith(adapter).reschedule('42', at);

      final failure = result.fold((_) => null, (f) => f);
      expect(failure, isA<ConflictFailure>());
      expect(
        await queuedCount(),
        0,
        reason: 'queueing a rejected move replays it against the same refusal',
      );
      expect(adapter.calls, 1);
    });

    test('other 4xx answers are failures too', () async {
      for (final status in [400, 403, 422]) {
        db = AppDatabase.forTesting(NativeDatabase.memory());
        outbox = Outbox(db);

        final result = await apiWith(
          _StubAdapter.status(status),
        ).reschedule('42', at);

        expect(
          result.fold((_) => null, (f) => f),
          isNotNull,
          reason: 'status $status should surface, not be swallowed',
        );
        expect(await queuedCount(), 0, reason: 'status $status');
        await db.close();
      }
    });
  });

  group('the server could not be reached', () {
    test('a connection error still queues the move and succeeds', () async {
      // This is the behaviour worth protecting: the contractor is in a
      // basement with no signal, the move is real, and it should go out later.
      final result = await apiWith(
        _StubAdapter.throws(DioExceptionType.connectionError),
      ).reschedule('42', at);

      expect(result.fold((_) => null, (f) => f), isNull);
      expect(await queuedCount(), 1);
    });

    test('a 500 is treated as an outage, not a refusal', () async {
      // The server broke rather than decided. Retrying later is right.
      final result = await apiWith(
        _StubAdapter.status(500),
      ).reschedule('42', at);

      expect(result.fold((_) => null, (f) => f), isNull);
      expect(await queuedCount(), 1);
    });

    test('a timeout queues it as well', () async {
      final result = await apiWith(
        _StubAdapter.throws(DioExceptionType.connectionTimeout),
      ).reschedule('42', at);

      expect(result.fold((_) => null, (f) => f), isNull);
      expect(await queuedCount(), 1);
    });
  });

  group('the server accepted it', () {
    test('a success is not queued a second time', () async {
      // The endpoint does not honour Idempotency-Key, so a replay spends the
      // second of the two allowed reschedules and then comes back 409 against
      // the reservation the first call just made.
      final result = await apiWith(_StubAdapter.status(200))
          .reschedule('42', at);

      expect(result.fold((_) => null, (f) => f), isNull);
      expect(
        await queuedCount(),
        0,
        reason: 'a move that already landed must not be posted again',
      );
    });
  });

  group('rate limiting is not a refusal', () {
    test('a 429 is queued for later, not dropped', () async {
      // 429 means "not now", not "no". sync_coordinator already carves it out
      // of the same rule; this is the second place that decision lives.
      final result = await apiWith(_StubAdapter.status(429))
          .reschedule('42', at);

      expect(result.fold((_) => null, (f) => f), isNull);
      expect(await queuedCount(), 1);
    });
  });
}
