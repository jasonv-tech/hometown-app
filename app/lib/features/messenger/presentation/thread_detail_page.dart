import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart'
    show Clipboard, ClipboardData, HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/assistant/assistant_gateway.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/maps/map_preview.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/avatar_tile.dart';
import 'package:hometown_workforce/core/widgets/photo_viewer.dart';
import 'package:hometown_workforce/core/widgets/premium_gate.dart';
import 'package:hometown_workforce/core/widgets/typing_dots.dart';
import 'package:hometown_workforce/features/availability/data/availability_repository.dart';
import 'package:hometown_workforce/features/availability/domain/availability.dart';
import 'package:hometown_workforce/features/chat/data/ai_typing_gate.dart';
import 'package:hometown_workforce/features/chat/data/chat_repository.dart';
import 'package:hometown_workforce/features/customers/data/customers_repository.dart';
import 'package:hometown_workforce/features/jobs/data/job_text_parser_repository.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';
import 'package:hometown_workforce/features/jobs/presentation/new_job_sheet.dart';
import 'package:hometown_workforce/features/messenger/domain/chat_action.dart';
import 'package:hometown_workforce/features/messenger/presentation/widgets/chat_action_card.dart';
import 'package:hometown_workforce/features/messenger/presentation/widgets/client_job_sheet.dart';
import 'package:hometown_workforce/features/messenger/presentation/widgets/message_bubble.dart';
import 'package:hometown_workforce/features/notifications/data/notification_service.dart';
import 'package:image_picker/image_picker.dart';

/// K-02.1: the conversation. AI bubbles are accent-tinted; the contractor can
/// take over (pause AI) from the app bar.
class ThreadDetailPage extends ConsumerStatefulWidget {
  const ThreadDetailPage({required this.id, super.key});
  final int id;

  @override
  ConsumerState<ThreadDetailPage> createState() => _ThreadDetailPageState();
}

class _ThreadDetailPageState extends ConsumerState<ThreadDetailPage>
    with WidgetsBindingObserver {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  Timer? _poll;
  String? _remoteId;
  bool _othersTyping = false;
  bool _aiGenerating = false;
  // Stops the AI "typing…" indicator from spinning forever when the server's
  // generating flag gets stuck (failed/stalled reply) — the reported hang.
  final _aiTypingGate = AiTypingGate();
  DateTime? _readAtOthers;
  DateTime _lastTypingPing = DateTime.fromMillisecondsSinceEpoch(0);
  int _lastItemCount = 0;
  bool _didInitialJump = false;
  int _unseenBelow = 0;

  /// Multi-select mode (long-press a message to enter): selected message ids.
  /// Empty set = normal mode; non-empty = selection mode with a contextual bar.
  final Set<int> _selected = {};
  bool get _selecting => _selected.isNotEmpty;

  void _toggleSelect(ChatMessage m) {
    setState(() {
      if (!_selected.remove(m.id)) _selected.add(m.id);
    });
  }

  void _clearSelection() => setState(_selected.clear);

  bool get _atBottom {
    if (!_scroll.hasClients) return true;
    final p = _scroll.position;
    return p.maxScrollExtent - p.pixels < 120;
  }

  void _jumpToBottom() {
    if (!_scroll.hasClients) return;
    _scroll.jumpTo(_scroll.position.maxScrollExtent);
  }

  void _animateToBottom() {
    if (!_scroll.hasClients) return;
    unawaited(
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      ),
    );
    if (_unseenBelow != 0) setState(() => _unseenBelow = 0);
  }

  void _onScroll() {
    if (_unseenBelow != 0 && _atBottom) {
      setState(() => _unseenBelow = 0);
    }
  }

  /// First load jumps to the newest; afterwards sticks to the bottom only if
  /// the user is already there, so we never interrupt reading history. When new
  /// messages arrive while the user is reading above, count them for the pill
  /// instead of yanking the viewport down.
  void _scheduleAutoScroll(int itemCount) {
    if (itemCount == 0) return;
    final grew = itemCount > _lastItemCount;
    final added = itemCount - _lastItemCount;
    final wasAtBottom = _atBottom;
    final firstContent = !_didInitialJump;
    _lastItemCount = itemCount;
    if (!firstContent && !grew) return;
    if (!firstContent && grew && !wasAtBottom) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _unseenBelow += added);
      });
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      if (firstContent) {
        _didInitialJump = true;
        _jumpToBottom();
      } else if (wasAtBottom) {
        _animateToBottom();
      }
    });
  }

  /// Held rather than read from `ref` in [dispose]: reading a provider once the
  /// widget is unmounted is unsafe, and the only reason we touch it there is to
  /// stop suppressing this thread's pushes.
  NotificationService? _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = ref.read(notificationServiceProvider);
    WidgetsBinding.instance.addObserver(this);
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_refresh()));
    // Liveness pulse while the screen is open: new messages, typing,
    // AI-generating, read receipts (no realtime socket on the backend).
    _poll = Timer.periodic(
      const Duration(seconds: 2),
      (_) => unawaited(_tick()),
    );
  }

  @override
  void didChangeMetrics() {
    // Keyboard opened/closed changes the viewport. Only follow the bottom if the
    // user was already there — never yank someone reading history down when the
    // keyboard opens.
    if (!_atBottom) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _animateToBottom());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Only suppress this thread's push while the chat is actually in front. If
    // the app goes to the background with the chat open, a new message here
    // should still notify.
    final notifications = ref.read(notificationServiceProvider);
    if (state == AppLifecycleState.resumed) {
      notifications.openThreadRemoteId = _remoteId;
    } else if (notifications.openThreadRemoteId == _remoteId) {
      notifications.openThreadRemoteId = null;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Stop suppressing this thread's pushes once the user leaves it — otherwise
    // the last-opened chat would stay muted for the rest of the session. Read
    // from the field, not from `ref`: by now the widget is unmounted.
    final notifications = _notifications;
    if (notifications != null &&
        notifications.openThreadRemoteId == _remoteId) {
      notifications.openThreadRemoteId = null;
    }
    _poll?.cancel();
    _input.dispose();
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final thread = await ref
        .read(chatRepositoryProvider)
        .watchThread(widget.id)
        .first;
    _remoteId = thread?.remoteId;
    ref.read(notificationServiceProvider).openThreadRemoteId = _remoteId;
    final repo = ref.read(chatRepositoryProvider);
    // Clearing the unread badge must ALWAYS happen when the thread is opened —
    // even for a local-only thread with no remoteId yet (otherwise the inbox
    // badge sticks forever). The server-side read receipt + message refresh
    // still depend on a remoteId.
    await repo.markRead(widget.id, _remoteId);
    if (_remoteId != null) {
      await repo.refreshMessages(widget.id, _remoteId!);
    }
  }

  int _lastRemoteMessageId() {
    final rows = ref.read(threadMessagesProvider(widget.id)).value;
    var max = 0;
    for (final m in rows ?? const <ChatMessage>[]) {
      final id = int.tryParse(m.remoteId ?? '') ?? 0;
      if (id > max) max = id;
    }
    return max;
  }

  Future<void> _tick() async {
    if (!mounted) return;
    // Re-read the remoteId every tick: a freshly-created thread starts with no
    // remoteId and gets one once it syncs. Without this the live pulse would
    // never start for a brand-new conversation (it'd stay frozen until the user
    // reopened the screen). Pull the latest thread + sync messages, then pulse.
    final thread =
        ref.read(threadByIdProvider(widget.id)).value ??
        await ref.read(chatRepositoryProvider).watchThread(widget.id).first;
    final remote = thread?.remoteId;
    if (remote != _remoteId) _remoteId = remote;
    if (remote == null) {
      // No server id yet — still pull any locally-arrived messages so the view
      // reflects them in real time.
      return;
    }
    final pulse = await ref
        .read(chatRepositoryProvider)
        .pulse(remote, lastRemoteId: _lastRemoteMessageId());
    if (pulse == null || !mounted) return;
    setState(() {
      _othersTyping = pulse.othersTyping;
      // Show the AI indicator only while the flag is fresh; if it stays stuck
      // (a reply that never lands), the gate hides it so it can't spin forever.
      _aiGenerating = _aiTypingGate.showFor(aiGenerating: pulse.aiGenerating);
      _readAtOthers = pulse.readAtOthers;
    });
    if (pulse.hasNew) {
      _aiTypingGate.reset();
      await _refresh();
    }
  }

  void _onTyping(String _) {
    final remote = _remoteId;
    if (remote == null) return;
    final now = DateTime.now();
    if (now.difference(_lastTypingPing).inMilliseconds < 2500) return;
    _lastTypingPing = now;
    unawaited(ref.read(chatRepositoryProvider).sendTyping(remote));
  }

  /// Resolve the server thread id, re-reading the thread if [_remoteId] wasn't
  /// captured yet (e.g. the conversation was just created and the first
  /// _refresh hadn't completed when the user hit send).
  Future<String?> _resolveRemoteId() async {
    if (_remoteId != null) return _remoteId;
    final thread = await ref
        .read(chatRepositoryProvider)
        .watchThread(widget.id)
        .first;
    return _remoteId = thread?.remoteId;
  }

  /// Two messages are on the same side (both mine or both the other party's)
  /// — drives Messenger-style bubble grouping.
  bool _sameSide(ChatMessage a, ChatMessage b) => _isMine(a) == _isMine(b);

  bool _dayChanges(ChatMessage a, ChatMessage b) {
    final da = DateTime(a.createdAt.year, a.createdAt.month, a.createdAt.day);
    final db = DateTime(b.createdAt.year, b.createdAt.month, b.createdAt.day);
    return da != db;
  }

  bool _isMine(ChatMessage m) {
    if (m.role == MessageRole.system) return false;
    final isSms =
        ref.read(threadByIdProvider(widget.id)).value?.sourceType ==
        ThreadSource.sms;
    if (isSms) {
      // Contractor's view of an SMS thread: the customer (user) is the other
      // party; the business (AI + contractor) is "mine".
      return m.role != MessageRole.user;
    }
    if (m.role == MessageRole.assistant) return false;
    if (m.senderUserId == null) {
      return m.role == MessageRole.contractor || m.role == MessageRole.user;
    }
    return m.senderUserId == ref.read(ownerUserIdProvider);
  }

  /// Long-press on an inbound message → "Turn into a job": parse the text and
  /// open the New Job sheet pre-filled. Tier 1 (Productivity) feature.
  Future<void> _turnIntoJob(ChatMessage m) async {
    final text = m.content.trim();
    if (text.isEmpty) return;
    if (gateReasonFor(ref, GateTier.tier1) != GateReason.unlocked) {
      // Locked: route to the paywall via the standard gate teaser.
      unawaited(context.push(AppRoutes.paywall.path));
      return;
    }
    AppSnackBar.show(context, context.l10n.jobParsing);
    final result = await ref.read(jobTextParserRepositoryProvider).parse(text);
    if (!mounted) return;
    result.fold(
      (parsed) {
        if (!parsed.hasContent) {
          AppSnackBar.show(
            context,
            context.l10n.jobParseNothing,
            isError: true,
          );
          return;
        }
        unawaited(NewJobSheet.show(context, initialParsed: parsed));
      },
      (f) =>
          AppSnackBar.show(context, f.localized(context.l10n), isError: true),
    );
  }

  /// Build the job from everything said in this conversation.
  ///
  /// Jason: "Maybe there is a way to add a button up top by 'turn Ai on and
  /// off' like 'Force Booking' or 'Force Appointment' or something that uses a
  /// combination of the existing messages to automatically schedule the job
  /// based on the info it has. I think a lot of contractors will interject
  /// with their own messages, specially in cases like this when they want the
  /// job to be scheduled on a specific day."
  ///
  /// What stopped him was the four-day lead time: he offered a sooner date,
  /// the assistant would not take it, and he ended up creating a job by hand —
  /// which spawned a second card and lost the customer's name. So this reads
  /// the whole thread rather than one message, links the job it makes back to
  /// this conversation, and skips the lead time entirely. The contractor has
  /// decided; there is nothing left to negotiate with.
  ///
  /// It opens the form rather than booking outright. Every field is already
  /// filled, so it is one tap either way — and silently booking off a parse is
  /// the same "jumping the gun" he asked us to stop doing in July.
  Future<void> _forceBooking() async {
    if (gateReasonFor(ref, GateTier.tier1) != GateReason.unlocked) {
      unawaited(context.push(AppRoutes.paywall.path));
      return;
    }

    final messages = ref.read(threadMessagesProvider(widget.id)).value ?? [];

    // Both sides of it. The customer says what they want; the contractor's own
    // replies are where the agreed day and price usually live, and they are
    // exactly what the assistant would not act on.
    final transcript = messages
        .where((m) => m.content.trim().isNotEmpty)
        .where((m) => !m.content.startsWith('SYSTEM EVENT'))
        .map((m) => '${_isMine(m) ? 'Me' : 'Customer'}: ${m.content.trim()}')
        .join('\n');

    if (transcript.trim().isEmpty) {
      AppSnackBar.show(
        context,
        context.l10n.threadForceBookNothing,
        isError: true,
      );
      return;
    }

    AppSnackBar.show(context, context.l10n.threadForceBookReading);
    final result = await ref
        .read(jobTextParserRepositoryProvider)
        .parse(transcript);
    if (!mounted) return;

    result.fold(
      (parsed) {
        if (!parsed.hasContent) {
          AppSnackBar.show(
            context,
            context.l10n.threadForceBookNothing,
            isError: true,
          );
          return;
        }
        unawaited(
          NewJobSheet.show(
            context,
            initialParsed: parsed,
            linkThreadId: widget.id,
            title: context.l10n.threadForceBookTitle,
          ),
        );
      },
      (f) =>
          AppSnackBar.show(context, f.localized(context.l10n), isError: true),
    );
  }

  /// Compose an "instant reply" with the contractor's next available days,
  /// drawn from their real availability, and drop it into the composer for
  /// review before sending. Tier 1 feature. The contractor adds the price.
  void _composeAvailabilityReply() {
    if (gateReasonFor(ref, GateTier.tier1) != GateReason.unlocked) {
      unawaited(context.push(AppRoutes.paywall.path));
      return;
    }
    final l10n = context.l10n;
    final avail =
        ref.read(availabilityProvider).value ?? Availability.defaults();
    // Walk forward from tomorrow, collecting the next few working days that
    // aren't on vacation, with their work window.
    final lines = <String>[];
    var day = DateTime.now().add(const Duration(days: 1));
    for (var i = 0; i < 14 && lines.length < 3; i++) {
      final weekday = day.weekday; // ISO 1..7
      final ymd =
          '${day.year.toString().padLeft(4, '0')}-'
          '${day.month.toString().padLeft(2, '0')}-'
          '${day.day.toString().padLeft(2, '0')}';
      final onVacation = avail.vacationDays.contains(ymd);
      final windows = avail.windowsForWeekday(weekday);
      if (avail.workDays.contains(weekday) &&
          !onVacation &&
          windows.isNotEmpty) {
        final w = windows.first;
        lines.add(
          '• ${Fmt.weekdayFull(day)} ${Fmt.dayMonth(day)}, '
          '${Fmt.clock(w.start)}–${Fmt.clock(w.end)}',
        );
      }
      day = day.add(const Duration(days: 1));
    }
    final reply = lines.isEmpty
        ? l10n.threadAssistNoSlots
        : '${l10n.threadAssistIntro}\n${lines.join('\n')}\n${l10n.threadAssistOutro}';
    _input.text = _input.text.trim().isEmpty
        ? reply
        : '${_input.text.trimRight()}\n$reply';
    // What just landed in the composer is a pitch written for the customer.
    // Leaving the private mode armed would route it to the assistant instead,
    // and the customer would keep waiting on the times they were offered.
    _disarmPrivate();
    AppSnackBar.success(context, l10n.threadAssistReady);
  }

  /// Bottom-sheet menu shown on long-press of an inbound message.
  Future<void> _showMessageMenu(ChatMessage m) async {
    final l10n = context.l10n;
    final hasText =
        m.content.trim().isNotEmpty && m.content.trim() != '[Image]';
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            if (hasText)
              ListTile(
                leading: const Icon(AppIcons.copy),
                title: Text(l10n.msgCopy),
                onTap: () {
                  Navigator.of(ctx).pop();
                  unawaited(Clipboard.setData(ClipboardData(text: m.content)));
                  AppSnackBar.success(context, l10n.msgCopied);
                },
              ),
            if (hasText)
              ListTile(
                leading: const Icon(AppIcons.reply),
                title: Text(l10n.msgReply),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _startReply(m);
                },
              ),
            if (hasText)
              ListTile(
                leading: const Icon(AppIcons.forward),
                title: Text(l10n.msgForward),
                onTap: () {
                  Navigator.of(ctx).pop();
                  unawaited(_forwardMessage(m));
                },
              ),
            ListTile(
              leading: const Icon(AppIcons.job),
              title: Text(l10n.jobConvertFromMessage),
              onTap: () {
                Navigator.of(ctx).pop();
                unawaited(_turnIntoJob(m));
              },
            ),
            ListTile(
              leading: const Icon(AppIcons.copy),
              title: Text(l10n.msgSelectMode),
              onTap: () {
                Navigator.of(ctx).pop();
                _toggleSelect(m); // enter selection mode with this one selected
              },
            ),
            ListTile(
              leading: Icon(AppIcons.trash, color: context.colors.error),
              title: Text(
                l10n.msgDelete,
                style: TextStyle(color: context.colors.error),
              ),
              onTap: () {
                Navigator.of(ctx).pop();
                unawaited(_deleteMessage(m));
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Quote the message in the composer (WhatsApp-style reply prefix).
  void _startReply(ChatMessage m) {
    final quoted = m.content.trim().split('\n').first;
    final prefix = '> $quoted\n';
    final existing = _input.text;
    _input.text = existing.startsWith('> ') ? prefix : '$prefix$existing';
    _input.selection = TextSelection.collapsed(offset: _input.text.length);
    setState(() {});
  }

  /// Forward: pick another conversation and send the message's text there.
  Future<void> _forwardMessage(ChatMessage m) async {
    final threads = await ref.read(chatRepositoryProvider).allThreadsOnce();
    if (!mounted || threads.isEmpty) return;
    final target = await showModalBottomSheet<ChatThread>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(Sp.s16),
              child: TitleText.s(context.l10n.msgForwardPick),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final t in threads)
                    if (t.id != widget.id)
                      ListTile(
                        leading: AvatarTile(
                          label: t.sourceNumber ?? '•',
                        ),
                        title: Text(
                          t.sourceNumber ?? context.l10n.threadFallbackName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () => Navigator.of(ctx).pop(t),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (target == null || !mounted) return;
    final remote = target.remoteId;
    if (remote == null) return;
    await ref
        .read(chatRepositoryProvider)
        .sendMessage(target.id, remote, m.content);
    if (mounted) AppSnackBar.success(context, context.l10n.msgForwarded);
  }

  /// Delete a single message (with confirmation).
  Future<void> _deleteMessage(ChatMessage m) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l10n.msgDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              l10n.msgDelete,
              style: TextStyle(color: context.colors.error),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await ref
        .read(chatRepositoryProvider)
        .deleteMessage(m.id, _remoteId, m.remoteId);
    if (mounted) AppSnackBar.success(context, l10n.msgDeleted);
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    _input.clear();
    await _sendText(text);
  }

  /// Whether the NEXT line goes to the assistant instead of the customer.
  ///
  /// Jason: "a way I could communicate with the AI so the customer couldn't
  /// see... like my personal secretary having a private conversation."
  ///
  /// One line, then it lapses. It used to stay armed for the rest of the
  /// screen visit, so a single briefing quietly swallowed every reply typed
  /// after it and the customer waited on a message that was never sent.
  bool _privateToAssistant = false;

  /// Send a plain-text message (used by the composer and the quick-greeting
  /// chips on an empty conversation).
  ///
  /// [private] defaults to the composer's armed state; the greeting chips pass
  /// false, because a greeting is addressed to the customer no matter what the
  /// composer happens to be set to.
  Future<void> _sendText(String text, {bool? private}) async {
    final t = text.trim();
    if (t.isEmpty) return;
    final remote = await _resolveRemoteId();
    if (remote == null || !mounted) return;
    final internal = private ?? _privateToAssistant;
    _disarmPrivate();
    final repo = ref.read(chatRepositoryProvider);
    final thread = await repo.watchThread(widget.id).first;
    // A reply typed by hand on a text the customer answered pauses the AI on
    // the server, and the switch turned to "Turn AI On" a few seconds later
    // without a word: Jason tapped it to turn the AI off and turned it on
    // (Kaley, 30-oct). Say what happened when it happens.
    final customerWrote =
        (ref.read(threadMessagesProvider(widget.id)).value ??
                const <ChatMessage>[])
            .any((m) => m.role == MessageRole.user);
    final pausesTheAi =
        !internal &&
        thread?.sourceType == ThreadSource.sms &&
        thread?.isAiActive == true &&
        customerWrote;
    final sent = await repo.sendMessage(
      widget.id,
      remote,
      t,
      internal: internal,
    );
    if (pausesTheAi && sent is Success) {
      await repo.markAiPausedByReply(widget.id);
      if (mounted) {
        AppSnackBar.show(context, context.l10n.threadAiPausedByReply);
      }
    }
    unawaited(_refresh());
  }

  /// Back to texting the customer. Called after every send, and before any
  /// flow that drafts customer-facing words into the composer.
  void _disarmPrivate() {
    if (!_privateToAssistant) return;
    setState(() => _privateToAssistant = false);
  }

  /// Pick photos and send them (with any typed caption) as a message.
  Future<void> _attachImages() async {
    final remote = await _resolveRemoteId();
    if (remote == null) return;
    // Re-encode every picked photo to a compressed JPEG before upload. Two
    // reasons: (1) phone cameras often save HEIC, which the backend rejects
    // (only JPG/PNG/GIF/WebP) — sending it raw was the "request failed" bug;
    // (2) a raw camera photo is 4–12 MB, which is slow to upload and heavy on
    // the server. maxWidth/maxHeight 1280 + quality 70 yields a sharp ~150–300
    // KB JPEG, plenty for a chat photo of a job. (The backend also re-sizes,
    // but compressing on-device keeps the upload fast and light.)
    final picked = await ImagePicker().pickMultiImage(
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 70,
    );
    if (picked.isEmpty || !mounted) return;
    final caption = _input.text.trim();
    _input.clear();
    // The caption rides in the composer, so it inherits the composer's
    // destination. Without this the photo AND a caption typed under a closed
    // lock went to the customer — the lock lying in the direction it exists to
    // prevent.
    final internal = _privateToAssistant;
    _disarmPrivate();
    final result = await ref
        .read(chatRepositoryProvider)
        .sendMessageWithImages(
          widget.id,
          remote,
          caption,
          picked.map((x) => x.path).toList(),
          internal: internal,
        );
    if (!mounted) return;
    if (result case Fail(:final failure)) {
      AppSnackBar.show(context, failure.localized(context.l10n), isError: true);
    }
    unawaited(_refresh());
  }

  /// Accept an AI-proposed time by replying affirmatively in the thread — the
  /// AI books it and lands an appointment_confirmed action card.
  Future<void> _acceptProposedTime(ChatAction action) async {
    if (_remoteId == null) return;
    final t = action.proposedTime;
    final msg = t == null
        ? context.l10n.threadAcceptTimeGeneric
        : context.l10n.threadAcceptTimeAt(Fmt.dayMonthTime(t));
    await ref
        .read(chatRepositoryProvider)
        .sendMessage(widget.id, _remoteId!, msg);
    unawaited(_refresh());
  }

  Future<void> _toggleAi(
    BuildContext context,
    WidgetRef ref,
    ChatThread thread,
  ) async {
    final result = await ref
        .read(chatRepositoryProvider)
        .setAiActive(widget.id, active: !thread.isAiActive);
    if (!context.mounted) return;
    if (result case Fail(:final failure)) {
      AppSnackBar.show(context, failure.localized(context.l10n), isError: true);
    }
  }

  /// Copy the selected messages' text to the clipboard (joined by newlines),
  /// then leave selection mode.
  Future<void> _copySelected() async {
    final rows = ref.read(threadMessagesProvider(widget.id)).value ?? const [];
    final text = rows
        .where((m) => _selected.contains(m.id))
        .map((m) => m.content)
        .where((c) => c.trim().isNotEmpty && c.trim() != '[Image]')
        .join('\n');
    if (text.isNotEmpty) {
      await Clipboard.setData(ClipboardData(text: text));
    }
    if (mounted) {
      AppSnackBar.success(context, context.l10n.msgCopied);
      _clearSelection();
    }
  }

  /// Delete the selected messages in bulk (with confirmation), then leave
  /// selection mode.
  Future<void> _deleteSelected() async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l10n.msgDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              l10n.msgDelete,
              style: TextStyle(color: context.colors.error),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final rows = ref.read(threadMessagesProvider(widget.id)).value ?? const [];
    final toDelete = rows.where((m) => _selected.contains(m.id)).toList();
    await ref
        .read(chatRepositoryProvider)
        .deleteMessagesBulk(toDelete, _remoteId);
    if (mounted) {
      AppSnackBar.success(context, l10n.msgDeleted);
      _clearSelection();
    }
  }

  /// Every image URL shared in this conversation, oldest→newest (WhatsApp's
  /// "Media" view). Reads each message's attachmentsJson.
  List<String> _galleryUrls() {
    final rows = ref.read(threadMessagesProvider(widget.id)).value ?? const [];
    final urls = <String>[];
    for (final m in rows) {
      final json = m.attachmentsJson;
      if (json == null || json.isEmpty) continue;
      try {
        final raw = jsonDecode(json);
        if (raw is! List) continue;
        for (final a in raw) {
          if (a is Map && a['url'] is String) urls.add(a['url'] as String);
        }
      } on Object {
        // Skip malformed attachment json.
      }
    }
    return urls;
  }

  /// Show all photos in the chat as a grid; tap one for full-screen + zoom.
  Future<void> _showPhotoGallery() async {
    final urls = _galleryUrls();
    final l10n = context.l10n;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (ctx, scrollCtrl) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(Sp.s16),
              child: Row(
                children: [
                  const Icon(AppIcons.image),
                  const SizedBox(width: Sp.s8),
                  TitleText.s(l10n.chatPhotos),
                ],
              ),
            ),
            if (urls.isEmpty)
              Expanded(
                child: Center(
                  child: BodyText.m(l10n.chatNoPhotos, muted: true),
                ),
              )
            else
              Expanded(
                child: GridView.builder(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.symmetric(horizontal: Sp.s12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: Sp.s4,
                    mainAxisSpacing: Sp.s4,
                  ),
                  itemCount: urls.length,
                  itemBuilder: (_, i) => GestureDetector(
                    onTap: () => PhotoViewer.show(
                      context,
                      [for (final u in urls) NetworkImage(u)],
                      initialIndex: i,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(Rd.small),
                      child: Image.network(
                        urls[i],
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => ColoredBox(
                          color: context.colors.surfaceContainerHighest,
                          child: const Icon(AppIcons.image),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _openClientInfo(ChatThread thread) =>
      unawaited(ClientJobSheet.show(context, thread));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final thread = ref.watch(threadByIdProvider(widget.id)).value;
    final messages = ref.watch(threadMessagesProvider(widget.id));
    final customer = thread?.customerId == null
        ? null
        : ref.watch(customerByIdProvider(thread!.customerId!)).value;
    final isAiChat =
        (thread?.isAiActive ?? false) && thread?.sourceNumber == null;
    final title = customer != null
        ? [customer.firstName, customer.lastName ?? ''].join(' ').trim()
        : (thread?.sourceNumber ??
              (isAiChat ? l10n.threadAssistant : l10n.threadFallbackName));

    return Scaffold(
      // Contextual selection bar: when one or more messages are selected, the
      // app bar becomes a "N selected" bar with copy + delete + close
      // (standard messenger multi-select). The body below is unchanged.
      appBar: _selecting
          ? AppBar(
              leading: IconButton(
                icon: const Icon(AppIcons.close),
                onPressed: _clearSelection,
              ),
              title: Text(l10n.msgSelectedCount(_selected.length)),
              actions: [
                IconButton(
                  tooltip: l10n.msgCopy,
                  icon: const Icon(AppIcons.copy),
                  onPressed: () => unawaited(_copySelected()),
                ),
                IconButton(
                  tooltip: l10n.msgDelete,
                  icon: Icon(AppIcons.trash, color: context.colors.error),
                  onPressed: () => unawaited(_deleteSelected()),
                ),
              ],
            )
          : AppBar(
              titleSpacing: 0,
              // Tapping the client identity opens their info: the CRM record
              // when linked, else a quick sheet with their number to call/copy
              // (Jason: "I can't contact them to follow up").
              title: InkWell(
                onTap: thread == null ? null : () => _openClientInfo(thread),
                borderRadius: BorderRadius.circular(Rd.medium),
                child: Row(
                  children: [
                    AvatarTile(label: title, size: 32),
                    const SizedBox(width: Sp.s10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TitleText.s(title, maxLines: 1),
                          // AI status line only on AI-capable chats (never on a DM).
                          if ((thread?.isAiActive ?? false) &&
                              !(thread?.isDirect ?? false))
                            LabelText.s(
                              l10n.threadAiAnswering,
                              color: context.portal.accent,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                // Photo gallery: all images shared in this conversation (WhatsApp's
                // "Media" view). Opens a grid; tap any photo for full-screen + zoom.
                IconButton(
                  tooltip: l10n.chatPhotos,
                  onPressed: () => unawaited(_showPhotoGallery()),
                  icon: const Icon(AppIcons.image),
                ),
                // The AI take-over toggle, on AI chats only - a DM between two
                // people has no AI to pause. It was a bare icon, so whether it
                // meant "the AI is on" or "tap to turn it on" was a coin flip.
                // The label says which, and the pill says the state.
                if (thread != null &&
                    !thread.isDirect &&
                    ref.watch(assistantAvailableProvider))
                  Padding(
                    padding: const EdgeInsets.only(right: Sp.s6),
                    child: AiToggle(
                      active: thread.isAiActive,
                      onTap: () => unawaited(_toggleAi(context, ref, thread)),
                    ),
                  ),
              ],
            ),
      body: Column(
        children: [
          // Force Booking, right under the header where Jason asked for it
          // ("a button up top by turn Ai on and off").
          //
          // It started as a third pill in the app bar and overflowed a 390pt
          // phone by ten pixels — yellow stripes across the top of a real
          // conversation. A full-width bar has room for the name he gave it
          // AND a line saying what it does, which a cramped pill never did.
          //
          // Shown only while this conversation has produced no booking. Both
          // halves of that matter: an SMS thread the assistant booked carries
          // its appointment as a snapshot with no local job at all, so
          // checking pinnedJobId alone would have offered to force a second
          // booking onto a conversation that already had one.
          if (thread != null &&
              !thread.isDirect &&
              ref.watch(assistantAvailableProvider) &&
              thread.pinnedJobId == null &&
              thread.apptServiceTitle == null)
            ForceBookButton(onTap: () => unawaited(_forceBooking())),
          if (thread != null &&
              (thread.pinnedJobId != null || thread.apptServiceTitle != null))
            _PinnedContext(thread: thread),
          Expanded(
            child: messages.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => Center(child: BodyText.m(l10n.threadEmpty)),
              data: (rows) {
                final showTyping = _othersTyping || _aiGenerating;
                if (rows.isEmpty && !showTyping) {
                  // Elegant empty state: a warm welcome card + quick greetings
                  // so a fresh conversation never opens cold.
                  return _WelcomeState(
                    peerName: thread?.sourceNumber ?? l10n.threadFallbackName,
                    // A greeting is addressed to the person on the other end,
                    // whatever the composer is set to.
                    onGreet: (text) =>
                        unawaited(_sendText(text, private: false)),
                  );
                }
                // Build a flat list interleaving day separators between
                // messages from different calendar days.
                final items = <Widget>[];
                DateTime? lastDay;
                for (var i = 0; i < rows.length; i++) {
                  final m = rows[i];
                  // Internal system/context messages (e.g. "SYSTEM EVENT:
                  // CONTEXT SYNC", "METADATA: …") are plumbing for the AI, never
                  // meant for the human reading the chat — skip them entirely.
                  final body = m.content.trimLeft();
                  if (m.role == MessageRole.system ||
                      body.startsWith('SYSTEM EVENT') ||
                      body.startsWith('METADATA:')) {
                    continue;
                  }
                  final d = m.createdAt;
                  final day = DateTime(d.year, d.month, d.day);
                  if (lastDay == null || day != lastDay) {
                    items.add(_DaySeparator(d));
                    lastDay = day;
                  }
                  // Messenger-style grouping: the peer's avatar shows only on the
                  // LAST message of a consecutive run from the same side, and
                  // consecutive bubbles tuck their shared corner.
                  final next = i + 1 < rows.length ? rows[i + 1] : null;
                  final sameAsNext =
                      next != null &&
                      _sameSide(m, next) &&
                      !_dayChanges(m, next);
                  final bubble = MessageBubble(
                    message: m,
                    readAtOthers: _readAtOthers,
                    peerName: thread?.sourceNumber,
                    groupedWithNext: sameAsNext,
                    isSmsThread: thread?.sourceType == ThreadSource.sms,
                  );
                  final isSelected = _selected.contains(m.id);
                  // Tap toggles selection while in select mode; long-press
                  // opens the message menu (copy/reply/forward/delete/select)
                  // or enters select mode. Selected bubbles get a tinted
                  // highlight band so the selection is obvious.
                  items.add(
                    GestureDetector(
                      onTap: _selecting ? () => _toggleSelect(m) : null,
                      onLongPress: () {
                        if (_selecting) {
                          _toggleSelect(m);
                        } else {
                          unawaited(_showMessageMenu(m));
                        }
                      },
                      child: ColoredBox(
                        color: isSelected
                            ? context.portal.accent.withValues(alpha: 0.18)
                            : Colors.transparent,
                        child: bubble,
                      ),
                    ),
                  );
                  // Inline AI action card under the message that carries it.
                  final action = ChatAction.parse(m.aiActionJson);
                  if (!action.isNone) {
                    items.add(
                      ChatActionCard(
                        action: action,
                        onAddPhotos: () => unawaited(
                          context.push(AppRoutes.estimateNew.path),
                        ),
                        onAccept: () => _acceptProposedTime(action),
                      ),
                    );
                  }
                }
                if (showTyping) items.add(TypingBubble(isAi: _aiGenerating));
                _scheduleAutoScroll(items.length);
                return Stack(
                  children: [
                    ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(
                        Sp.s16,
                        Sp.s8,
                        Sp.s16,
                        Sp.s8,
                      ),
                      // Elastic bounce on both platforms + always scrollable even
                      // when the thread is short, so the history feels fluid.
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      itemCount: items.length,
                      itemBuilder: (_, i) => items[i],
                    ),
                    if (_unseenBelow > 0)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: Sp.s12,
                        child: Center(
                          child: _NewMessagesPill(
                            count: _unseenBelow,
                            onTap: _animateToBottom,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          _InputBar(
            controller: _input,
            onSend: _send,
            privateToAssistant: _privateToAssistant,
            onTogglePrivate:
                thread?.sourceType == ThreadSource.sms &&
                    ref.watch(assistantAvailableProvider)
                ? () => setState(
                    () => _privateToAssistant = !_privateToAssistant,
                  )
                : null,
            onChanged: _onTyping,
            onAttach: _attachImages,
            onAssist: _composeAvailabilityReply,
          ),
        ],
      ),
    );
  }
}

/// The pinned job/service context banner above the conversation: what this
/// thread is about — service, scheduled time, price, address — with one-tap
/// navigation to the job and to maps.
///
/// The AI on/off control in the chat's app bar.
///
/// Jason: 'put "Turn AI On" and "Turn AI Off" text to the right of the AI icon
/// so it's clear that's how to turn AI response on and off. I have lots of ppl
/// complaining about how to stop the AI from taking over conversations.' So the
/// label is the ACTION, not the state - a bare icon left people guessing which
/// it meant.
class AiToggle extends StatelessWidget {
  const AiToggle({required this.active, required this.onTap, super.key});
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = active
        ? context.portal.accent
        : context.colors.onSurface.withValues(alpha: 0.7);
    return Tooltip(
      message: active ? l10n.threadTakeOver : l10n.threadLetAi,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Rd.pill),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Sp.s8,
            vertical: Sp.s4,
          ),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(Rd.pill),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                active ? AppIcons.sparkleFill : AppIcons.user,
                size: 15,
                color: color,
              ),
              const SizedBox(width: Sp.s4),
              Text(
                active ? l10n.threadAiOff : l10n.threadAiOn,
                style: context.textStyles.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The Force Booking bar, under the conversation header.
///
/// Wide enough to carry both the name Jason gave it and a line saying what it
/// does. The AI toggle beside it in the header learned that lesson the hard
/// way — he asked for its label because "I have lots of ppl complaining about
/// how to stop the AI from taking over conversations" — and an unexplained
/// button that books a job is a worse thing to guess at than one that pauses a
/// bot.
class ForceBookButton extends StatelessWidget {
  const ForceBookButton({required this.onTap, super.key});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final accent = context.portal.accent;

    return Material(
      color: Color.alphaBlend(
        accent.withValues(alpha: 0.08),
        c.surfaceContainerLow,
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Sp.s16,
            vertical: Sp.s10,
          ),
          child: Row(
            children: [
              Icon(AppIcons.calendarCheck, size: 18, color: accent),
              const SizedBox(width: Sp.s10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LabelText.m(l10n.threadForceBook, color: accent),
                    BodyText.s(l10n.threadForceBookTip, muted: true),
                  ],
                ),
              ),
              Icon(
                AppIcons.chevronRight,
                size: 16,
                color: c.onSurface.withValues(alpha: 0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Works two ways, mirroring the inbox card: when the thread has a local Job
/// (pinnedJobId) it reads that; for SMS threads with only an appointment
/// snapshot (service/price/time/address on the thread, no local Job) it reads
/// the thread's own columns so the banner + map still show (Jason's #1 ask).
/// One job/appointment shown in the pinned-context carousel: a Job row when it
/// exists locally, otherwise the thread's appointment snapshot.
class _PinnedJob {
  const _PinnedJob({
    required this.serviceTitle,
    this.price,
    this.scheduledAt,
    this.address,
    this.jobId,
    this.isClosed = false,
  });
  final String serviceTitle;
  final String? price;
  final DateTime? scheduledAt;
  final String? address;
  final int? jobId;

  /// A past/finished appointment (completed/cancelled). Shown dimmed + "Done"
  /// in the carousel so history is visible but clearly not upcoming.
  final bool isClosed;
}

/// Pinned context above the conversation. When the customer has more than one
/// active job, it becomes an elastic horizontal carousel (swipe + dots) so the
/// contractor can flip between jobs, each with its own mini-map. A single job
/// renders as one page with no dots (identical to before).
class _PinnedContext extends ConsumerStatefulWidget {
  const _PinnedContext({required this.thread});
  final ChatThread thread;

  @override
  ConsumerState<_PinnedContext> createState() => _PinnedContextState();
}

class _PinnedContextState extends ConsumerState<_PinnedContext>
    with WidgetsBindingObserver {
  // viewportFraction < 1 leaves the next card peeking in from the right, so it's
  // obvious there's more than one job to swipe through.
  final _page = PageController(viewportFraction: 0.92);
  int _index = 0;
  bool _userMinimized = false;

  void _expand() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _userMinimized = false);
  }

  void _maybeMinimize(DragEndDetails d) {
    if ((d.primaryVelocity ?? 0) < -250) {
      setState(() => _userMinimized = true);
    }
  }

  @override
  void initState() {
    super.initState();
    // Observe metric changes so the banner rebuilds when the keyboard
    // opens/closes (the Scaffold eats MediaQuery's inset, so we watch the raw
    // view via didChangeMetrics instead).
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeMetrics() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(_PinnedContext oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If the appointment list changed (backend reorder / a middle one removed)
    // while the chat is open, the current page index may now point at a
    // different appointment. Reset to the first card to stay consistent.
    if (oldWidget.thread.apptListJson != widget.thread.apptListJson) {
      _index = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _page.hasClients) _page.jumpToPage(0);
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final thread = widget.thread;

    // Source of the cards, in priority order (cloud is the source of truth):
    //  1. apptListJson — the backend's full list of the customer's active
    //     appointments (only present when there's MORE than one).
    //  2. the single appointment snapshot (appt* fields) / linked local Job.
    // Manual jobs for the same customer are merged in after either path, and
    // every appointment card resolves its synced local Job so tapping opens
    // the full editable job page.
    final jobs = <_PinnedJob>[];
    final localJobs = ref.watch(allJobsProvider).value ?? const <Job>[];
    Job? localByAppt(String? apptId) {
      if (apptId == null) return null;
      for (final j in localJobs) {
        if (j.appointmentRemoteId == apptId) return j;
      }
      return null;
    }

    final listJson = thread.apptListJson;
    if (listJson != null && listJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(listJson);
        if (decoded is List) {
          for (final raw in decoded) {
            if (raw is! Map) continue;
            final a = raw.cast<String, dynamic>();
            jobs.add(
              _PinnedJob(
                serviceTitle: (a['service_type'] as String?) ?? 'Service',
                price: a['price_range'] as String?,
                scheduledAt: DateTime.tryParse(
                  '${a['scheduled_at'] ?? ''}',
                )?.toLocal(),
                address: a['address'] as String?,
                isClosed: a['is_closed'] == true,
                jobId: localByAppt('${a['id']}')?.id,
              ),
            );
          }
        }
      } on Object {
        // Bad JSON → fall through to the single-appointment path below.
      }
    }

    if (jobs.isEmpty) {
      final job =
          (thread.pinnedJobId == null
              ? null
              : ref.watch(jobByIdProvider(thread.pinnedJobId!)).value) ??
          localByAppt(thread.apptRemoteId);
      final serviceTitle = job?.serviceTitle ?? thread.apptServiceTitle;
      if (serviceTitle != null) {
        jobs.add(
          _PinnedJob(
            serviceTitle: serviceTitle,
            price: job != null
                ? Fmt.priceRange(job.priceMin, job.priceMax)
                : thread.apptPriceRange,
            scheduledAt: job?.scheduledAt ?? thread.appointmentAt,
            address: job?.address ?? thread.apptAddress,
            jobId: job?.id ?? thread.pinnedJobId,
          ),
        );
      }
    }

    // Manual jobs for this same customer ride along with the booked
    // appointments, so the chat shows the customer's whole workload.
    if (thread.customerId != null) {
      final covered = jobs.map((j) => j.jobId).whereType<int>().toSet();
      for (final j in localJobs) {
        if (j.customerId != thread.customerId || covered.contains(j.id)) {
          continue;
        }
        if (j.status == JobStatus.completed ||
            j.status == JobStatus.cancelled) {
          continue;
        }
        jobs.add(
          _PinnedJob(
            serviceTitle: j.serviceTitle,
            price: Fmt.priceRange(j.priceMin, j.priceMax),
            scheduledAt: j.scheduledAt,
            address: j.address,
            jobId: j.id,
          ),
        );
      }
    }

    if (jobs.isEmpty) return const SizedBox.shrink();

    // Active soonest first, closed last — same order the backend list uses.
    jobs.sort((a, b) {
      if (a.isClosed != b.isClosed) return a.isClosed ? 1 : -1;
      final at = a.scheduledAt;
      final bt = b.scheduledAt;
      if (at == null && bt == null) return 0;
      if (at == null) return 1;
      if (bt == null) return -1;
      return at.compareTo(bt);
    });

    final portal = context.portal;

    // Collapse to a single line while the keyboard is up or after the user
    // swipes the banner up; tapping the bar brings it back. Always all or
    // nothing — content is never partially cut.
    //
    // IMPORTANT: read the keyboard inset from the raw View, not MediaQuery —
    // the Scaffold's resizeToAvoidBottomInset already consumes MediaQuery's
    // viewInsets, so it always reads 0 for widgets inside the body (which is
    // why the banner didn't change when the keyboard opened).
    final view = View.of(context);
    final keyboardPx = view.viewInsets.bottom / view.devicePixelRatio;
    final collapsed = keyboardPx > 100 || _userMinimized;

    // Single job: render the page directly — no PageView, no dots (identical to
    // the pre-carousel behavior, and one fewer widget layer).
    if (jobs.length == 1) {
      if (collapsed) {
        return Material(
          color: portal.accentSoft,
          child: _CollapsedBar(jobs: jobs, index: 0, onTap: _expand),
        );
      }
      return Material(
        color: portal.accentSoft,
        child: GestureDetector(
          onVerticalDragEnd: _maybeMinimize,
          child: _PinnedJobPage(job: jobs.first),
        ),
      );
    }

    // Keep _index and the controller in range if the job list shrank (a job got
    // completed/cancelled while open).
    if (_index >= jobs.length) {
      _index = jobs.length - 1;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _page.hasClients) _page.jumpToPage(_index);
      });
    }

    // Multi-job collapsed: single-line bar while the keyboard is open.
    if (collapsed) {
      return Material(
        color: portal.accentSoft,
        child: _CollapsedBar(jobs: jobs, index: _index, onTap: _expand),
      );
    }

    final atEnd = _index >= jobs.length - 1;
    return Material(
      color: portal.accentSoft,
      child: GestureDetector(
        onVerticalDragEnd: _maybeMinimize,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Prominent header: a "N jobs" pill + a "swipe ›" hint so it's
            // unmistakable there are multiple jobs and they can be swiped.
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.s12, Sp.s10, Sp.s12, Sp.s2),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Sp.s10,
                      vertical: Sp.s4,
                    ),
                    decoration: BoxDecoration(
                      color: portal.accentStrong.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(Rd.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          AppIcons.job,
                          size: 14,
                          color: portal.accentStrong,
                        ),
                        const SizedBox(width: Sp.s6),
                        LabelText.s(
                          context.l10n.threadJobsCount(_index + 1, jobs.length),
                          color: portal.accentStrong,
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  // Disappears once you reach the last card.
                  AnimatedOpacity(
                    opacity: atEnd ? 0 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        LabelText.s(
                          context.l10n.threadSwipeJobs,
                          color: portal.accentStrong,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: Sp.s6),
                  InkWell(
                    onTap: () => setState(() => _userMinimized = true),
                    borderRadius: BorderRadius.circular(Rd.pill),
                    child: Padding(
                      padding: const EdgeInsets.all(Sp.s4),
                      child: Icon(
                        Icons.keyboard_arrow_up,
                        size: 18,
                        color: portal.accentStrong,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // viewportFraction < 1 makes the NEXT card peek in from the right —
            // the clearest possible "there's more, swipe me" affordance. Height =
            // map(150, MapPreview is a rigid 150px box, skipped when no card has
            // an address) + the info block (title + price + date). The info block
            // needs ~92px and grows with the text scale so price/date are NEVER
            // cut off (the "content cortado" bug).
            SizedBox(
              height:
                  (jobs.any((j) => (j.address ?? '').isNotEmpty) ? 150 : 0) +
                  (92 * MediaQuery.textScalerOf(context).scale(1)).clamp(
                    92,
                    150,
                  ),
              child: PageView.builder(
                controller: _page,
                physics: const BouncingScrollPhysics(),
                onPageChanged: (i) => setState(() => _index = i),
                itemCount: jobs.length,
                itemBuilder: (_, i) => Padding(
                  padding: EdgeInsets.only(
                    right: i == jobs.length - 1 ? 0 : Sp.s8,
                  ),
                  child: _PinnedJobPage(job: jobs[i], bounded: true),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: Sp.s10, top: Sp.s4),
              child: _CarouselDots(count: jobs.length, index: _index),
            ),
          ],
        ),
      ),
    );
  }
}

/// The single-line collapsed banner: service · date · "1/2", tap to expand.
/// Used when the keyboard is open or the user minimized the carousel, so the
/// conversation keeps almost the full screen.
class _CollapsedBar extends StatelessWidget {
  const _CollapsedBar({
    required this.jobs,
    required this.index,
    required this.onTap,
  });
  final List<_PinnedJob> jobs;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    final job = jobs[index.clamp(0, jobs.length - 1)];
    final bits = <String>[
      job.serviceTitle,
      ?(job.scheduledAt == null ? null : Fmt.dayMonthTime(job.scheduledAt!)),
    ].join(' · ');

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Sp.s14, Sp.s8, Sp.s12, Sp.s8),
        child: Row(
          children: [
            Icon(AppIcons.job, size: 16, color: portal.accentStrong),
            const SizedBox(width: Sp.s8),
            Expanded(
              child: Text(
                bits,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.bodyMedium?.copyWith(
                  color: portal.accentStrong,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (jobs.length > 1) ...[
              const SizedBox(width: Sp.s8),
              LabelText.s(
                '${index + 1}/${jobs.length}',
                color: portal.accentStrong,
              ),
            ],
            const SizedBox(width: Sp.s4),
            Icon(
              Icons.keyboard_arrow_down,
              size: 18,
              color: portal.accentStrong,
            ),
          ],
        ),
      ),
    );
  }
}

/// One page of the pinned-context carousel: mini-map + service/schedule/price.
class _PinnedJobPage extends StatelessWidget {
  const _PinnedJobPage({required this.job, this.bounded = false});
  final _PinnedJob job;

  /// True when this page lives inside the fixed-height carousel PageView — then
  /// the info row is Flexible so big text never overflows. False for the single
  /// appointment case, where the layout is identical to the original design.
  final bool bounded;

  /// Show THIS card's appointment details in a sheet (for SMS bookings with no
  /// local Job page). Each carousel card opens its own data.
  void _showJobSheet(BuildContext context) {
    final l10n = context.l10n;
    final addr = job.address;
    final rows = <(IconData, String, String)>[
      (AppIcons.job, l10n.jobService, job.serviceTitle),
      if (job.scheduledAt != null)
        (
          AppIcons.schedule,
          l10n.jobCardStartTime,
          Fmt.dayMonthTime(job.scheduledAt!),
        ),
      if (job.price != null && job.price!.isNotEmpty)
        (AppIcons.price, l10n.jobCardEstimatedPrice, job.price!),
      if (addr != null && addr.isNotEmpty)
        (AppIcons.mapPin, l10n.jobAddress, addr),
    ];

    unawaited(
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (sheetCtx) {
          final portal = sheetCtx.portal;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Sp.s20, 0, Sp.s20, Sp.s24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        job.isClosed
                            ? AppIcons.markDone
                            : AppIcons.calendarCheck,
                        color: portal.accentStrong,
                        size: 22,
                      ),
                      const SizedBox(width: Sp.s10),
                      Expanded(child: TitleText.m(job.serviceTitle)),
                    ],
                  ),
                  const SizedBox(height: Sp.s16),
                  for (final (icon, label, value) in rows) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(icon, size: 18, color: portal.accentStrong),
                        const SizedBox(width: Sp.s10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LabelText.s(
                                label,
                                color: sheetCtx.colors.onSurface.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                              const SizedBox(height: 1),
                              BodyText.m(value),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Sp.s14),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    final meta = <String>[
      ?(job.scheduledAt == null ? null : Fmt.dayMonthTime(job.scheduledAt!)),
      ?job.price,
    ].join(' · ');
    final addr = job.address;
    final hasAddress = addr != null && addr.isNotEmpty;
    final jobId = job.jobId;

    final infoRow = InkWell(
      // With a local Job → open its full page. SMS appointments have no local
      // Job, so show THIS card's details in a sheet (each card → its own data),
      // instead of routing to /schedule/:id which renders blank for contractors.
      onTap: jobId != null
          ? () => unawaited(context.push('/job/$jobId'))
          : () => _showJobSheet(context),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s12, Sp.s12, Sp.s12),
        child: Row(
          children: [
            Icon(AppIcons.job, size: 18, color: portal.accentStrong),
            const SizedBox(width: Sp.s10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: TitleText.s(job.serviceTitle, maxLines: 1),
                      ),
                      if (job.isClosed) ...[
                        const SizedBox(width: Sp.s6),
                        _DoneBadge(),
                      ],
                    ],
                  ),
                  if (meta.isNotEmpty) ...[
                    const SizedBox(height: Sp.s2),
                    BodyText.s(meta, muted: true, maxLines: 1),
                  ],
                ],
              ),
            ),
            const SizedBox(width: Sp.s8),
            if (jobId != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LabelText.s(
                    context.l10n.threadViewJob,
                    color: portal.accentStrong,
                  ),
                  Icon(
                    AppIcons.chevronRight,
                    size: 16,
                    color: portal.accentStrong,
                  ),
                ],
              ),
          ],
        ),
      ),
    );

    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasAddress)
          // Thumbnail (non-interactive) so the horizontal carousel keeps the
          // swipe and many maps stay cheap; tap opens directions.
          MapPreview(
            address: addr,
            height: 150,
            label: addr,
            interactive: false,
          )
        else
          const SizedBox(height: Sp.s4),
        // Inside the carousel, absorb an oversized info row (huge text scale)
        // instead of overflowing the fixed page height.
        if (bounded) Flexible(child: infoRow) else infoRow,
      ],
    );

    // Past/closed jobs are dimmed so they read as history, not upcoming.
    return job.isClosed ? Opacity(opacity: 0.55, child: column) : column;
  }
}

/// "Done" badge on a past/closed appointment card in the carousel.
class _DoneBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = context.colors.onSurface.withValues(alpha: 0.55);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Sp.s8, vertical: 2),
      decoration: BoxDecoration(
        color: context.colors.onSurface.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(Rd.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AppIcons.markDone, size: 11, color: c),
          const SizedBox(width: 3),
          LabelText.s(context.l10n.threadJobDone, color: c),
        ],
      ),
    );
  }
}

/// Elegant page dots for the pinned-context carousel: the active dot stretches
/// into a pill, the rest stay small and dim. No clutter.
class _CarouselDots extends StatelessWidget {
  const _CarouselDots({required this.count, required this.index});
  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: active ? 18 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: active
                ? portal.accentStrong
                : portal.accentStrong.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}

/// A centered day chip (Today / Yesterday / date) separating message groups.
class _DaySeparator extends StatelessWidget {
  const _DaySeparator(this.day);
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = Fmt.dayLabel(
      day,
      today: l10n.dateToday,
      yesterday: l10n.dateYesterday,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Sp.s10),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Sp.s12,
            vertical: Sp.s4,
          ),
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(Rd.pill),
          ),
          child: LabelText.s(
            label,
            color: context.colors.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ),
    );
  }
}

/// Floating "N new messages ↓" pill: appears when messages arrive while the
/// user is reading history, and scrolls to the newest when tapped.
class _NewMessagesPill extends StatelessWidget {
  const _NewMessagesPill({required this.count, required this.onTap});
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colors.primary,
      borderRadius: BorderRadius.circular(Rd.pill),
      elevation: 3,
      child: InkWell(
        borderRadius: BorderRadius.circular(Rd.pill),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Sp.s16,
            vertical: Sp.s8,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              LabelText.s(
                context.l10n.msgNewBelow(count),
                color: context.colors.onPrimary,
              ),
              const SizedBox(width: Sp.s4),
              Icon(
                AppIcons.chevronDown,
                size: 16,
                color: context.colors.onPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A warm, elegant empty-conversation state: a large peer avatar, a friendly
/// welcome line, and one-tap greeting chips so a fresh chat is inviting rather
/// than a blank screen.
class _WelcomeState extends StatelessWidget {
  const _WelcomeState({required this.peerName, required this.onGreet});

  final String peerName;
  final ValueChanged<String> onGreet;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final greetings = [
      l10n.threadGreetingHi,
      l10n.threadGreetingAvailability,
      l10n.threadGreetingQuote,
    ];
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Sp.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AvatarTile(label: peerName, size: 72),
            const SizedBox(height: Sp.s16),
            TitleText.m(
              l10n.threadWelcomeTitle(peerName),
              align: TextAlign.center,
            ),
            const SizedBox(height: Sp.s8),
            BodyText.m(
              l10n.threadWelcomeBody,
              muted: true,
              align: TextAlign.center,
            ),
            const SizedBox(height: Sp.s24),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: Sp.s8,
              runSpacing: Sp.s8,
              children: [
                for (final g in greetings)
                  ActionChip(
                    label: Text(g),
                    onPressed: () => onGreet(g),
                  ),
              ],
            ),
          ],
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
    this.onAttach,
    this.onAssist,
    this.privateToAssistant = false,
    this.onTogglePrivate,
  });
  final TextEditingController controller;
  final VoidCallback onSend;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onAttach;

  /// In private mode the line goes to the assistant, not the customer.
  ///
  /// This shipped as a bare padlock and Jason armed it by accident inside a
  /// live customer conversation — reasonably, since a padlock is the app's
  /// PAYWALL mark everywhere else (`hasTier1 ? sparkle : lock`) and the sparkle
  /// sitting next to it is the AI mark. He then wrote in asking us to change
  /// "the AI assistant icon".
  ///
  /// So: the mascot he already knows, and words in both states. Off, the row
  /// button says what tapping does ("Ask AI"). On, a strip above the composer
  /// says who is listening and does not vanish when he starts typing, which is
  /// exactly when the old hint disappeared. Same resolution [AiToggle] got when
  /// he made this complaint the first time.
  final bool privateToAssistant;
  final VoidCallback? onTogglePrivate;

  /// Drafts an availability-based "instant reply" into the composer (Tier 1).
  final VoidCallback? onAssist;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = context.portal.accent;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The strip, not the hint, is what stands between a customer-facing
          // sentence and the assistant. A hint dies on the first keystroke.
          if (privateToAssistant && onTogglePrivate != null)
            Container(
              width: double.infinity,
              color: accent.withValues(alpha: 0.12),
              padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s8, Sp.s8, Sp.s8),
              child: Row(
                children: [
                  Image.asset('assets/images/hommie.png', height: 20),
                  const SizedBox(width: Sp.s8),
                  Expanded(
                    child: Text(
                      l10n.threadPrivateBanner,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  // The way out sits next to the warning, so nobody has to hunt
                  // for which of the composer icons undoes this.
                  TextButton(
                    onPressed: onTogglePrivate,
                    style: TextButton.styleFrom(
                      foregroundColor: accent,
                      padding: const EdgeInsets.symmetric(horizontal: Sp.s8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(l10n.threadTextCustomer),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(Sp.s12),
            child: Row(
              children: [
                // Compact: the row also carries a labelled "Ask AI", and at
                // default density the four controls squeezed the field down to
                // about 128dp — narrow enough that the placeholder wrapped.
                if (onAttach != null)
                  IconButton(
                    onPressed: onAttach,
                    tooltip: l10n.threadAttachPhoto,
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(minWidth: 36),
                    padding: EdgeInsets.zero,
                    icon: Icon(AppIcons.image, color: accent),
                  ),
                if (onAssist != null)
                  IconButton(
                    onPressed: onAssist,
                    tooltip: l10n.threadAssist,
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(minWidth: 36),
                    padding: EdgeInsets.zero,
                    icon: Icon(AppIcons.sparkle, color: accent),
                  ),
                if (onTogglePrivate != null)
                  _AskAiButton(
                    active: privateToAssistant,
                    onTap: onTogglePrivate!,
                  ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: privateToAssistant
                          ? l10n.threadPrivateHint
                          : l10n.threadInputHint,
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
                  onPressed: () {
                    unawaited(HapticFeedback.lightImpact());
                    onSend();
                  },
                  icon: const Icon(AppIcons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The composer's "who am I talking to" control.
///
/// Off, it carries the words — a bare glyph is what let this be armed by
/// mistake. On, it goes quiet and accent-coloured because the strip above the
/// composer is saying it louder.
class _AskAiButton extends StatelessWidget {
  const _AskAiButton({required this.active, required this.onTap});

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = context.portal.accent;

    if (active) {
      return IconButton(
        onPressed: onTap,
        tooltip: context.l10n.threadTextCustomer,
        icon: DecoratedBox(
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Padding(
            padding: const EdgeInsets.all(Sp.s4),
            child: Image.asset('assets/images/hommie.png', height: 20),
          ),
        ),
      );
    }

    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
        padding: const EdgeInsets.symmetric(horizontal: Sp.s4),
        minimumSize: Size.zero,
        visualDensity: VisualDensity.compact,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: Image.asset('assets/images/hommie.png', height: 20),
      label: Text(
        context.l10n.threadAskAi,
        style: Theme.of(context).textTheme.labelMedium,
      ),
    );
  }
}
