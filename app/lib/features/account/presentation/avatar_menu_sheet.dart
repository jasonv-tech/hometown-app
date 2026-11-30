import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/avatar_tile.dart';
import 'package:hometown_workforce/features/auth/data/auth_controller.dart';
import 'package:hometown_workforce/features/feedback/presentation/feedback_sheet.dart';
import 'package:hometown_workforce/features/social/data/social_graph_repository.dart';
import 'package:hometown_workforce/features/subscription/data/entitlements_controller.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

/// The avatar button shown in every shell page's app bar. Opens the O-01
/// avatar bottom sheet — the app's drawer replacement (docs/11).
class ShellAvatarButton extends ConsumerWidget {
  const ShellAvatarButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    return Padding(
      padding: const EdgeInsets.only(left: Sp.s4, right: Sp.s8),
      child: Semantics(
        button: true,
        label: context.l10n.menuOpenProfile,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => AvatarMenuSheet.show(context),
          child: AvatarTile(label: user?.displayName ?? '?'),
        ),
      ),
    );
  }
}

/// O-01: the avatar menu bottom sheet. Identity header + surface switch,
/// settings, verification entry, help, and sign in/out.
class AvatarMenuSheet extends ConsumerWidget {
  const AvatarMenuSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => const AvatarMenuSheet(),
  );

  Future<void> _switchSurface(
    BuildContext context,
    WidgetRef ref,
    UserRole to,
  ) async {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    await ref.read(activeSurfaceProvider.notifier).switchTo(to);
    router.go(
      to == UserRole.contractor ? AppRoutes.dash.path : AppRoutes.home.path,
    );
  }

  Future<void> _openSupport(BuildContext context) async {
    final router = GoRouter.of(context);
    final l10n = context.l10n;
    Navigator.of(context).pop();
    final uri = Uri(
      scheme: 'mailto',
      path: 'support@wfskills.com',
      query: 'subject=Hometown Workforce support',
    );
    var opened = false;
    try {
      opened = await launchUrl(uri);
    } on Object {
      opened = false;
    }
    if (opened) return;
    // No mail app — surface the address so the user can still reach us.
    final ctx = router.routerDelegate.navigatorKey.currentContext;
    if (ctx != null && ctx.mounted) {
      AppSnackBar.show(ctx, l10n.menuSupportEmail);
    }
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final router = GoRouter.of(context);
    // Capture the notifier BEFORE popping the sheet: once the sheet's widget
    // unmounts, its `ref` throws "Using ref when a widget is unmounted" — which
    // was silently aborting sign-out before it cleared the session.
    final auth = ref.read(authProvider.notifier);
    Navigator.of(context).pop();
    final ok = await showDialog<bool>(
      context: router.routerDelegate.navigatorKey.currentContext ?? context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.authSignOut),
        content: Text(l10n.authSignOutConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.authSignOut),
          ),
        ],
      ),
    );
    if (ok ?? false) {
      await auth.signOut();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(authProvider);
    final surface = ref.watch(activeSurfaceProvider);
    final ent = ref.watch(entitlementsControllerProvider);
    final isContractorSurface = surface == UserRole.contractor;

    final signedIn = user != null;
    // Anonymous users have no plan — show a sign-in invite, never "Workforce
    // pro"/"Free plan" (stale entitlements could otherwise leak a tier label).
    final plan = !signedIn
        ? l10n.menuGuestSubtitle
        : ent.tier2
        ? l10n.menuPlanTier2
        : ent.tier1
        ? l10n.menuPlanTier1
        : l10n.menuPlanFree;
    final headerName = user?.displayName ?? l10n.menuGuestTitle;
    final verified =
        signedIn && (user.contractorStatus == 'approved' || ent.tier2);
    final verificationPending = signedIn && user.contractorStatus == 'pending';

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.s20, Sp.s4, Sp.s20, Sp.s12),
            child: Row(
              children: [
                AvatarTile(label: user?.displayName ?? '?', size: 56),
                const SizedBox(width: Sp.s14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TitleText.m(headerName),
                      const SizedBox(height: Sp.s4),
                      Row(
                        children: [
                          Flexible(child: BodyText.s(plan, muted: true)),
                          if (verified) ...[
                            const SizedBox(width: Sp.s6),
                            Icon(
                              AppIcons.verified,
                              size: 16,
                              color: context.portal.accentStrong,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _MenuRow(
                    icon: PhosphorIconsRegular.arrowsLeftRight,
                    label: isContractorSurface
                        ? l10n.menuViewAsConsumer
                        : l10n.menuViewAsContractor,
                    onTap: () => unawaited(
                      _switchSurface(
                        context,
                        ref,
                        isContractorSurface
                            ? UserRole.consumer
                            : UserRole.contractor,
                      ),
                    ),
                  ),
                  if (user != null)
                    _MenuRow(
                      icon: AppIcons.user,
                      label: l10n.settingsEditProfile,
                      onTap: () {
                        Navigator.of(context).pop();
                        unawaited(context.push(AppRoutes.editProfile.path));
                      },
                    ),
                  if (user != null)
                    _MenuRow(
                      icon: PhosphorIconsRegular.usersThree,
                      label: l10n.connectionsTitle,
                      trailing: () {
                        final count =
                            ref
                                .watch(connectionRequestsProvider)
                                .value
                                ?.length ??
                            0;
                        return count == 0
                            ? null
                            : Badge(label: Text(count > 9 ? '9+' : '$count'));
                      }(),
                      onTap: () {
                        Navigator.of(context).pop();
                        unawaited(
                          context.push(AppRoutes.socialConnections.path),
                        );
                      },
                    ),
                  if (user != null)
                    _MenuRow(
                      icon: PhosphorIconsRegular.bookmarkSimple,
                      label: l10n.savedTitle,
                      onTap: () {
                        Navigator.of(context).pop();
                        unawaited(context.push(AppRoutes.socialSaved.path));
                      },
                    ),
                  if (user != null)
                    _MenuRow(
                      icon: AppIcons.lock,
                      label: l10n.blockedTitle,
                      onTap: () {
                        Navigator.of(context).pop();
                        unawaited(context.push(AppRoutes.blockedUsers.path));
                      },
                    ),
                  if (user != null && isContractorSurface && !verified)
                    _MenuRow(
                      icon: AppIcons.verified,
                      label: verificationPending
                          ? l10n.menuVerificationPending
                          : l10n.menuGetVerified,
                      onTap: () {
                        Navigator.of(context).pop();
                        unawaited(context.push(AppRoutes.verification.path));
                      },
                    ),
                  if (user != null && isContractorSurface)
                    _MenuRow(
                      icon: AppIcons.phone,
                      label: l10n.phoneTitle,
                      onTap: () {
                        Navigator.of(context).pop();
                        unawaited(context.push(AppRoutes.phoneSettings.path));
                      },
                    ),
                  _MenuRow(
                    icon: AppIcons.settings,
                    label: l10n.settingsTitle,
                    onTap: () {
                      Navigator.of(context).pop();
                      unawaited(context.push(AppRoutes.settings.path));
                    },
                  ),
                  _MenuRow(
                    icon: PhosphorIconsRegular.megaphone,
                    label: l10n.feedbackTitle,
                    onTap: () {
                      Navigator.of(context).pop();
                      unawaited(FeedbackSheet.show(context));
                    },
                  ),
                  _MenuRow(
                    icon: PhosphorIconsRegular.question,
                    label: l10n.menuHelpSupport,
                    onTap: () => unawaited(_openSupport(context)),
                  ),
                  if (user == null)
                    _MenuRow(
                      icon: AppIcons.user,
                      label: l10n.authSignIn,
                      onTap: () {
                        Navigator.of(context).pop();
                        unawaited(context.push(AppRoutes.signIn.path));
                      },
                    )
                  else
                    _MenuRow(
                      icon: AppIcons.signOut,
                      label: l10n.authSignOut,
                      destructive: true,
                      onTap: () => unawaited(_confirmSignOut(context, ref)),
                    ),
                  const SizedBox(height: Sp.s8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? context.colors.error : context.colors.onSurface;
    return ListTile(
      leading: Icon(
        icon,
        size: 22,
        color: destructive ? context.colors.error : context.portal.accent,
      ),
      title: Text(
        label,
        style: context.textStyles.titleSmall?.copyWith(color: color),
      ),
      trailing: trailing,
      onTap: onTap,
      minTileHeight: 52,
    );
  }
}
