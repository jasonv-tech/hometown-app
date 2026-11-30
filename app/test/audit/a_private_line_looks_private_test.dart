import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/storage/secure_storage_service.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/features/chat/data/chat_repository.dart';

/// A private line has to keep looking private after the screen reloads.
///
/// Sending one writes the bubble locally with the flag set, so on the emulator
/// it looked right — and then the thread refreshed, the server echoed the same
/// message back, `pruneEchoedLocalMessages` dropped the local bubble, and the
/// server's copy replaced it with the flag defaulted to false. From then on the
/// private line and the one the customer received were the same teal bubble.
///
/// Nothing unsafe happened: the message was never relayed either time. But the
/// pro scrolling back could no longer tell what the customer had read, and that
/// is the whole reassurance the feature exists to give. Two halves were missing
/// and each hid the other: the API never sent `is_internal`, and the mapper
/// would not have read it if it had.
///
/// Only visible by using it. The 17 backend tests and the outbox test all
/// passed throughout.
class _MemoryStorage extends SecureStorageService {
  @override
  Future<String?> readToken() async => null;
  @override
  Future<void> writeToken(String token) async {}
  @override
  Future<void> clearToken() async {}
}

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.body);
  final String body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    body,
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  ChatRepository repoReturning(String body) {
    final client = ApiClient(_MemoryStorage())
      ..dio.httpClientAdapter = _StubAdapter(body);
    return ChatRepository(client, db, Outbox(db), 'user_2', 'Dana', 'en');
  }

  /// One private line and one the customer received, as the server sends them.
  String threadBody({required bool withFlag}) {
    final private = withFlag ? ',"is_internal":true' : '';
    final public = withFlag ? ',"is_internal":false' : '';
    return '{"messages":['
        '{"id":9,"role":"contractor","content":"Do not quote under 400"'
        '$private},'
        '{"id":10,"role":"contractor","content":"I can come Tuesday"'
        '$public}'
        ']}';
  }

  Future<int> seedThread() => db
      .into(db.chatThreads)
      .insert(
        ChatThreadsCompanion.insert(
          remoteId: const Value('2'),
          ownerUserId: 'user_2',
          sourceType: ThreadSource.sms,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );

  Future<List<ChatMessage>> messagesIn(int threadId) =>
      db.watchMessages(threadId).first;

  test('the private line comes back private', () async {
    final threadId = await seedThread();

    await repoReturning(
      threadBody(withFlag: true),
    ).refreshMessages(threadId, '2');

    final messages = await messagesIn(threadId);
    final private = messages.firstWhere((m) => m.remoteId == '9');

    expect(
      private.isInternal,
      isTrue,
      reason:
          'after a refresh the pro can no longer tell which line the '
          'customer read',
    );
  });

  test('the line the customer received is not marked private', () async {
    final threadId = await seedThread();

    await repoReturning(
      threadBody(withFlag: true),
    ).refreshMessages(threadId, '2');

    final messages = await messagesIn(threadId);
    expect(messages.firstWhere((m) => m.remoteId == '10').isInternal, isFalse);
  });

  /// An older server that has not shipped the field yet must not turn every
  /// bubble private — that would claim the customer never saw anything.
  test('a payload with no flag reads as not private', () async {
    final threadId = await seedThread();

    await repoReturning(
      threadBody(withFlag: false),
    ).refreshMessages(threadId, '2');

    final messages = await messagesIn(threadId);
    expect(messages.any((m) => m.isInternal), isFalse);
  });
}
