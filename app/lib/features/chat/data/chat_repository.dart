import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/l10n/locale_provider.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/core/sync/sync_coordinator.dart';
import 'package:hometown_workforce/core/sync/sync_operation.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:hometown_workforce/features/auth/data/auth_controller.dart';
import 'package:hometown_workforce/features/chat/data/ai_overrides.dart';
import 'package:hometown_workforce/features/chat/data/manual_unread.dart';
import 'package:hometown_workforce/features/notifications/data/muted_threads.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'chat_repository.g.dart';

/// Whether the AI is currently answering a thread, per the server's payload.
///
/// `is_ai_chat` is the thread TYPE (the AI owns this conversation) and
/// `is_ai_active` its STATE (it is answering right now). Reading them as
/// `is_ai_chat || is_ai_active` pinned every AI thread to "on", so the 5s inbox
/// poll undid the contractor's "turn the AI off" seconds after they tapped it -
/// Jason's "the AI turns itself back on". Only the state counts; the type is
/// the fallback for a server too old to send one.
bool aiActiveFromPayload(Map<String, dynamic> t) =>
    t.containsKey('is_ai_active')
    ? t['is_ai_active'] == true
    : t['is_ai_chat'] == true;

/// Chat + AI messaging. Reuses the existing Laravel `/api/chats` endpoints.
/// Threads + messages are cached in Drift for offline read; sends write the
/// user's message locally first, then POST. The AI reply is generated
/// server-side and pulled via [refreshMessages] (poll fallback to SSE).
class ChatRepository {
  ChatRepository(
    this._client,
    this._db,
    this._outbox,
    this._ownerUserId,
    this._ownerFirstName,
    this._languageCode,
  );

  final ApiClient _client;
  final AppDatabase _db;
  final Outbox _outbox;
  final String _ownerUserId;
  final String? _ownerFirstName;

  /// The app's active language (e.g. 'es'/'en'), sent with messages so the AI
  /// replies in the user's language — not just the initial greeting.
  final String _languageCode;

  /// Inbox stream, optionally scoped to a surface ('contractor'/'client') so
  /// the two profiles' inboxes don't mix for a dual-profile user.
  Stream<List<ChatThread>> watchThreads({String? surface}) =>
      _db.watchThreads(_ownerUserId, surface: surface);

  /// One-shot list of the owner's threads (e.g. the forward-to picker).
  Future<List<ChatThread>> allThreadsOnce() =>
      _db.watchThreads(_ownerUserId).first;
  Stream<ChatThread?> watchThread(int id) => _db.watchThreadById(id);

  /// The text conversation already open with this customer, if any.
  Future<ChatThread?> smsThreadWith({int? customerId, String? phone}) =>
      _db.smsThreadWith(_ownerUserId, customerId: customerId, phone: phone);

  /// The texts about a job: the one tied to it, its booking's, its customer's.
  Future<ChatThread?> textsForJob({
    int? jobId,
    String? appointmentRemoteId,
    int? customerId,
    String? phone,
  }) => _db.textsForJob(
    _ownerUserId,
    jobId: jobId,
    appointmentRemoteId: appointmentRemoteId,
    customerId: customerId,
    phone: phone,
  );

  /// Every text conversation on the pro's line, newest first.
  Future<List<ChatThread>> smsThreads() => _db.smsThreads(_ownerUserId);

  /// The pro said this conversation is about [jobId] (and [customerId]): the
  /// job's texts button opens it from now on, and the chat shows the job.
  Future<void> tieTexts(int threadId, {int? jobId, int? customerId}) async {
    if (jobId != null) await _db.pinThreadJob(threadId, jobId);
    if (customerId != null) await _db.linkThreadCustomer(threadId, customerId);
  }

  Stream<List<ChatMessage>> watchMessages(int threadId) =>
      _db.watchMessages(threadId);

  /// Last inbox ETag per (owner, surface): the list is polled every few
  /// seconds, so an unchanged inbox comes back as an empty 304 and skips all
  /// the JSON + Drift work.
  static final Map<String, String> _inboxEtags = {};

  /// Pull the thread list for [surface] ('contractor'/'client') into Drift.
  Future<Result<Unit>> refreshThreads({String? surface}) async {
    try {
      final etagKey = '$_ownerUserId|${surface ?? ''}';
      final etag = _inboxEtags[etagKey];
      final res = await _client.dio.get<dynamic>(
        ApiEndpoints.chats,
        queryParameters: surface == null ? null : {'surface': surface},
        options: Options(
          headers: etag == null ? null : {'If-None-Match': etag},
          validateStatus: (s) =>
              s != null && (s == 304 || (s >= 200 && s < 300)),
        ),
      );
      if (res.statusCode == 304) return const Success(unit);
      final newEtag = res.headers.value('etag');
      if (newEtag != null) _inboxEtags[etagKey] = newEtag;
      final raw = res.data;
      final list = switch (raw) {
        {'data': final List<dynamic> l} => l.cast<Map<String, dynamic>>(),
        final List<dynamic> l => l.cast<Map<String, dynamic>>(),
        _ => const <Map<String, dynamic>>[],
      };
      for (final t in list) {
        await _upsertThread(t);
      }
      // Reconcile only within THIS surface: drop synced threads of this surface
      // the server no longer returns, without touching the other surface's
      // threads (so switching profiles never wipes the other inbox).
      final serverIds = list.map((t) => '${t['id']}').toSet();
      await _db.deleteSyncedThreadsNotIn(
        _ownerUserId,
        serverIds,
        surface: surface,
      );
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('chat.refreshThreads failed', error: e, stackTrace: st);
      return const Fail(Failure.unexpected(message: 'Could not load chats.'));
    }
  }

  /// Pull a single thread + its messages into Drift.
  Future<Result<Unit>> refreshMessages(
    int localThreadId,
    String remoteId,
  ) async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        ApiEndpoints.chat(remoteId),
      );
      // The show endpoint returns `messages` at the top level (legacy
      // clients read a `data` envelope; keep it as a fallback).
      final root = res.data ?? const <String, dynamic>{};
      final data = (root['data'] as Map?)?.cast<String, dynamic>() ?? root;
      final messages = (data['messages'] as List? ?? [])
          .cast<Map<String, dynamic>>();
      final serverContents = <String>{};
      for (final m in messages) {
        serverContents.add((m['content'] as String? ?? '').trim());
        await _upsertMessage(localThreadId, m);
      }
      // Locally-written bubbles have no remoteId; once the server echoes the
      // same content back they would duplicate. Drop the landed locals.
      await _db.pruneEchoedLocalMessages(localThreadId, serverContents);
      // The open conversation is the one place the inbox poll does not reach,
      // so its "AI is replying for you" was only ever as fresh as the last
      // time the inbox was on screen.
      final thread = (root['thread'] as Map?)?.cast<String, dynamic>();
      if (thread != null && thread.containsKey('is_ai_active')) {
        await _takeServerAiState(
          localThreadId,
          remoteId,
          server: aiActiveFromPayload(thread),
        );
      }
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('chat.refreshMessages failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not load messages.'),
      );
    }
  }

  /// Send a message: write the user's bubble locally, then POST. When the
  /// network call fails the send is queued through the outbox instead of
  /// being silently discarded — the bubble the user sees will deliver.
  /// [internal] sends the line privately to the assistant: the customer never
  /// receives it and never sees it, and it does not count as taking over the
  /// conversation the way an ordinary reply does. Only meaningful on an SMS
  /// thread, where the business side is the one typing.
  Future<Result<Unit>> sendMessage(
    int localThreadId,
    String remoteThreadId,
    String content, {
    bool internal = false,
  }) async {
    try {
      // On an SMS thread the human sending here is the contractor → business
      // side. In-app chats keep 'user'. (The server stamps the same role.)
      final thread = await _db.threadById(localThreadId);
      final role = thread?.sourceType == ThreadSource.sms
          ? MessageRole.contractor
          : MessageRole.user;
      final isInternal = internal && thread?.sourceType == ThreadSource.sms;
      await _db.upsertMessage(
        ChatMessagesCompanion.insert(
          threadId: localThreadId,
          role: role,
          content: content,
          isInternal: Value(isInternal),
          createdAt: DateTime.now(),
        ),
      );
    } on Object catch (e, st) {
      Log.e('chat.sendMessage local write failed', error: e, stackTrace: st);
      return const Fail(Failure.storage(message: 'Could not send.'));
    }
    try {
      await _client.dio.post<void>(
        ApiEndpoints.chatMessages(remoteThreadId),
        // The Laravel request validates `message` (required_without:images).
        // `language` makes the AI reply in the user's language, not just greet.
        data: {
          'message': content,
          'language': _languageCode,
          if (internal) 'internal': true,
        },
      );
      return const Success(unit);
    } on DioException catch (e) {
      Log.w('chat.sendMessage queued for retry: ${ApiClient.mapError(e)}');
      await _outbox.enqueue(SyncOperation.messageSend, {
        'thread_remote_id': remoteThreadId,
        'content': content,
        // A queued private line must still arrive private: without this a
        // reconnect would deliver it to the customer.
        if (internal) 'internal': true,
        // Keep the language so a reconnect-flushed message still gets an AI
        // reply in the user's language (not the server default).
        'language': _languageCode,
      });
      return const Success(unit);
    } on Object catch (e, st) {
      Log.e('chat.sendMessage failed', error: e, stackTrace: st);
      return const Fail(Failure.unexpected(message: 'Could not send.'));
    }
  }

  /// Start (or reuse) a 1:1 direct message with another user (pro-to-pro DM).
  /// Returns the LOCAL thread id so the caller can open the conversation.
  Future<Result<int>> createDirectMessage({
    required String peerId,
    String? peerName,
  }) async {
    try {
      final res = await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.chatDirectMessage,
        data: {'peer_id': int.tryParse(peerId) ?? peerId},
      );
      final rawId = res.data?['thread_id'];
      if (rawId == null) {
        return const Fail(
          Failure.unexpected(message: 'Could not start the message.'),
        );
      }
      final remoteId = '$rawId';
      // Upsert a local thread so the conversation opens immediately and works
      // offline thereafter.
      final existing = await _db.threadByRemoteId(remoteId);
      await _db.upsertThread(
        ChatThreadsCompanion(
          id: existing != null ? Value(existing.id) : const Value.absent(),
          remoteId: Value(remoteId),
          ownerUserId: Value(_ownerUserId),
          sourceType: const Value(ThreadSource.inApp),
          sourceNumber: Value(peerName ?? existing?.sourceNumber),
          isDirect: const Value(true),
          isAiActive: const Value(false),
          createdAt: Value(existing?.createdAt ?? DateTime.now()),
          updatedAt: Value(DateTime.now()),
        ),
      );
      // Re-read by remote id for the authoritative local id: insertOnConflict
      // returns the rowid of the affected row, which on an UPDATE path (the
      // thread already existed by unique remote_id) isn't the primary key.
      final saved = await _db.threadByRemoteId(remoteId);
      if (saved == null) {
        return const Fail(
          Failure.unexpected(message: 'Could not open the message.'),
        );
      }
      return Success(saved.id);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('chat.createDirectMessage failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not start the message.'),
      );
    }
  }

  /// Start (or reuse) an SMS conversation the contractor initiates and send the
  /// first text from their business line — all inside the app. The server keeps
  /// the AI off for a human-started thread, so it never auto-replies.
  Future<Result<int>> createSmsConversation({
    required String phoneE164,
    required String firstMessage,
    String? customerName,
  }) async {
    try {
      final name = customerName?.trim();
      final res = await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.chatStartSms,
        data: {
          'phone': phoneE164,
          'customer_phone': phoneE164,
          'customer_name': ?(name == null || name.isEmpty ? null : name),
          'message': firstMessage,
          'language': _languageCode,
        },
      );
      final rawId = res.data?['thread_id'];
      if (rawId == null) {
        return const Fail(
          Failure.unexpected(message: 'Could not start the message.'),
        );
      }
      final remoteId = '$rawId';
      final existing = await _db.threadByRemoteId(remoteId);
      await _db.upsertThread(
        ChatThreadsCompanion(
          id: existing != null ? Value(existing.id) : const Value.absent(),
          remoteId: Value(remoteId),
          ownerUserId: Value(_ownerUserId),
          sourceType: const Value(ThreadSource.sms),
          sourceNumber: Value(
            name == null || name.isEmpty ? phoneE164 : name,
          ),
          isDirect: const Value(false),
          isAiActive: const Value(false),
          lastMessagePreview: Value(firstMessage),
          lastMessageAt: Value(DateTime.now()),
          createdAt: Value(existing?.createdAt ?? DateTime.now()),
          updatedAt: Value(DateTime.now()),
        ),
      );
      final saved = await _db.threadByRemoteId(remoteId);
      if (saved == null) {
        return const Fail(
          Failure.unexpected(message: 'Could not open the message.'),
        );
      }
      // Optimistic local copy of the first text so the thread isn't empty when
      // it opens; the server already stored it and the next pull dedupes.
      await _db.upsertMessage(
        ChatMessagesCompanion.insert(
          threadId: saved.id,
          // Contractor-sent on an SMS thread → business side, not 'user'.
          role: MessageRole.contractor,
          content: firstMessage,
          createdAt: DateTime.now(),
        ),
      );
      return Success(saved.id);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      Log.e('chat.createSmsConversation failed', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Could not start the message.'),
      );
    }
  }

  /// Send a message with image attachments (multipart). Writes a local bubble
  /// first (so it appears instantly), then uploads. Images can't be queued
  /// offline (the file may be gone later), so a failed upload surfaces an error
  /// instead of silently dropping.
  /// [internal] carries the composer's private flag, exactly as [sendMessage]
  /// does. Without it, attaching a photo with the lock visibly closed sent the
  /// photo AND the caption typed beside it straight to the customer — the lock
  /// lying in the one direction it exists to prevent.
  Future<Result<Unit>> sendMessageWithImages(
    int localThreadId,
    String remoteThreadId,
    String? content,
    List<String> imagePaths, {
    bool internal = false,
  }) async {
    final text = (content ?? '').trim();
    // Local id of the optimistic bubble, so we can REMOVE it if the upload
    // fails — otherwise it lingers forever as a stuck "sending" row with no
    // way to retry (the bug Abraham hit: image stays loading, no error/retry).
    int? localMsgId;
    try {
      final thread = await _db.threadById(localThreadId);
      final role = thread?.sourceType == ThreadSource.sms
          ? MessageRole.contractor
          : MessageRole.user;
      final isInternal = internal && thread?.sourceType == ThreadSource.sms;
      localMsgId = await _db.upsertMessage(
        ChatMessagesCompanion.insert(
          threadId: localThreadId,
          role: role,
          // Match the backend's image-only placeholder ('[Image]') so the echo
          // de-dupe (pruneEchoedLocalMessages, by content) removes this local
          // bubble once the server copy arrives — otherwise it lingers forever.
          content: text.isEmpty ? '[Image]' : text,
          isInternal: Value(isInternal),
          createdAt: DateTime.now(),
        ),
      );
    } on Object catch (e, st) {
      Log.e('chat.sendWithImages local write failed', error: e, stackTrace: st);
      return const Fail(Failure.storage(message: 'Could not send.'));
    }
    try {
      // Build multipart manually like the social feed (which uploads fine): a
      // Map can't hold multiple 'images[]' keys — it dedups, producing a
      // malformed body the server resets (the on-device connectionError). Each
      // file goes to .files as a separate MapEntry under the same field name.
      final form = FormData();
      form.fields.add(MapEntry('language', _languageCode));
      if (text.isNotEmpty) form.fields.add(MapEntry('message', text));
      // Multipart carries strings, and Laravel's `boolean` rule accepts '1'.
      if (internal) form.fields.add(const MapEntry('internal', '1'));
      for (final p in imagePaths) {
        form.files.add(MapEntry('images[]', await MultipartFile.fromFile(p)));
      }
      await _client.dio.post<void>(
        ApiEndpoints.chatMessages(remoteThreadId),
        data: form,
      );
      // Pull the server copy so the bubble shows the hosted image URL(s).
      await refreshMessages(localThreadId, remoteThreadId);
      return const Success(unit);
    } on DioException catch (e) {
      // Roll back the optimistic bubble so it doesn't hang as "sending". The
      // user gets a clear error and can re-pick the photo to retry.
      await _db.deleteMessage(localMsgId);
      Log.w('chat.sendWithImages failed: ${ApiClient.mapError(e)}');
      return Fail(ApiClient.mapError(e));
    } on Object catch (e, st) {
      await _db.deleteMessage(localMsgId);
      Log.e('chat.sendWithImages failed', error: e, stackTrace: st);
      return const Fail(Failure.unexpected(message: 'Could not send.'));
    }
  }

  /// Toggle AI handling for a thread (contractor take-over / let-AI-handle).
  /// Optimistic local flip + the server call that actually stops the AI;
  /// reverts the flip when the server rejects it.
  Future<Result<Unit>> setAiActive(
    int localThreadId, {
    required bool active,
  }) async {
    Future<void> write({required bool value}) =>
        (_db.update(_db.chatThreads)..where((t) => t.id.equals(localThreadId)))
            .write(ChatThreadsCompanion(isAiActive: Value(value)));

    await write(value: active);
    final thread = await (_db.select(
      _db.chatThreads,
    )..where((t) => t.id.equals(localThreadId))).getSingleOrNull();
    final remoteId = thread?.remoteId;
    if (remoteId == null || remoteId.startsWith('local_')) {
      return const Success(unit); // Local-only thread: nothing to tell yet.
    }
    // Hold the choice across syncs until the server echoes it back. The inbox
    // polls every 5s, so without this the flip is visibly undone mid-request.
    await AiOverrides.set(remoteId, active: active);
    try {
      await _client.dio.post<void>(
        ApiEndpoints.chatAiActive(remoteId),
        data: {'active': active},
      );
      return const Success(unit);
    } on DioException catch (e) {
      await write(value: !active);
      await AiOverrides.clear(remoteId);
      return Fail(ApiClient.mapError(e));
    }
  }

  /// The pro's own reply paused the AI on the server, as RecordProTextAction
  /// does once the customer has written: the switch says so now, not at the
  /// next poll, and an older tap no longer holds it on.
  Future<void> markAiPausedByReply(int localThreadId) async {
    final remoteId = (await _db.threadById(localThreadId))?.remoteId;
    if (remoteId != null) await AiOverrides.clear(remoteId);
    await (_db.update(_db.chatThreads)
          ..where((t) => t.id.equals(localThreadId)))
        .write(const ChatThreadsCompanion(isAiActive: Value(false)));
  }

  /// Writes the server's AI state onto the local thread, as the inbox poll
  /// does: a just-tapped toggle still wins until it settles or expires.
  Future<void> _takeServerAiState(
    int localThreadId,
    String remoteId, {
    required bool server,
  }) async {
    final local = await _db.threadById(localThreadId);
    if (local == null || local.isDirect) return;
    if (AiOverrides.settled(remoteId, server: server)) {
      await AiOverrides.clear(remoteId);
    }
    final value = AiOverrides.resolve(remoteId, server: server);
    if (local.isAiActive == value) return;
    await (_db.update(_db.chatThreads)
          ..where((t) => t.id.equals(localThreadId)))
        .write(ChatThreadsCompanion(isAiActive: Value(value)));
  }

  /// Set a thread's organizational status (open / snoozed / archived). This is
  /// a local-first device state the inbox filters read; it takes effect
  /// instantly offline. (No backend sync endpoint yet — purely on-device.)
  Future<void> setStatus(int localThreadId, ThreadStatus status) =>
      (_db.update(_db.chatThreads)..where((t) => t.id.equals(localThreadId)))
          .write(ChatThreadsCompanion(status: Value(status)));

  /// Pin / unpin a conversation (device-local; pinned threads sort to top).
  Future<void> setPinned(int localThreadId, bool pinned) =>
      (_db.update(_db.chatThreads)..where((t) => t.id.equals(localThreadId)))
          .write(ChatThreadsCompanion(pinned: Value(pinned)));

  /// Mute / unmute a conversation (device-local; suppresses notifications).
  /// Mirrors the thread's remote id into [MutedThreads] so the push handler,
  /// which runs outside Riverpod, can honor it.
  Future<void> setMuted(int localThreadId, bool muted) async {
    await (_db.update(_db.chatThreads)
          ..where((t) => t.id.equals(localThreadId)))
        .write(ChatThreadsCompanion(muted: Value(muted)));
    final thread = await (_db.select(
      _db.chatThreads,
    )..where((t) => t.id.equals(localThreadId))).getSingleOrNull();
    final remoteId = thread?.remoteId;
    if (remoteId != null && remoteId.isNotEmpty) {
      await MutedThreads.setMuted(remoteId, muted);
    }
  }

  /// Mark a conversation unread locally (bumps the badge so it stands out in
  /// the inbox). Recorded in [ManualUnread] so the inbox poll doesn't clear the
  /// badge back to the server's read state before the user opens the thread.
  Future<void> markThreadUnread(int localThreadId) async {
    await (_db.update(_db.chatThreads)
          ..where((t) => t.id.equals(localThreadId)))
        .write(const ChatThreadsCompanion(unreadCount: Value(1)));
    final thread = await (_db.select(
      _db.chatThreads,
    )..where((t) => t.id.equals(localThreadId))).getSingleOrNull();
    final remoteId = thread?.remoteId;
    if (remoteId != null && remoteId.isNotEmpty) {
      await ManualUnread.add(remoteId);
    }
  }

  /// Batch [setStatus] for bulk inbox actions (multi-select archive/snooze).
  Future<void> setStatusBulk(
    Iterable<int> localThreadIds,
    ThreadStatus status,
  ) async {
    for (final id in localThreadIds) {
      await setStatus(id, status);
    }
  }

  /// Delete a single message: removes the local bubble instantly, then tells
  /// the server (best-effort). Standard messaging long-press → Delete.
  Future<Result<Unit>> deleteMessage(
    int localMessageId,
    String? remoteThreadId,
    String? remoteMessageId,
  ) async {
    await _db.deleteMessage(localMessageId);
    if (remoteThreadId == null ||
        remoteThreadId.startsWith('local_') ||
        remoteMessageId == null) {
      return const Success(unit); // Local-only message.
    }
    try {
      await _client.dio.delete<void>(
        ApiEndpoints.chatDeleteMessage(remoteThreadId, remoteMessageId),
      );
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    }
  }

  /// Delete a whole conversation: removes it (and its messages) locally, then
  /// on the server. Inbox → Delete chat.
  Future<Result<Unit>> deleteThread(
    int localThreadId,
    String? remoteThreadId,
  ) async {
    await _db.transaction(() async {
      await (_db.delete(
        _db.chatMessages,
      )..where((m) => m.threadId.equals(localThreadId))).go();
      await (_db.delete(
        _db.chatThreads,
      )..where((t) => t.id.equals(localThreadId))).go();
    });
    if (remoteThreadId == null || remoteThreadId.startsWith('local_')) {
      return const Success(unit);
    }
    try {
      await _client.dio.delete<void>(ApiEndpoints.chatDelete(remoteThreadId));
      return const Success(unit);
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    }
  }

  /// Delete several messages at once (multi-select → Delete). Best-effort per
  /// message; local rows go first so the UI updates instantly.
  Future<void> deleteMessagesBulk(
    Iterable<ChatMessage> messages,
    String? remoteThreadId,
  ) async {
    for (final m in messages) {
      await deleteMessage(m.id, remoteThreadId, m.remoteId);
    }
  }

  /// One cheap poll driving the live chat UI. Null when offline.
  Future<ChatPulse?> pulse(String remoteId, {int lastRemoteId = 0}) async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        ApiEndpoints.chatPulse(remoteId),
        queryParameters: {'last': lastRemoteId},
      );
      final d = res.data ?? const <String, dynamic>{};
      return ChatPulse(
        hasNew: d['new'] == true,
        aiGenerating: d['ai_generating'] == true,
        othersTyping: d['others_typing'] == true,
        readAtOthers: d['read_at_others'] is String
            ? DateTime.tryParse(d['read_at_others'] as String)?.toLocal()
            : null,
      );
    } on DioException {
      return null;
    }
  }

  /// Fire-and-forget typing beacon (throttled by callers).
  Future<void> sendTyping(String remoteId) async {
    try {
      await _client.dio.post<void>(ApiEndpoints.chatTyping(remoteId));
    } on DioException {
      // Best-effort: typing hints are decorative.
    }
  }

  /// Mark the thread read: clears the local badge instantly and tells the
  /// server so the other side's read receipts update.
  Future<void> markRead(int localThreadId, String? remoteId) async {
    await _db.markThreadRead(localThreadId);
    if (remoteId == null) return;
    // Opening the thread clears any manual-unread override.
    await ManualUnread.remove(remoteId);
    try {
      await _client.dio.post<void>(ApiEndpoints.chatRead(remoteId));
    } on DioException {
      // Offline: the unread state re-syncs on the next thread refresh.
    }
  }

  Future<void> _upsertThread(Map<String, dynamic> t) async {
    final remoteId = '${t['id']}';
    final existing = await _db.threadByRemoteId(remoteId);
    final appt = (t['appointment'] as Map?)?.cast<String, dynamic>();
    // A conversation the assistant has figured out but hasn't booked yet ships
    // as `pending`. It fills the same snapshot fields as an appointment minus
    // the time, so the inbox renders one card either way and "has a time" stays
    // the honest test for a real appointment.
    final pending = appt == null
        ? (t['pending'] as Map?)?.cast<String, dynamic>()
        : null;
    final job = appt ?? pending;
    // `last_sender` is the first name of the author ('Assistant' for AI); the
    // list uses it only to decide the "You:" prefix, so compare to the owner.
    final lastSender = t['last_sender'] as String?;
    final ownerName = _ownerFirstName;
    final mine =
        lastSender != null &&
        ownerName != null &&
        lastSender.toLowerCase() == ownerName.toLowerCase();
    final customerName = job?['client_name'] as String?;
    // Direct messages carry the other party as `peer` — use their name as the
    // thread title so the inbox shows who you're talking to.
    final peerName =
        (t['peer'] as Map?)?.cast<String, dynamic>()['name'] as String?;
    // SMS conversations also carry a `peer` (the texting customer) but are NOT
    // direct messages: the contractor can still hand off to / from the AI, so
    // they must keep the AI toggle and an SMS badge.
    final isSms = t['channel'] == 'sms' || t['source_type'] == 'sms';
    final aiActiveFromServer = aiActiveFromPayload(t);
    final isDirect =
        !isSms &&
        (t['is_direct'] == true ||
            t['origin_type'] == 'dm' ||
            peerName != null);
    // Link the device-CRM customer by phone (once) so the chat can surface
    // their manual jobs alongside the booked appointments.
    var customerId = existing?.customerId;
    final smsPhone =
        (t['customer'] as Map?)?.cast<String, dynamic>()['phone'] as String?;
    if (customerId == null && smsPhone != null) {
      customerId = (await _db.customerByPhoneDigits(
        _ownerUserId,
        smsPhone,
      ))?.id;
    }
    // Hand the AI state back to the server the moment it reports the value the
    // user asked for, so an auto-resume (or a toggle from the web portal) is
    // never pinned out by a stale local intent.
    if (AiOverrides.settled(remoteId, server: aiActiveFromServer)) {
      await AiOverrides.clear(remoteId);
    }
    await _db.upsertThread(
      ChatThreadsCompanion(
        id: existing != null ? Value(existing.id) : const Value.absent(),
        remoteId: Value(remoteId),
        ownerUserId: Value(_ownerUserId),
        customerId: Value(customerId),
        sourceType: Value(
          isSms ? ThreadSource.sms : _source(t['source_type'] as String?),
        ),
        sourceNumber: Value(
          // Show a human title even without a linked local customer.
          (peerName != null && peerName.trim().isNotEmpty)
              ? peerName.trim()
              : (customerName != null && customerName.trim().isNotEmpty)
              ? customerName.trim()
              : (appt?['provider_name'] as String?) ?? existing?.sourceNumber,
        ),
        customerPhone: Value(smsPhone ?? existing?.customerPhone),
        // `is_ai_chat` is the thread TYPE and `is_ai_active` its STATE. OR-ing
        // them made every AI thread read "on" forever, so the 5s poll undid the
        // contractor's "turn the AI off" seconds after they tapped it. Read the
        // state, and fall back to the type only when the server is too old to
        // send one. A just-tapped toggle wins until the server confirms it.
        isAiActive: Value(
          !isDirect &&
              AiOverrides.resolve(remoteId, server: aiActiveFromServer),
        ),
        isDirect: Value(isDirect),
        // Preserve a manual "mark unread" the poll would otherwise clear: if
        // the server reports 0 unread but the user flagged it, keep the badge.
        unreadCount: Value(() {
          final serverUnread = (t['unread_count'] as num?)?.toInt() ?? 0;
          if (serverUnread == 0 && ManualUnread.contains(remoteId)) return 1;
          return serverUnread;
        }()),
        lastMessagePreview: Value(t['last_message'] as String?),
        lastMessageMine: Value(mine),
        appointmentAt: Value(_date(appt?['scheduled_at'])),
        appointmentStatus: Value(job?['status'] as String?),
        // Snapshot job display data (a mirror of the backend, refreshed every
        // sync — cloud is the source of truth) so MessengerJobCard and the
        // in-chat pinned context + map can render for SMS threads even without
        // a linked local Job row.
        apptServiceTitle: Value(job?['service_type'] as String?),
        apptPriceRange: Value(job?['price_range'] as String?),
        // The backend now resolves client_name from the CRM customer for SMS
        // (not the contractor); prefer it, fall back to peer.name.
        apptCustomerName: Value(() {
          final cn = customerName?.trim();
          if (cn != null && cn.isNotEmpty) return cn;
          final peer = peerName?.trim();
          return (peer != null && peer.isNotEmpty) ? peer : null;
        }()),
        apptAddress: Value(job?['address'] as String?),
        apptRemoteId: Value(appt?['id'] == null ? null : '${appt!['id']}'),
        // Multi-job carousel: cache the customer's active appointments list when
        // the backend sends more than one. Cloud is the source of truth, so this
        // is refreshed every sync; null when there's only a single appointment.
        apptListJson: Value(() {
          final list = t['appointments'];
          if (list is List && list.length > 1) return jsonEncode(list);
          return null;
        }()),
        // Surface this thread belongs to ('contractor'/'client'), from the
        // server index — keeps the two inboxes separate for dual-profile users.
        surface: Value(t['surface'] as String?),
        lastMessageAt: Value(
          _date(t['updated_at']) ?? _date(t['last_message_at']),
        ),
        createdAt: Value(existing?.createdAt ?? DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> _upsertMessage(int localThreadId, Map<String, dynamic> m) async {
    final remoteId = '${m['id']}';
    final existing = await _db.messageByRemoteId(remoteId);
    if (existing != null) return;
    final senderId = m['user_id'];
    await _db.upsertMessage(
      ChatMessagesCompanion.insert(
        remoteId: Value(remoteId),
        threadId: localThreadId,
        senderUserId: Value(
          senderId is num && senderId > 0 ? 'user_${senderId.toInt()}' : null,
        ),
        role: _role(m['role'] as String?),
        content: m['content'] as String? ?? '',
        // Whether this line went only to the assistant. The locally-written
        // bubble carries it, but the server's echo replaces that bubble on the
        // next refresh — so without reading it back here a private line looks
        // exactly like one the customer received, and the pro has no way to
        // tell them apart.
        isInternal: Value(m['is_internal'] == true),
        // The backend signals AI outcomes (e.g. appointment_confirmed)
        // through `metadata`; `ai_action` is the legacy field name.
        aiActionJson: Value(switch (m['metadata'] ?? m['ai_action']) {
          null => null,
          final Object v => jsonEncode(v),
        }),
        // Image attachments: keep just the display URL + thumbnail per item so
        // the bubble can render them. Null when the message has no images.
        attachmentsJson: Value(switch (m['attachments']) {
          final List<dynamic> a when a.isNotEmpty => jsonEncode([
            for (final att in a.whereType<Map<dynamic, dynamic>>())
              {
                'url': att['url'],
                'thumbnail_url': att['thumbnail_url'] ?? att['url'],
              },
          ]),
          _ => null,
        }),
        createdAt: _date(m['created_at']) ?? DateTime.now(),
      ),
    );
  }

  ThreadSource _source(String? s) => ThreadSource.values.firstWhere(
    (v) => v.name == s,
    orElse: () => ThreadSource.inApp,
  );

  MessageRole _role(String? s) => MessageRole.values.firstWhere(
    (v) => v.name == s,
    orElse: () => MessageRole.assistant,
  );

  DateTime? _date(Object? raw) =>
      raw is String ? DateTime.tryParse(raw)?.toLocal() : null;
}

/// Snapshot returned by the pulse endpoint.
class ChatPulse {
  const ChatPulse({
    required this.hasNew,
    required this.aiGenerating,
    required this.othersTyping,
    this.readAtOthers,
  });

  final bool hasNew;
  final bool aiGenerating;
  final bool othersTyping;
  final DateTime? readAtOthers;
}

@riverpod
ChatRepository chatRepository(Ref ref) {
  // Active language: the in-app override if set, else the platform locale.
  final override = ref.watch(localeControllerProvider)?.languageCode;
  final lang =
      override ??
      WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  return ChatRepository(
    ref.watch(apiClientProvider),
    ref.watch(appDatabaseProvider),
    ref.watch(outboxProvider),
    ref.watch(ownerUserIdProvider),
    ref.watch(authProvider)?.firstName,
    lang,
  );
}

final allThreadsProvider = StreamProvider.autoDispose<List<ChatThread>>(
  (ref) {
    final surface = ref.watch(activeSurfaceProvider) == UserRole.contractor
        ? 'contractor'
        : 'client';
    return ref.watch(chatRepositoryProvider).watchThreads(surface: surface);
  },
);

/// Count of threads with unread messages, for the Messages tab badge
/// (docs/11 Notification badge logic). Kept alive: the bottom nav is
/// permanently on screen. Scoped to the active surface so a consumer's badge
/// doesn't count contractor SMS chats and vice-versa.
final unreadThreadsCountProvider = StreamProvider<int>(
  (ref) {
    final surface = ref.watch(activeSurfaceProvider) == UserRole.contractor
        ? 'contractor'
        : 'client';
    return ref
        .watch(chatRepositoryProvider)
        .watchThreads(surface: surface)
        // Exclude archived: watchThreads now returns archived threads too (so
        // the Archived tab works), but the nav badge must match the visible
        // inbox, which hides archived — otherwise it over-counts.
        .map(
          (rows) => rows
              .where(
                (t) => t.unreadCount > 0 && t.status != ThreadStatus.archived,
              )
              .length,
        );
  },
);

final threadByIdProvider = StreamProvider.autoDispose.family<ChatThread?, int>(
  (ref, id) => ref.watch(chatRepositoryProvider).watchThread(id),
);

final threadMessagesProvider = StreamProvider.autoDispose
    .family<List<ChatMessage>, int>(
      (ref, threadId) =>
          ref.watch(chatRepositoryProvider).watchMessages(threadId),
    );
