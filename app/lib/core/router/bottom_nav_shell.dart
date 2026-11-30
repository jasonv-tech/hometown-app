import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/router/scroll_to_top.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/glass_surface.dart';
import 'package:hometown_workforce/features/account/presentation/avatar_menu_sheet.dart';
import 'package:hometown_workforce/features/auth/data/auth_controller.dart';
import 'package:hometown_workforce/features/chat/data/chat_repository.dart';
import 'package:hometown_workforce/features/home_contractor/data/pending_actions.dart';

/// A single bottom-nav destination.
class NavDest {
  const NavDest({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.showsUnreadBadge = false,
  });
  final IconData icon;
  final IconData activeIcon;
  final String label;

  /// When true, this destination renders the unread-threads badge
  /// (docs/11 Notification badge logic).
  final bool showsUnreadBadge;
}

/// Wraps a [StatefulNavigationShell] with the surface navigation. The
/// destinations differ by surface (contractor 5 / consumer 5).
///
/// docs/11 behaviors: re-tapping the active tab pops the branch to its root
/// and scrolls the page to the top; long-pressing the nav opens the avatar
/// quick-switcher; at ≥600dp the bottom bar becomes an 80dp side rail.
class BottomNavShell extends ConsumerStatefulWidget {
  const BottomNavShell({
    required this.shell,
    required this.destinations,
    super.key,
  });

  final StatefulNavigationShell shell;
  final List<NavDest> destinations;

  @override
  ConsumerState<BottomNavShell> createState() => _BottomNavShellState();
}

class _BottomNavShellState extends ConsumerState<BottomNavShell> {
  // Show the welcome/pending-actions screen at most once per app session.
  static bool _welcomeShownThisSession = false;

  void _maybeShowWelcome(List<PendingAction> actions) {
    if (_welcomeShownThisSession || !mounted || actions.isEmpty) return;
    // "Not now" rests the whole screen for a day — respect it across restarts
    // so it doesn't reappear on every app open.
    if (PendingActionSnooze.isDismissedFor(
      PendingActionSnooze.welcomeAll,
      actions.map((a) => a.id),
    )) {
      return;
    }
    final user = ref.read(authProvider);
    // Contractor-only: the pending actions are all contractor setup tasks.
    if (user == null || !user.isContractor) return;
    _welcomeShownThisSession = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(context.push(AppRoutes.welcomeActions.path));
    });
  }

  String _badgeLabel(int count) => count > 99 ? '99+' : '$count';

  void _onSelect(int i) {
    final reTap = i == widget.shell.currentIndex;
    if (!reTap) unawaited(HapticFeedback.selectionClick());
    // Re-tapping the active tab pops its branch to the root. Scroll-to-top
    // of the active page is handled by the page itself via [scrollToTop].
    widget.shell.goBranch(i, initialLocation: reTap);
    if (reTap) ref.read(scrollToTopProvider.notifier).request(i);
  }

  void _quickSwitcher() {
    unawaited(HapticFeedback.mediumImpact());
    unawaited(AvatarMenuSheet.show(context));
  }

  @override
  Widget build(BuildContext context) {
    // Show the welcome screen as soon as pending actions resolve (they load
    // async after login, so a one-shot initState check would miss them).
    ref.listen(pendingActionsProvider, (_, next) => _maybeShowWelcome(next));
    // Also handle the case where they're already present on first build.
    _maybeShowWelcome(ref.read(pendingActionsProvider));

    final hasBadgeDest = widget.destinations.any((d) => d.showsUnreadBadge);
    final unread = hasBadgeDest
        ? ref.watch(unreadThreadsCountProvider).value ?? 0
        : 0;

    Widget withBadge(Widget icon, NavDest d) {
      if (!d.showsUnreadBadge || unread == 0) return icon;
      return Badge(label: Text(_badgeLabel(unread)), child: icon);
    }

    // docs/05: a contractor browsing the consumer surface sees a slim
    // "Viewing as a customer" banner with a one-tap return, so cross-surface
    // pages never feel like a confusing dead end.
    final user = ref.watch(authProvider);
    final surface = ref.watch(activeSurfaceProvider);
    final showConsumerBanner =
        surface == UserRole.consumer && (user?.isContractor ?? false);
    final body = showConsumerBanner
        ? Column(
            children: [
              _ViewingAsConsumerBanner(
                onBack: () => unawaited(
                  ref
                      .read(activeSurfaceProvider.notifier)
                      .switchTo(UserRole.contractor),
                ),
              ),
              Expanded(
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: widget.shell,
                ),
              ),
            ],
          )
        : widget.shell;

    // docs/11: tablets and unfolded foldables (≥600dp) use a side rail.
    final useRail = MediaQuery.sizeOf(context).width >= 600;
    if (useRail) {
      return Scaffold(
        body: Row(
          children: [
            GestureDetector(
              onLongPress: _quickSwitcher,
              child: NavigationRail(
                minWidth: 80,
                labelType: NavigationRailLabelType.all,
                selectedIndex: widget.shell.currentIndex,
                onDestinationSelected: _onSelect,
                destinations: [
                  for (final d in widget.destinations)
                    NavigationRailDestination(
                      icon: withBadge(
                        Icon(
                          d.icon,
                          color: context.colors.onSurface.withValues(
                            alpha: 0.55,
                          ),
                        ),
                        d,
                      ),
                      selectedIcon: withBadge(
                        Icon(d.activeIcon, color: context.portal.accent),
                        d,
                      ),
                      label: Text(d.label),
                    ),
                ],
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      body: body,
      bottomNavigationBar: GestureDetector(
        onLongPress: _quickSwitcher,
        child: GlassSurface(
          child: NavigationBar(
            // Transparent so the GlassSurface blur/tint shows through.
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedIndex: widget.shell.currentIndex,
            onDestinationSelected: _onSelect,
            destinations: [
              for (final d in widget.destinations)
                NavigationDestination(
                  icon: withBadge(
                    Icon(
                      d.icon,
                      color: context.colors.onSurface.withValues(alpha: 0.55),
                    ),
                    d,
                  ),
                  selectedIcon: withBadge(
                    Icon(d.activeIcon, color: context.portal.accent),
                    d,
                  ),
                  label: d.label,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A slim banner shown atop the consumer shell when a contractor is browsing
/// as a customer — explains the surface switch and offers a one-tap return.
class _ViewingAsConsumerBanner extends StatelessWidget {
  const _ViewingAsConsumerBanner({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: context.portal.accentSoft,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s8, Sp.s8, Sp.s8),
          child: Row(
            children: [
              Icon(AppIcons.user, size: 16, color: context.portal.accentStrong),
              const SizedBox(width: Sp.s8),
              Expanded(
                child: LabelText.s(
                  l10n.viewingAsConsumer,
                  color: context.portal.accentStrong,
                ),
              ),
              TextButton(
                onPressed: onBack,
                child: Text(l10n.backToMyWork),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Destination sets per surface.
abstract final class NavDestinations {
  static List<NavDest> contractor(BuildContext c) => [
    NavDest(
      icon: AppIcons.home,
      activeIcon: AppIcons.homeFill,
      label: c.l10n.navToday,
    ),
    NavDest(
      icon: AppIcons.messages,
      activeIcon: AppIcons.messagesFill,
      label: c.l10n.navMessages,
      showsUnreadBadge: true,
    ),
    NavDest(
      icon: AppIcons.schedule,
      activeIcon: AppIcons.scheduleFill,
      label: c.l10n.navAgenda,
    ),
    NavDest(
      icon: AppIcons.social,
      activeIcon: AppIcons.socialFill,
      label: c.l10n.navSocial,
    ),
    // Jason, 7 Nov: the store sits right after Social, where a pro finds it.
    NavDest(
      icon: AppIcons.addOns,
      activeIcon: AppIcons.addOnsFill,
      label: c.l10n.navStore,
    ),
  ];

  static List<NavDest> consumer(BuildContext c) => [
    NavDest(
      icon: AppIcons.home,
      activeIcon: AppIcons.homeFill,
      label: c.l10n.navHome,
    ),
    NavDest(
      icon: AppIcons.search,
      activeIcon: AppIcons.search,
      label: c.l10n.navSearch,
    ),
    NavDest(
      icon: AppIcons.messages,
      activeIcon: AppIcons.messagesFill,
      label: c.l10n.navMessages,
      showsUnreadBadge: true,
    ),
    NavDest(
      icon: AppIcons.schedule,
      activeIcon: AppIcons.scheduleFill,
      label: c.l10n.navSchedule,
    ),
    NavDest(
      icon: AppIcons.projects,
      activeIcon: AppIcons.projectsFill,
      label: c.l10n.navProjects,
    ),
  ];
}
