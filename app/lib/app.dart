import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/l10n/locale_provider.dart';
import 'package:hometown_workforce/core/router/app_router.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/router/notification_route_resolver.dart';
import 'package:hometown_workforce/core/services/app_lock_service.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/storage/hive_service.dart';
import 'package:hometown_workforce/core/sync/sync_coordinator.dart';
import 'package:hometown_workforce/core/sync/sync_runs_behind_pages.dart';
import 'package:hometown_workforce/core/theme/app_theme.dart';
import 'package:hometown_workforce/core/theme/portal_theme.dart';
import 'package:hometown_workforce/core/theme/theme_provider.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/forced_update_dialog.dart';
import 'package:hometown_workforce/features/auth/data/auth_controller.dart';
import 'package:hometown_workforce/features/notifications/data/notification_service.dart';
import 'package:hometown_workforce/features/subscription/data/entitlements_controller.dart';
import 'package:intl/intl.dart';
import 'package:quick_actions/quick_actions.dart';

/// The root widget. Theme accent follows the active surface (teal contractor /
/// indigo consumer); light/dark follows the user's preference.
class HometownApp extends ConsumerStatefulWidget {
  const HometownApp({super.key});

  @override
  ConsumerState<HometownApp> createState() => _HometownAppState();
}

class _HometownAppState extends ConsumerState<HometownApp> {
  StreamSubscription<Uri>? _linkSub;
  bool _updateShown = false;

  @override
  void initState() {
    super.initState();
    _initQuickActions();
    _initDeepLinks();
    // Cold-start sync (docs/06 Rule 3): if already signed in, drain the outbox
    // and pull deltas once the first frame is up. The UI never waits on it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(isSignedInProvider)) {
        unawaited(ref.read(syncCoordinatorProvider.notifier).syncNow());
        // Reconcile the backend language after the profile loads, so existing
        // users get server push/SMS in their chosen (or device) language.
        unawaited(
          ref.read(authProvider.notifier).refreshProfile().then((_) {
            unawaited(
              ref.read(authProvider.notifier).reconcileTimezone(),
            );
            return ref
                .read(localeControllerProvider.notifier)
                .reconcileWithBackend();
          }),
        );
      }
      // Notifications init is best-effort and never blocks the first frame.
      unawaited(_initNotifications());
    });
  }

  @override
  void dispose() {
    unawaited(_linkSub?.cancel());
    super.dispose();
  }

  /// Home-screen quick actions: the three highest-frequency verbs.
  void _initQuickActions() {
    const actions = QuickActions();
    unawaited(
      actions.initialize((type) {
        final route = switch (type) {
          'new_job' => AppRoutes.dash.path,
          // Open the dashboard with a flag so it pops the New Job sheet (which
          // leads with the paste-a-message → auto-fill box) straight away.
          'text_to_job' => '${AppRoutes.dash.path}?action=texttojob',
          'new_estimate' => AppRoutes.estimateNew.path,
          'scan_receipt' => AppRoutes.receipts.path,
          _ => null,
        };
        if (route != null) _openNotificationRoute(route);
      }),
    );
    unawaited(
      actions.setShortcutItems(const [
        ShortcutItem(type: 'new_job', localizedTitle: 'New job'),
        ShortcutItem(type: 'text_to_job', localizedTitle: 'Text to job'),
        ShortcutItem(type: 'new_estimate', localizedTitle: 'Photo estimate'),
        ShortcutItem(type: 'scan_receipt', localizedTitle: 'Scan receipt'),
      ]),
    );
  }

  /// `hometownwf://<route>` deep links (push payloads, magic links, shares)
  /// and `https://myhomet.com/app/<route>` universal links (wfskills.com too).
  void _initDeepLinks() {
    final appLinks = AppLinks();
    Future<void> handle(Uri uri) async {
      String path;
      if (uri.scheme == 'http' || uri.scheme == 'https') {
        final p = uri.path;
        path = p.startsWith('/app') ? p.substring('/app'.length) : p;
      } else {
        path = '/${uri.host}${uri.path}'.replaceAll('//', '/');
      }
      // Preserve the query (e.g. ?role=pro on /track) so the destination route
      // sees its parameters — dropping it sent the pro into the customer view.
      if (uri.hasQuery) path = '$path?${uri.query}';
      if (path.length > 1) _openNotificationRoute(path);
    }

    unawaited(
      appLinks.getInitialLink().then((uri) {
        if (uri != null && mounted) unawaited(handle(uri));
      }),
    );
    _linkSub = appLinks.uriLinkStream.listen((uri) {
      if (mounted) unawaited(handle(uri));
    });
  }

  /// Shell roots replace the stack; detail routes are pushed so the system
  /// back button returns into the app instead of exiting it. Server ids in
  /// thread/invoice/customer routes are remapped to local Drift ids first.
  void _openNotificationRoute(String route) {
    if (route.isEmpty) return;
    unawaited(ref.read(notificationRouteResolverProvider).open(route));
  }

  Future<void> _handleSessionExpired() async {
    await ref.read(authProvider.notifier).expireSession();
    final router = ref.read(appRouterProvider);
    router.go(AppRoutes.signIn.path);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = router.routerDelegate.navigatorKey.currentContext;
      if (ctx == null || !ctx.mounted) return;
      AppSnackBar.show(
        ctx,
        AppLocalizations.of(ctx).authSessionExpired,
        isError: true,
      );
    });
  }

  Future<void> _initNotifications() async {
    final service = ref.read(notificationServiceProvider);
    await service.init(
      onRoute: _openNotificationRoute,
      onEntitlementsChanged: () => unawaited(
        ref.read(entitlementsControllerProvider.notifier).refresh(),
      ),
    );
    // Track the current route so a foreground push for the chat you're already
    // reading is suppressed.
    final router = ref.read(appRouterProvider);
    // Localize the reply/mark-read action buttons up front so they read right
    // even when the notification fires with the app killed.
    final ctx = router.routerDelegate.navigatorKey.currentContext;
    if (ctx != null && ctx.mounted) {
      final l10n = AppLocalizations.of(ctx);
      service.setActionLabels(
        reply: l10n.notifActionReply,
        markRead: l10n.notifActionMarkRead,
        replyFailed: l10n.notifReplyFailed,
        language: Localizations.localeOf(ctx).languageCode,
      );
    }
    service.activeRoute = router.routerDelegate.currentConfiguration.uri.path;
    router.routerDelegate.addListener(() {
      service.activeRoute = router.routerDelegate.currentConfiguration.uri.path;
    });
    final pending = service.takePendingRoute();
    if (pending != null && mounted) {
      _openNotificationRoute(pending);
    }
    if (ref.read(isSignedInProvider)) {
      await service.registerToken();
    }
    // Ask for notification permission on first launch. Push (new-message,
    // new-job, hour-before) is the core value here, so we prompt right away
    // rather than burying it in Settings — most users never enable it by hand.
    // Android 13+ / iOS never prompt on their own.
    //
    // Denying is not the end of it: the OS won't ask twice, so whoever says no
    // (or taps it away) goes silent forever. NotificationsOffBanner keeps that
    // visible in the inbox and walks them to the system settings.
    const askedKey = 'notif_permission_requested';
    if (HiveService.session.get(askedKey) != true &&
        !await service.permissionGranted()) {
      await service.requestPermission();
      await HiveService.session.put(askedKey, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<String?>(upgradeRequiredProvider, (_, storeUrl) {
      final context = rootNavigatorKey.currentContext;
      if (storeUrl == null || context == null || _updateShown) return;
      _updateShown = true;
      unawaited(ForcedUpdateDialog.show(context, storeUrl));
    });
    ref.listen<bool>(sessionExpiredProvider, (_, expired) {
      if (!expired) return;
      ref.read(sessionExpiredProvider.notifier).consume();
      if (ref.read(authProvider) == null) return;
      unawaited(_handleSessionExpired());
    });
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeControllerProvider);
    final surface = ref.watch(activeSurfaceProvider);
    final portal = surface == UserRole.contractor
        ? PortalTheme.contractor
        : PortalTheme.consumer;

    final locale = ref.watch(localeControllerProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      locale: locale,
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      themeMode: themeMode,
      theme: AppTheme.light(portal),
      darkTheme: AppTheme.dark(portal),
      themeAnimationDuration: const Duration(milliseconds: 300),
      themeAnimationCurve: Curves.easeOutCubic,
      builder: (context, child) {
        // Keep intl in step with the resolved app locale so Fmt (dates,
        // currency) localizes everywhere.
        Intl.defaultLocale = Localizations.localeOf(context).toLanguageTag();
        // Times are always 12-hour (AM/PM): the product is US-facing and
        // MediaQuery.alwaysUse24HourFormat proved unreliable across locales
        // (it reported 24h on a phone set to 12h). A fixed 12h is predictable
        // and what US contractors expect.
        Fmt.use24Hour = false;
        return SyncRunsBehindPages(
          child: AppLockGate(child: child ?? const SizedBox.shrink()),
        );
      },
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
