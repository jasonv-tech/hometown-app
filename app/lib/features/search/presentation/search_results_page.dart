import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/premium_gate.dart';
import 'package:hometown_workforce/core/widgets/typing_dots.dart';
import 'package:hometown_workforce/features/chat/data/chat_repository.dart';
import 'package:hometown_workforce/features/messenger/presentation/widgets/message_bubble.dart';
import 'package:hometown_workforce/features/projects/data/projects_api.dart';
import 'package:hometown_workforce/features/schedule/data/appointments_api.dart';
import 'package:hometown_workforce/features/search/presentation/widgets/booking_confirmation_sheet.dart';

/// C-02 results: a chat-style AI booking screen. Reuses the chat layer — a
/// thread is created on first open, messages stream from Drift, and an
/// assistant reply that confirms a booking surfaces the confirmation sheet.
///
/// When opened from a project step (C-04), [initialPrompt] primes the chat
/// and the booked appointment is linked back to that step.
class SearchResultsPage extends ConsumerStatefulWidget {
  const SearchResultsPage({
    super.key,
    this.initialPrompt,
    this.linkProjectId,
    this.linkStepId,
  });

  final String? initialPrompt;
  final int? linkProjectId;
  final int? linkStepId;

  @override
  ConsumerState<SearchResultsPage> createState() => _SearchResultsPageState();
}

class _SearchResultsPageState extends ConsumerState<SearchResultsPage> {
  final _input = TextEditingController();
  Timer? _poll;
  int? _threadId;
  String? _remoteId;
  bool _bookedShown = false;
  bool _aiGenerating = false;
  DateTime _lastTypingPing = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_ensure()));
    // Liveness pulse: cheap 2s poll for new messages + AI-generating state.
    _poll = Timer.periodic(
      const Duration(seconds: 2),
      (_) => unawaited(_tick()),
    );
  }

  @override
  void dispose() {
    _poll?.cancel();
    _input.dispose();
    super.dispose();
  }

  /// Create (or reuse) a consumer booking thread, then start polling for the
  /// AI reply. A local thread is created first so the screen works offline.
  Future<void> _ensure() async {
    if (_threadId != null) return;
    final db = ref.read(appDatabaseProvider);
    final owner = ref.read(ownerUserIdProvider);
    // Read before any await so the AI greets in the app's language.
    final languageCode = Localizations.localeOf(context).languageCode;

    // Reuse the user's existing booking thread instead of creating a new
    // backend AI thread on every open (that spammed orphan threads).
    final existing = await db.latestInAppThread(owner);
    if (existing != null) {
      _remoteId = existing.remoteId;
      if (!mounted) return;
      setState(() => _threadId = existing.id);
      final reusePrompt = widget.initialPrompt?.trim();
      if (reusePrompt != null && reusePrompt.isNotEmpty && _remoteId != null) {
        await ref
            .read(chatRepositoryProvider)
            .sendMessage(existing.id, _remoteId!, reusePrompt);
      }
      await _refresh();
      return;
    }

    try {
      final res = await ref
          .read(apiClientProvider)
          .dio
          .post<Map<String, dynamic>>(
            ApiEndpoints.chats,
            data: {
              'is_ai_chat': true,
              'source_type': ThreadSource.inApp.name,
              // So the AI greets + replies in the app's language.
              'language': languageCode,
            },
          );
      // The create endpoint returns {thread_id: N} at the top level; older
      // shapes used data.id / id. Without thread_id the remote id stayed null
      // and every booking message was silently dropped offline.
      final body = res.data ?? const <String, dynamic>{};
      final rawId =
          body['thread_id'] ??
          (body['data'] as Map?)?['id'] ??
          body['id'];
      // Guard: a malformed response must not persist the literal 'null'.
      _remoteId = rawId == null ? null : '$rawId';
    } on DioException catch (e) {
      Log.w('search.ensureThread offline: ${ApiClient.mapError(e)}');
    } on Object catch (e, st) {
      Log.e('search.ensureThread failed', error: e, stackTrace: st);
    }
    final localId = await db.upsertThread(
      ChatThreadsCompanion.insert(
        remoteId: Value(_remoteId),
        ownerUserId: owner,
        sourceType: ThreadSource.inApp,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    setState(() => _threadId = localId);
    final prompt = widget.initialPrompt?.trim();
    if (prompt != null && prompt.isNotEmpty && _remoteId != null) {
      await ref
          .read(chatRepositoryProvider)
          .sendMessage(localId, _remoteId!, prompt);
    }
    await _refresh();
  }

  Future<void> _refresh() async {
    final id = _threadId;
    final remote = _remoteId;
    if (id == null || remote == null) return;
    final repo = ref.read(chatRepositoryProvider);
    await repo.refreshMessages(id, remote);
    await repo.markRead(id, remote);
    await _checkBooked(id);
  }

  int _lastRemoteMessageId() {
    final id = _threadId;
    if (id == null) return 0;
    final rows = ref.read(threadMessagesProvider(id)).value;
    var max = 0;
    for (final m in rows ?? const <ChatMessage>[]) {
      final mid = int.tryParse(m.remoteId ?? '') ?? 0;
      if (mid > max) max = mid;
    }
    return max;
  }

  Future<void> _tick() async {
    final remote = _remoteId;
    if (remote == null || !mounted) return;
    final pulse = await ref
        .read(chatRepositoryProvider)
        .pulse(remote, lastRemoteId: _lastRemoteMessageId());
    if (pulse == null || !mounted) return;
    setState(() => _aiGenerating = pulse.aiGenerating || pulse.othersTyping);
    if (pulse.hasNew) await _refresh();
  }

  void _onTyping(String _) {
    final remote = _remoteId;
    if (remote == null) return;
    final now = DateTime.now();
    if (now.difference(_lastTypingPing).inMilliseconds < 2500) return;
    _lastTypingPing = now;
    unawaited(ref.read(chatRepositoryProvider).sendTyping(remote));
  }

  /// When an assistant message lands carrying `appointment_confirmed`
  /// metadata, confirm the booking with a sheet that links to the new
  /// appointment (refreshed from the schedule API for date + provider).
  Future<void> _checkBooked(int threadId) async {
    if (_bookedShown) return;
    final messages = ref.read(threadMessagesProvider(threadId)).value;
    if (messages == null) return;
    for (final m in messages) {
      if (m.role != MessageRole.assistant) continue;
      final raw = m.aiActionJson;
      if (raw == null || !raw.contains('appointment_confirmed')) continue;
      _bookedShown = true;
      String? apptId;
      String? contractorThreadRemoteId;
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map && decoded['appointment_confirmed'] == true) {
          apptId = decoded['appointment_id']?.toString();
          // The booking spins up a real client↔contractor chat; we move the
          // customer into it (leaving the AI booking chat in the past).
          contractorThreadRemoteId =
              decoded['contractor_thread_id']?.toString();
        }
      } on FormatException {
        // Malformed metadata: still confirm, just without the detail link.
      }
      ref.invalidate(consumerAppointmentsProvider);
      ConsumerAppointment? appt;
      if (apptId != null) {
        final list = await ref
            .read(consumerAppointmentsProvider.future)
            .catchError((Object _) => const <ConsumerAppointment>[]);
        appt = list.where((a) => a.id == apptId).firstOrNull;
      }
      // Booked from a project step: link the appointment back to it.
      final projectId = widget.linkProjectId;
      final stepId = widget.linkStepId;
      if (projectId != null && stepId != null && apptId != null) {
        final linked = await ref
            .read(projectsApiProvider)
            .updateStep(projectId, stepId, appointmentId: apptId);
        if (linked is Success && mounted) {
          ref.invalidate(consumerProjectsProvider);
          AppSnackBar.success(context, context.l10n.projectStepLinked);
        }
      }
      if (!mounted) return;
      await showBookingConfirmationSheet(
        context,
        appointment: appt,
        appointmentId: apptId,
      );
      // Transition: once booked, this AI chat belongs to the past. Move the
      // customer into the real conversation with the contractor (resolve the
      // local thread from the server id, refreshing the inbox once if needed),
      // replacing the AI screen so Back doesn't return to it.
      if (mounted && contractorThreadRemoteId != null) {
        await _openContractorThread(contractorThreadRemoteId);
      }
      return;
    }
  }

  /// Resolve the server-side contractor thread id to its local Drift id and
  /// open it, replacing the current AI chat screen.
  Future<void> _openContractorThread(String remoteId) async {
    final db = ref.read(appDatabaseProvider);
    var thread = await db.threadByRemoteId(remoteId);
    if (thread == null) {
      await ref.read(chatRepositoryProvider).refreshThreads();
      thread = await db.threadByRemoteId(remoteId);
    }
    if (!mounted || thread == null) return;
    // replace (not push): the AI booking chat is done, Back should go to the
    // inbox/home, not back into the finished AI conversation.
    context.pushReplacement('/messages/${thread.id}');
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    final id = _threadId;
    if (text.isEmpty || id == null) return;
    _input.clear();
    if (_remoteId == null) {
      // The thread never got a remote id (offline at open, or the create
      // call failed). Retry creating it now so the message has somewhere to
      // go instead of being silently dropped.
      await _ensure();
    }
    final remote = _remoteId;
    if (!mounted) return;
    if (remote == null) {
      // Still offline: hint, but the message text is preserved in the field.
      _input.text = text;
      AppSnackBar.show(context, context.l10n.searchOffline);
      return;
    }
    await ref.read(chatRepositoryProvider).sendMessage(id, remote, text);
    unawaited(_refresh());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final id = _threadId;
    final messages = id == null
        ? const AsyncValue<List<ChatMessage>>.loading()
        : ref.watch(threadMessagesProvider(id));
    // Booking a pro through the concierge needs an account (the thread + the
    // pro's replies must reach the user). Anon gets a sign-in teaser instead
    // of a chat that, on send, returns a misleading "needs internet" error.
    final needsSignIn =
        gateReasonFor(ref, GateTier.signedIn) != GateReason.unlocked;
    if (needsSignIn) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.searchPrompt)),
        body: const Padding(
          padding: EdgeInsets.all(Sp.s16),
          child: PremiumTeaser(
            reason: GateReason.needsSignIn,
            next: '/search/results',
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.searchPrompt)),
      // Cap the chat to a centered column so the booking concierge doesn't
      // stretch edge-to-edge on a wide screen (tablet / iPad). No-op on phones.
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Layout.maxContentWidth),
          child: Column(
            children: [
              Expanded(
                child: messages.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => Center(
                    child: BodyText.m(l10n.searchHint, muted: true),
                  ),
                  data: (rows) {
                    if (rows.isEmpty && !_aiGenerating) {
                      return Center(
                        child: BodyText.m(l10n.searchHint, muted: true),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(Sp.s16),
                      itemCount: rows.length + (_aiGenerating ? 1 : 0),
                      itemBuilder: (_, i) => i >= rows.length
                          ? const TypingBubble(isAi: true)
                          : MessageBubble(message: rows[i]),
                    );
                  },
                ),
              ),
              _InputBar(
                  controller: _input, onSend: _send, onChanged: _onTyping),
            ],
          ),
        ),
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.onSend,
    this.onChanged,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(Sp.s12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: context.l10n.searchHint,
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Rd.pill),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: onChanged,
                onSubmitted: (_) => onSend(),
              ),
            ),
            const SizedBox(width: Sp.s8),
            IconButton.filled(
              onPressed: onSend,
              icon: const Icon(AppIcons.forward),
            ),
          ],
        ),
      ),
    );
  }
}
