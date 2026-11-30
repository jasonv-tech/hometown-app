import 'dart:io';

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

/// The lock has to cover photos, not just words.
///
/// It was plumbed through `sendMessage` and nowhere else. Attaching a photo
/// goes out through `sendMessageWithImages`, which had no `internal` parameter
/// at all — and it carries whatever caption is sitting in the composer. So a
/// photo picked with the lock visibly closed sent the photo AND the words the
/// contractor believed were private straight to the customer.
///
/// The backend was never wrong here: its internal branch runs before the SMS
/// relay, for text and photos alike. The app simply never told it. Which is why
/// the whole private-channel suite stayed green — every test in it sends text.
class _MemoryStorage extends SecureStorageService {
  @override
  Future<String?> readToken() async => null;
  @override
  Future<void> writeToken(String token) async {}
  @override
  Future<void> clearToken() async {}
}

/// Captures the multipart fields of the first request it sees.
class _CapturingAdapter implements HttpClientAdapter {
  final List<MapEntry<String, String>> fields = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final data = options.data;
    if (data is FormData) fields.addAll(data.fields);
    // The repository pulls the thread straight after uploading.
    return ResponseBody.fromString(
      '{"messages":[]}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late AppDatabase db;
  late Directory tmp;
  late String photo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    tmp = Directory.systemTemp.createTempSync('wf_photo');
    photo = '${tmp.path}/gutter.jpg';
    File(photo).writeAsBytesSync([0xFF, 0xD8, 0xFF, 0xD9]);
  });

  tearDown(() async {
    await db.close();
    tmp.deleteSync(recursive: true);
  });

  Future<int> seedSmsThread() => db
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

  ({ChatRepository repo, _CapturingAdapter sent}) build() {
    final adapter = _CapturingAdapter();
    final client = ApiClient(_MemoryStorage())..dio.httpClientAdapter = adapter;
    return (
      repo: ChatRepository(client, db, Outbox(db), 'user_2', 'Dana', 'en'),
      sent: adapter,
    );
  }

  test('a photo sent privately says so on the wire', () async {
    final threadId = await seedSmsThread();
    final b = build();

    await b.repo.sendMessageWithImages(
      threadId,
      '2',
      'Do not quote under 400',
      [
        photo,
      ],
      internal: true,
    );

    expect(
      b.sent.fields.any((f) => f.key == 'internal' && f.value == '1'),
      isTrue,
      reason: 'the photo and the caption beside it were texted to the customer',
    );
  });

  test('an ordinary photo does not claim to be private', () async {
    final threadId = await seedSmsThread();
    final b = build();

    await b.repo.sendMessageWithImages(threadId, '2', 'Here it is', [photo]);

    expect(b.sent.fields.any((f) => f.key == 'internal'), isFalse);
  });

  test('the caption still rides along', () async {
    final threadId = await seedSmsThread();
    final b = build();

    await b.repo.sendMessageWithImages(threadId, '2', 'Look at this', [
      photo,
    ], internal: true);

    expect(
      b.sent.fields.any((f) => f.key == 'message' && f.value == 'Look at this'),
      isTrue,
    );
  });

  /// The bubble has to look private too, or the contractor cannot tell what
  /// the customer received.
  test('the local bubble is marked private', () async {
    final threadId = await seedSmsThread();
    final b = build();

    await b.repo.sendMessageWithImages(threadId, '2', 'Private note', [
      photo,
    ], internal: true);

    final messages = await db.watchMessages(threadId).first;
    expect(messages.single.isInternal, isTrue);
  });
}
