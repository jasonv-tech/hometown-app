import 'dart:async';
import 'dart:io';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:hometown_workforce/core/config/app_config.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/utils/device_timezone.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:hometown_workforce/features/notifications/data/muted_threads.dart';
import 'package:hometown_workforce/features/notifications/data/notification_channels.dart';
import 'package:hometown_workforce/features/notifications/data/notification_prefs.dart';
import 'package:hometown_workforce/features/notifications/data/notification_reply.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notification_service.g.dart';

/// FCM background handler. Must be a top-level `@pragma('vm:entry-point')`
/// function; it cannot touch Riverpod.
///
/// Notification-payload pushes are auto-shown by the OS, so we ignore those.
/// Chat pushes are sent DATA-ONLY (so the foreground handler can suppress the
/// open thread) — which means when the app is backgrounded or killed, nobody
/// draws them and the message silently never appears. Draw them here, with the
/// same branded card + inline reply the foreground handler uses.
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  if (message.notification != null) return; // OS already shows these.
  final data = message.data;
  final content = _richContent(
    id: message.hashCode,
    title: data['title'] as String?,
    body: data['body'] as String?,
    channel: (data['category'] as String?) ?? NotificationChannels.messages,
    route: data['route'] as String? ?? '',
    threadId: data['thread_id'] as String?,
    language: data['language'] as String? ?? 'en',
  );
  if (content == null) return;
  final canReply = data['can_reply'] == '1' && data['thread_id'] != null;
  try {
    final awesome = AwesomeNotifications();
    await awesome.initialize(
      'resource://drawable/ic_stat_notify',
      NotificationChannels.all(),
    );
    await awesome.createNotification(
      content: content,
      actionButtons: canReply ? NotificationService._messageActions() : null,
    );
  } on Object catch (_) {
    // Best-effort in the isolate; a missed banner is better than a crash.
  }
}

/// Builds a branded, expandable notification from an FCM payload — shared by the
/// foreground and killed-app background handlers so both look the same and never
/// render as a flat, styleless line. Chat is tagged as a Message and grouped by
/// conversation. Returns null when there's nothing to show.
NotificationContent? _richContent({
  required int id,
  required String? title,
  required String? body,
  required String channel,
  required String route,
  required String language,
  String? threadId,
}) {
  if (title == null && body == null) return null;
  final isChat = channel == NotificationChannels.messages;
  return NotificationContent(
    id: id,
    channelKey: channel,
    title: title,
    body: body,
    color: NotificationChannels.brand,
    notificationLayout: NotificationLayout.BigText,
    category: isChat
        ? NotificationCategory.Message
        : NotificationCategory.Recommendation,
    groupKey: isChat && threadId != null ? 'thread_$threadId' : channel,
    wakeUpScreen: isChat,
    payload: {
      'route': route,
      'thread_id': ?threadId,
      'language': language,
    },
  );
}

/// Local notifications + FCM registration (docs/20). Firebase init is
/// best-effort: when no GoogleService-Info.plist / google-services.json is
/// bundled, the service stays inert and the app is unaffected (mirrors the
/// RevenueCat deferred pattern).
class NotificationService {
  NotificationService(this._client);
  final ApiClient _client;

  static const _kReplyAction = 'REPLY';
  static const _kMarkReadAction = 'MARK_READ';

  final _awesome = AwesomeNotifications();
  bool _fcmReady = false;
  String? _pendingRoute;

  /// The route the user is currently viewing (set by the app on every nav).
  String? activeRoute;

  /// Server thread id of the chat the user has OPEN right now (set by the chat
  /// screen). Used to suppress a foreground push for THIS chat only — pushes
  /// for other chats still show.
  String? openThreadRemoteId;

  /// Set by init(): invoked when a local (awesome) notification is tapped so
  /// the app navigates to its route — the FCM listener only covers system-tray
  /// pushes, not the in-app banners we draw while foregrounded.
  static void Function(String route)? _onLocalTap;
  static void Function()? _onEntitlementsChanged;

  /// The deep-link route captured from a cold-start notification tap, if any.
  String? takePendingRoute() {
    final r = _pendingRoute;
    _pendingRoute = null;
    return r;
  }

  /// Initialize local channels, then (best-effort) Firebase + FCM.
  Future<void> init({
    void Function(String route)? onRoute,
    void Function()? onEntitlementsChanged,
  }) async {
    _onEntitlementsChanged = onEntitlementsChanged;
    // Route taps on the in-app (awesome) banners through the same handler as
    // FCM taps, so tapping a foreground notification opens its chat.
    _onLocalTap = onRoute;
    await _awesome.initialize(
      'resource://drawable/ic_stat_notify',
      NotificationChannels.all(),
    );
    await _awesome.setListeners(
      onActionReceivedMethod: _onAction,
    );
    // A tap that COLD-STARTS the app fires _onAction before this method has set
    // _onLocalTap, so its route was dropped on the floor and the app just
    // opened at home — every local notification (job reminders, the on-my-way
    // alarm) landed nowhere. Ask for it explicitly instead.
    try {
      final tapped = await _awesome.getInitialNotificationAction(
        removeFromActionEvents: true,
      );
      _pendingRoute ??= tapped?.payload?['route'];
    } on Object catch (e) {
      Log.w('initial notification action unavailable: $e');
    }

    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
      FirebaseMessaging.onMessage.listen(_showForeground);
      FirebaseMessaging.onMessageOpenedApp.listen((m) {
        final route = m.data['route'] as String?;
        if (route != null) onRoute?.call(route);
      });
      final initial = await FirebaseMessaging.instance.getInitialMessage();
      // Never plain-assign: with no FCM launch message this would erase the
      // route a local notification tap just left here.
      _pendingRoute ??= initial?.data['route'] as String?;
      _fcmReady = true;
    } on Object catch (e) {
      Log.w('Firebase messaging unavailable: $e');
    }
  }

  /// Ask for permission (call lazily, not on cold start).
  Future<void> requestPermission() async {
    await _awesome.requestPermissionToSendNotifications();
    if (_fcmReady) {
      await FirebaseMessaging.instance.requestPermission();
    }
  }

  Future<bool> permissionGranted() => _awesome.isNotificationAllowed();

  /// The OS notification settings for this app. Once someone has denied,
  /// neither Android nor iOS will show the prompt again, so this is the only
  /// way back — the alternative is telling them to go find it themselves.
  Future<void> openSystemSettings() => _awesome.showNotificationConfigPage();

  /// Register this device's FCM token with the backend (on sign-in + refresh).
  Future<void> registerToken() async {
    if (!_fcmReady) return;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) return;
      final info = await PackageInfo.fromPlatform();
      final tz = await deviceTimezone();
      await _client.dio.post<void>(
        ApiEndpoints.devicesRegister,
        data: {
          'fcm_token': token,
          'platform': Platform.isIOS ? 'ios' : 'android',
          'app_version': info.version,
          // Quiet hours are enforced server-side in the user's own zone, and
          // the phone is the only thing that reliably knows it.
          'timezone': ?tz,
        },
      );
      FirebaseMessaging.instance.onTokenRefresh.listen((t) {
        unawaited(
          _client.dio.post<void>(
            ApiEndpoints.devicesRegister,
            data: {
              'fcm_token': t,
              'platform': Platform.isIOS ? 'ios' : 'android',
              'app_version': info.version,
              'timezone': ?tz,
            },
          ),
        );
      });
    } on DioException catch (_) {
      // Best-effort; retried on next token refresh / sign-in.
    } on Object catch (e) {
      Log.w('registerToken failed: $e');
    }
  }

  /// Schedule the full-screen 15-minutes-before-job alarm (S-17). Survives
  /// reboot via the OS alarm manager. The notification id is derived from the
  /// job id so re-scheduling/cancelling is idempotent. No-op when the lead
  /// time is already in the past.
  Future<void> scheduleJobReminder({
    required int jobId,
    required DateTime scheduledAt,
    required String title,
    String? address,
    Duration lead = const Duration(minutes: 15),
  }) async {
    final fireAt = scheduledAt.subtract(lead);
    if (fireAt.isBefore(DateTime.now())) return;
    final id = _alarmId(jobId);
    await _awesome.createNotification(
      content: NotificationContent(
        id: id,
        channelKey: NotificationChannels.alarms,
        title: title,
        body: address ?? '',
        category: NotificationCategory.Alarm,
        wakeUpScreen: true,
        fullScreenIntent: true,
        autoDismissible: false,
        locked: true,
        payload: {'route': '/alarm/$jobId'},
      ),
      schedule: NotificationCalendar.fromDate(
        date: fireAt,
        preciseAlarm: true,
        allowWhileIdle: true,
      ),
    );
  }

  /// Cancel a previously-scheduled job alarm (job rescheduled / cancelled).
  Future<void> cancelJobReminder(int jobId) => _awesome.cancel(_alarmId(jobId));

  /// Stable, collision-resistant alarm notification id for a job.
  int _alarmId(int jobId) => 900000000 + (jobId % 1000000);

  void _showForeground(RemoteMessage m) {
    // A right changed on the server: read the capabilities again, no banner.
    if (m.data['category'] == 'entitlements') {
      _onEntitlementsChanged?.call();
      return;
    }
    // Title/body come from the notification block, or from data on a data-only
    // push (chat messages are sent data-only so this handler always runs and
    // can suppress the banner for the chat that's already open).
    final title = m.notification?.title ?? m.data['title'] as String?;
    final body = m.notification?.body ?? m.data['body'] as String?;
    if (title == null && body == null) return;
    final channel =
        (m.data['category'] as String?) ?? NotificationChannels.messages;
    // Honor the user's per-channel toggles + quiet hours before showing.
    if (!NotificationPrefs(
      Hive.box<dynamic>(HiveBoxes.settings),
    ).shouldShow(channel)) {
      return;
    }
    // Don't push for the chat that's OPEN right now (it updates live) — but a
    // push for a DIFFERENT chat still shows. Match by the thread's server id.
    final route = m.data['route'] as String? ?? '';
    if (route.startsWith('/messages/')) {
      final remoteId = route.substring('/messages/'.length);
      if (openThreadRemoteId != null &&
          route == '/messages/$openThreadRemoteId') {
        return;
      }
      // The user muted this conversation — stay silent.
      if (remoteId.isNotEmpty && MutedThreads.isMuted(remoteId)) {
        return;
      }
    }
    final threadId = m.data['thread_id'] as String?;
    final canReply = m.data['can_reply'] == '1' && threadId != null;
    final content = _richContent(
      id: m.hashCode,
      title: title,
      body: body,
      channel: channel,
      route: route,
      threadId: threadId,
      language: m.data['language'] as String? ?? _replyLanguage,
    );
    if (content == null) return;
    unawaited(
      _awesome.createNotification(
        content: content,
        actionButtons: canReply ? _messageActions() : null,
      ),
    );
  }

  /// Labels for the message reply/mark-read buttons. Resolved once from the
  /// persisted locale so the background action isolate never needs l10n.
  static String _lReply = 'Reply';
  static String _lMarkRead = 'Mark read';
  static String _lReplyFailed = "Couldn't send. Tap to open the chat.";
  static String _replyLanguage = 'en';

  /// Called from the app (with a BuildContext) so the OS-level action buttons
  /// carry the user's language even when the app is later killed.
  void setActionLabels({
    required String reply,
    required String markRead,
    required String replyFailed,
    required String language,
  }) {
    _lReply = reply;
    _lMarkRead = markRead;
    _lReplyFailed = replyFailed;
    _replyLanguage = language;
  }

  static List<NotificationActionButton> _messageActions() => [
    NotificationActionButton(
      key: _kReplyAction,
      label: _lReply,
      requireInputText: true,
      actionType: ActionType.SilentAction,
    ),
    NotificationActionButton(
      key: _kMarkReadAction,
      label: _lMarkRead,
      actionType: ActionType.SilentAction,
    ),
  ];

  @pragma('vm:entry-point')
  static Future<void> _onAction(ReceivedAction action) async {
    final payload = action.payload ?? const {};
    final threadId = payload['thread_id'];

    // Inline reply / mark-read run in a background isolate (no Riverpod): talk
    // to the backend directly, then let the next foreground sync reconcile.
    if (action.buttonKeyPressed == _kReplyAction) {
      final text = action.buttonKeyInput.trim();
      if (threadId != null && threadId.isNotEmpty && text.isNotEmpty) {
        final ok = await NotificationReply().send(
          threadRemoteId: threadId,
          text: text,
          language: payload['language'] ?? 'en',
        );
        // Never let a failed reply look sent: re-post the message with a clear
        // notice, keeping the text and a tap-through to the chat.
        if (!ok) {
          await AwesomeNotifications().createNotification(
            content: NotificationContent(
              id: threadId.hashCode ^ text.hashCode,
              channelKey: NotificationChannels.messages,
              title: _lReplyFailed,
              body: text,
              payload: {'route': payload['route'] ?? '/messages/$threadId'},
            ),
          );
        }
      }
      return;
    }
    if (action.buttonKeyPressed == _kMarkReadAction) {
      if (threadId != null && threadId.isNotEmpty) {
        await NotificationReply().markRead(threadRemoteId: threadId);
      }
      return;
    }

    // Plain tap → navigate to its route (chat, appointment, …) when the app is
    // in the foreground; a cold tap opens the app and the launch handler routes.
    final route = payload['route'];
    if (route != null && route.isNotEmpty) {
      _onLocalTap?.call(route);
    }
  }
}

@Riverpod(keepAlive: true)
NotificationService notificationService(Ref ref) =>
    NotificationService(ref.watch(apiClientProvider));
