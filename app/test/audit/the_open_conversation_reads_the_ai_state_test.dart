import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:hometown_workforce/core/config/app_config.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/storage/secure_storage_service.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/features/chat/data/ai_overrides.dart';
import 'package:hometown_workforce/features/chat/data/chat_repository.dart';

/// Jason, 10 October, thread 343104: he switched the AI on, wrote a second
/// line, and the server handed the conversation to him. His phone went on
/// reading "AI is replying for you" while nothing answered the customer.
///
/// Two things kept it there. The open conversation never read the AI state at
/// all (only the inbox poll did, and it does not run while a conversation is
/// open), and the tap that switched it on waited for that poll to see the
/// server agree — an echo that was gone by the time anyone looked.
class _MemoryStorage extends SecureStorageService {
  @override
  Future<String?> readToken() async => null;
  @override
  Future<void> writeToken(String token) async {}
  @override
  Future<void> clearToken() async {}
}

/// Answers GET /api/chats/{id} with the thread's AI state.
class _ThreadAdapter implements HttpClientAdapter {
  bool aiActive = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode({
      'thread': {'id': 2, 'is_ai_chat': true, 'is_ai_active': aiActive},
      'messages': <Object>[],
    }),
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
  late _ThreadAdapter server;
  late ChatRepository repo;
  late int threadId;
  var now = DateTime(2026, 10, 10, 22, 26);

  setUp(() async {
    Hive.init(
      './.dart_tool/hive_test_ai_state_${DateTime.now().microsecondsSinceEpoch}',
    );
    await Hive.openBox<dynamic>(HiveBoxes.settings);
    now = DateTime(2026, 10, 10, 22, 26);
    AiOverrides.clock = () => now;

    db = AppDatabase.forTesting(NativeDatabase.memory());
    server = _ThreadAdapter();
    final client = ApiClient(_MemoryStorage())..dio.httpClientAdapter = server;
    repo = ChatRepository(client, db, Outbox(db), 'user_2', 'Jason', 'en');
    threadId = await db
        .into(db.chatThreads)
        .insert(
          ChatThreadsCompanion.insert(
            remoteId: const Value('2'),
            ownerUserId: 'user_2',
            sourceType: ThreadSource.sms,
            isAiActive: const Value(true),
            createdAt: now,
            updatedAt: now,
          ),
        );
  });

  tearDown(() async {
    AiOverrides.clock = DateTime.now;
    await db.close();
    await Hive.deleteBoxFromDisk(HiveBoxes.settings);
  });

  Future<bool> aiShown() async => (await db.threadById(threadId))!.isAiActive;

  test('the open conversation shows what the server says', () async {
    server.aiActive = false;

    await repo.refreshMessages(threadId, '2');

    expect(await aiShown(), isFalse);
  });

  test('a fresh tap still wins over a poll that has not caught up', () async {
    await AiOverrides.set('2', active: true);
    server.aiActive = false;

    await repo.refreshMessages(threadId, '2');

    expect(await aiShown(), isTrue);
  });

  test('a tap the server moved past stops speaking for it', () async {
    await AiOverrides.set('2', active: true);
    server.aiActive = false;

    now = now.add(const Duration(minutes: 2));
    await repo.refreshMessages(threadId, '2');

    expect(
      await aiShown(),
      isFalse,
      reason: 'the phone said "AI is replying for you" while nothing was',
    );
  });

  test('a tap the server agreed with hands control back', () async {
    await AiOverrides.set('2', active: true);
    server.aiActive = true;

    await repo.refreshMessages(threadId, '2');

    expect(AiOverrides.get('2'), isNull);
    expect(await aiShown(), isTrue);
  });

  test('a tap stored before taps expired reads as stale', () async {
    // How Jason's phone holds it today: a bare bool with no time on it.
    await Hive.box<dynamic>(HiveBoxes.settings).put('ai_active_overrides', {
      '2': true,
    });
    server.aiActive = false;

    await repo.refreshMessages(threadId, '2');

    expect(await aiShown(), isFalse);
  });
}
