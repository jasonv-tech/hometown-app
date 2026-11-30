import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/config/app_links.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/l10n/locale_provider.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/services/app_lock_service.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/storage/hive_service.dart';
import 'package:hometown_workforce/core/sync/sync_coordinator.dart';
import 'package:hometown_workforce/core/theme/theme_provider.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/avatar_tile.dart';
import 'package:hometown_workforce/core/widgets/collapsible_section.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/features/auth/data/auth_controller.dart';
import 'package:hometown_workforce/features/feedback/presentation/feedback_sheet.dart';
import 'package:hometown_workforce/features/subscription/data/entitlements_controller.dart';
import 'package:hometown_workforce/features/subscription/presentation/widgets/promo_redeem.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Account, appearance, sync and subscription. The account row adapts to
/// anonymous vs signed-in; sync shows the pending-write count from the outbox.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(authProvider);
    final themeMode = ref.watch(themeModeControllerProvider);
    final locale = ref.watch(localeControllerProvider);

    final isContractor =
        ref.watch(activeSurfaceProvider) == UserRole.contractor;
    final hasTier2 = ref.watch(hasTier2Provider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s8, Sp.s16, Sp.s24),
        children: [
          // Profile header (hero) — avatar + name + plan chip, or sign-in CTA.
          if (user == null)
            SectionCard(child: _AnonymousAccount())
          else
            _ProfileHeader(name: user.displayName),
          const SizedBox(height: Sp.s16),

          // ONE subscription surface (focal). Replaces the old duplicate teaser.
          const _SubscriptionCard(),
          const SizedBox(height: Sp.s24),

          if (user != null) ...[
            _SettingsGroup(
              label: l10n.settingsAccount,
              rows: [
                _SettingRow(
                  icon: AppIcons.user,
                  label: l10n.settingsEditProfile,
                  onTap: () => context.push('/account/edit'),
                ),
                // Business line: live row for Workforce, teaser otherwise.
                if (isContractor)
                  if (hasTier2)
                    _SettingRow(
                      icon: AppIcons.messages,
                      label: l10n.settingsBusinessLine,
                      onTap: () => context.push('/settings/phone'),
                    )
                  else
                    _SettingRow(
                      icon: AppIcons.messages,
                      label: l10n.settingsBusinessLine,
                      subtitle: l10n.settingsUpgradeToWorkforce,
                      onTap: () => context.push(
                        '${AppRoutes.paywall.path}?intent=tier2',
                      ),
                    ),
                _SettingRow(
                  icon: AppIcons.share,
                  label: l10n.navReferrals,
                  onTap: () => context.push(AppRoutes.referrals.path),
                ),
                if (isContractor) ...[
                  _SettingRow(
                    icon: AppIcons.add,
                    label: l10n.settingsProposeService,
                    subtitle: l10n.settingsProposeServiceHint,
                    onTap: () => context.push(AppRoutes.proposeService.path),
                  ),
                  // Creating a key asks for the password again, which only the
                  // portal does: the row opens it in the browser.
                  _SettingRow(
                    icon: AppIcons.lock,
                    label: l10n.settingsApiKey,
                    subtitle: l10n.settingsApiKeyHint,
                    onTap: () => unawaited(
                      launchUrl(
                        Uri.parse(AppLinks.portalDeveloper),
                        mode: LaunchMode.externalApplication,
                      ),
                    ),
                  ),
                ],
                _SettingRow(
                  icon: AppIcons.check,
                  label: l10n.promoRedeemRow,
                  onTap: () => unawaited(showPromoRedeemFlow(context, ref)),
                ),
                // Restore purchases must be reachable from Settings too, not
                // only the paywall — a subscriber who reinstalls looks here.
                _SettingRow(
                  icon: AppIcons.addOns,
                  label: l10n.settingsAddOns,
                  onTap: () => context.push(AppRoutes.storeOver.path),
                ),
                _SettingRow(
                  icon: AppIcons.restore,
                  label: l10n.settingsRestorePurchases,
                  onTap: () => unawaited(_restorePurchases(context, ref)),
                ),
                _SettingRow(
                  icon: AppIcons.messages,
                  label: l10n.feedbackRow,
                  onTap: () => unawaited(FeedbackSheet.show(context)),
                ),
              ],
            ),
            const SizedBox(height: Sp.s20),
          ],

          _SettingsGroup(
            label: l10n.settingsAppearance,
            rows: [
              _ThemeRow(themeMode: themeMode),
              _SettingRow(
                icon: AppIcons.social,
                label: l10n.settingsLanguage,
                trailingText: _languageLabel(l10n, locale),
                onTap: () => _pickLanguage(context, ref, locale),
              ),
            ],
          ),
          const SizedBox(height: Sp.s20),

          _SettingsGroup(
            label: l10n.settingsNotifications,
            rows: [
              _SettingRow(
                icon: AppIcons.bell,
                label: l10n.notifSettingsTitle,
                onTap: () => context.push(AppRoutes.notificationSettings.path),
              ),
              _SettingRow(
                icon: AppIcons.messages,
                label: l10n.smsOptInTitle,
                onTap: () => context.push(AppRoutes.smsOptIn.path),
              ),
            ],
          ),
          const SizedBox(height: Sp.s20),

          const _SettingsGroupCustom(
            labelKey: 'sync',
            child: _SyncCard(),
          ),
          const SizedBox(height: Sp.s20),

          _SettingsGroup(
            label: l10n.settingsPrivacySection,
            rows: [
              const _AppLockRow(),
              _SettingRow(
                icon: AppIcons.user,
                label: l10n.blockedUsersTitle,
                onTap: () => context.push('/settings/blocked'),
              ),
              const _ClearDataRow(),
            ],
          ),
          const SizedBox(height: Sp.s20),

          // Legal is rarely opened — keep collapsed to keep the page short.
          CollapsibleSection(
            title: l10n.settingsLegalSection,
            initiallyExpanded: false,
            children: [
              SectionCard(
                child: Column(
                  children: [
                    _SettingRow(
                      icon: AppIcons.lock,
                      label: l10n.legalPrivacy,
                      onTap: () => unawaited(
                        launchUrl(Uri.parse(AppLinks.privacyPolicy)),
                      ),
                    ),
                    const _RowDivider(),
                    _SettingRow(
                      icon: AppIcons.receipt,
                      label: l10n.legalTerms,
                      onTap: () => unawaited(
                        launchUrl(Uri.parse(AppLinks.termsOfService)),
                      ),
                    ),
                    const _RowDivider(),
                    const _AboutRow(),
                  ],
                ),
              ),
            ],
          ),

          // Sign out lives at the footer, outside the cards.
          if (user != null) ...[
            const SizedBox(height: Sp.s24),
            _SignOutButton(),
          ],
        ],
      ),
    );
  }

  String _languageLabel(AppLocalizations l10n, Locale? locale) {
    switch (locale?.languageCode) {
      case 'en':
        return 'English';
      case 'es':
        return 'Español';
      default:
        return l10n.settingsThemeSystem;
    }
  }

  Future<void> _restorePurchases(BuildContext context, WidgetRef ref) async {
    final restored = await ref
        .read(entitlementsControllerProvider.notifier)
        .restore();
    if (!context.mounted) return;
    if (restored) {
      AppSnackBar.success(context, context.l10n.paywallRestored);
    } else {
      AppSnackBar.show(context, context.l10n.paywallNothingToRestore);
    }
  }

  Future<void> _pickLanguage(
    BuildContext context,
    WidgetRef ref,
    Locale? current,
  ) async {
    final l10n = context.l10n;
    final options = <(String, String?)>[
      (l10n.settingsThemeSystem, null),
      ('English', 'en'),
      ('Español', 'es'),
    ];
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (label, code) in options)
              ListTile(
                title: Text(label),
                trailing: current?.languageCode == code
                    ? Icon(AppIcons.check, color: context.portal.accent)
                    : null,
                onTap: () {
                  unawaited(
                    ref
                        .read(localeControllerProvider.notifier)
                        .set(code == null ? null : Locale(code)),
                  );
                  Navigator.of(ctx).pop();
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _AnonymousAccount extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Row(
      children: [
        Icon(AppIcons.user, size: 22, color: context.portal.accent),
        const SizedBox(width: Sp.s12),
        Expanded(child: BodyText.m(l10n.authAnonymous)),
        FilledButton(
          onPressed: () => context.push(AppRoutes.signIn.path),
          child: Text(l10n.authSignIn),
        ),
      ],
    );
  }
}

class _SyncCard extends ConsumerWidget {
  const _SyncCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final pending = ref.watch(pendingSyncCountProvider).value ?? 0;
    final failed = ref.watch(failedSyncCountProvider).value ?? 0;
    return SectionCard(
      child: Row(
        children: [
          Icon(
            failed > 0
                ? AppIcons.warning
                : pending == 0
                ? AppIcons.check
                : AppIcons.timer,
            size: 20,
            color: failed > 0 ? context.colors.error : context.portal.accent,
          ),
          const SizedBox(width: Sp.s12),
          Expanded(
            child: BodyText.m(
              failed > 0
                  ? l10n.syncFailed(failed)
                  : l10n.settingsPendingChanges(pending),
            ),
          ),
          TextButton(
            onPressed: () => failed > 0
                ? ref.read(syncCoordinatorProvider.notifier).retryFailed()
                : ref.read(syncCoordinatorProvider.notifier).syncNow(),
            child: Text(l10n.settingsSyncNow),
          ),
        ],
      ),
    );
  }
}

/// "December 1" in the user's own locale, for the giveaway line.
///
/// MaterialLocalizations rather than intl's DateFormat: it is already in the
/// tree, it follows the locale the user picked in Settings, and it keeps this
/// file free of a date-formatting dependency for one string.
String _friendlyDate(BuildContext context, DateTime date) =>
    MaterialLocalizations.of(context).formatMediumDate(date.toLocal());

class _SubscriptionCard extends ConsumerWidget {
  const _SubscriptionCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final ent = ref.watch(entitlementsControllerProvider);

    // Unlocked because we are giving it away, not because they bought it.
    // Everything below has to branch on this: during the launch giveaway every
    // account reads as Workforce, and the old card would have sent all of them
    // to the App Store to "manage" a subscription that does not exist.
    final onFreeAccess = ent.isOnFreeAccess;

    final plan = onFreeAccess
        ? l10n.settingsFullAccessPlan
        : ent.tier2
        ? l10n.settingsTier2Plan
        : ent.tier1
        ? l10n.settingsTier1Plan
        : l10n.settingsFreePlan;
    // Sell the next tier the user doesn't have yet: free → tier1, tier1 → tier2.
    final intent = ent.tier1 ? 'tier2' : 'tier1';
    // Spell out the action so the row isn't just a plan name with a mystery
    // chevron: free → upgrade to Pro, Pro → upgrade to Workforce, Workforce →
    // nothing to upsell (manage only), giveaway → say when it runs out.
    final action = onFreeAccess
        ? l10n.settingsFreeUntil(_friendlyDate(context, ent.freeUntil!))
        : ent.tier2
        ? l10n.settingsManageSubscription
        : ent.tier1
        ? l10n.settingsUpgradeToWorkforce
        : l10n.settingsUpgradeToPro;
    // Top tier has nothing to sell → neutral card; otherwise this is the page's
    // one focal element (tonal accent + rail).
    final isUpsell = !ent.tier2 && !onFreeAccess;
    return SectionCard(
      tonal: isUpsell,
      accentRail: isUpsell,
      // Upsell tiers open the paywall; the top tier has nothing left to sell,
      // so "Manage subscription" must reach the store's own cancel/manage page
      // (Apple 3.1.2) — not re-open a paywall for a plan the user already owns.
      onTap: onFreeAccess
          // Nothing to sell and nothing to manage: it is already unlocked and
          // it was never bought. A tap that opened either would be a dead end.
          ? null
          : isUpsell
          ? () => context.push('${AppRoutes.paywall.path}?intent=$intent')
          // externalApplication: hand off to the native App Store / Play app.
          // Opened in the in-app browser, an Apple universal link never reaches
          // the store's manage page — the exact 3.1.2 dead end we're avoiding.
          : () => unawaited(
              launchUrl(
                Uri.parse(AppLinks.manageSubscriptionUrl),
                mode: LaunchMode.externalApplication,
              ),
            ),
      child: Row(
        children: [
          const _IconChip(icon: AppIcons.sparkleFill),
          const SizedBox(width: Sp.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TitleText.s(plan),
                const SizedBox(height: Sp.s2),
                Text(
                  action,
                  style: context.textStyles.bodySmall?.copyWith(
                    color: isUpsell
                        ? context.portal.accentStrong
                        : context.colors.onSurface.withValues(alpha: 0.6),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            AppIcons.chevronRight,
            size: 16,
            color: context.colors.onSurface.withValues(alpha: 0.4),
          ),
        ],
      ),
    );
  }
}

/// A 32px circular tonal chip holding a setting's icon — the fintech "row icon".
class _IconChip extends StatelessWidget {
  const _IconChip({required this.icon, this.destructive = false});
  final IconData icon;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? context.colors.error : context.portal.accent;
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.12),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 18, color: color),
    );
  }
}

/// Plan pill shown in the profile header (Free / Pro / Workforce).
class _PlanChip extends ConsumerWidget {
  const _PlanChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final ent = ref.watch(entitlementsControllerProvider);
    final (label, bg, fg) = ent.tier2
        ? (
            l10n.paywallTierWorkforce,
            context.portal.accent,
            context.colors.surface,
          )
        : ent.tier1
        ? (
            l10n.paywallTierPro,
            context.portal.accentSoft,
            context.portal.accentStrong,
          )
        : (
            l10n.settingsFreePlan,
            context.colors.onSurface.withValues(alpha: 0.08),
            context.colors.onSurface.withValues(alpha: 0.7),
          );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Sp.s10, vertical: Sp.s4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(Rd.pill),
      ),
      child: LabelText.s(label, color: fg),
    );
  }
}

/// Inset hairline divider between rows inside a grouped card.
class _RowDivider extends StatelessWidget {
  const _RowDivider();
  @override
  Widget build(BuildContext context) => Divider(
    height: 1,
    thickness: 0.5,
    indent: 44,
    color: context.colors.onSurface.withValues(alpha: 0.08),
  );
}

/// One standard settings cell: tonal icon chip · label (+ optional subtitle) ·
/// trailing (value text and/or chevron when tappable).
class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.label,
    this.subtitle,
    this.trailingText,
    this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final String? trailingText;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final labelColor =
        destructive ? context.colors.error : context.colors.onSurface;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Rd.medium),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Sp.s12),
        child: Row(
          children: [
            _IconChip(icon: icon, destructive: destructive),
            const SizedBox(width: Sp.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TitleText.s(label, color: labelColor),
                  if (subtitle != null) ...[
                    const SizedBox(height: Sp.s2),
                    BodyText.s(subtitle!, muted: true),
                  ],
                ],
              ),
            ),
            if (trailingText != null) ...[
              BodyText.s(trailingText!, muted: true),
              const SizedBox(width: Sp.s6),
            ],
            if (onTap != null)
              Icon(
                AppIcons.chevronRight,
                size: 16,
                color: context.colors.onSurface.withValues(alpha: 0.4),
              ),
          ],
        ),
      ),
    );
  }
}

/// A labelled group: uppercase micro-label + one card with divider-separated
/// rows (the iOS/fintech grouped-list look).
class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.label, required this.rows});
  final String label;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < rows.length; i++) {
      children.add(rows[i]);
      if (i != rows.length - 1) children.add(const _RowDivider());
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: Sp.s4, bottom: Sp.s8),
          child: LabelText.s(
            label,
            uppercase: true,
            color: context.colors.onSurface.withValues(alpha: 0.5),
          ),
        ),
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
        ),
      ],
    );
  }
}

/// Same labelled-group shell but for a single custom child (e.g. the sync card).
class _SettingsGroupCustom extends StatelessWidget {
  const _SettingsGroupCustom({required this.labelKey, required this.child});
  final String labelKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final label = labelKey == 'sync'
        ? context.l10n.settingsSync
        : labelKey;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: Sp.s4, bottom: Sp.s8),
          child: LabelText.s(
            label,
            uppercase: true,
            color: context.colors.onSurface.withValues(alpha: 0.5),
          ),
        ),
        SectionCard(child: child),
      ],
    );
  }
}

/// Profile header hero: avatar + name + email + current-plan chip.
class _ProfileHeader extends ConsumerWidget {
  const _ProfileHeader({required this.name});
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    return InkWell(
      borderRadius: BorderRadius.circular(Rd.large),
      onTap: () => context.push('/account/edit'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Sp.s8, horizontal: Sp.s4),
        child: Row(
          children: [
            AvatarTile(label: name, size: 64),
            const SizedBox(width: Sp.s16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TitleText.m(name, maxLines: 1),
                  if (user?.email != null && user!.email!.isNotEmpty) ...[
                    const SizedBox(height: Sp.s2),
                    BodyText.s(user.email!, muted: true, maxLines: 1),
                  ],
                ],
              ),
            ),
            const SizedBox(width: Sp.s8),
            const _PlanChip(),
          ],
        ),
      ),
    );
  }
}

/// Theme row: title + segmented control, styled as a settings cell.
class _ThemeRow extends ConsumerWidget {
  const _ThemeRow({required this.themeMode});
  final ThemeMode themeMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Sp.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _IconChip(icon: AppIcons.sparkle),
              const SizedBox(width: Sp.s12),
              Expanded(child: TitleText.s(l10n.settingsTheme)),
            ],
          ),
          const SizedBox(height: Sp.s12),
          SegmentedButton<ThemeMode>(
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text(l10n.settingsThemeSystem),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                label: Text(l10n.settingsThemeLight),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                label: Text(l10n.settingsThemeDark),
              ),
            ],
            selected: {themeMode},
            showSelectedIcon: false,
            onSelectionChanged: (sel) => unawaited(
              ref.read(themeModeControllerProvider.notifier).set(sel.first),
            ),
          ),
        ],
      ),
    );
  }
}

/// App-lock row with a trailing switch (settings-cell styled).
class _AppLockRow extends ConsumerWidget {
  const _AppLockRow();

  Future<void> _toggle(
    BuildContext context,
    WidgetRef ref, {
    required bool enabled,
  }) async {
    final reason = context.l10n.lockTitle;
    final ok = await ref
        .read(appLockEnabledProvider.notifier)
        .setEnabled(enabled: enabled, reason: reason);
    if (!ok && context.mounted) {
      AppSnackBar.show(context, context.l10n.settingsAppLockFailed,
          isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(appLockEnabledProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Sp.s6),
      child: Row(
        children: [
          const _IconChip(icon: AppIcons.lock),
          const SizedBox(width: Sp.s12),
          Expanded(child: TitleText.s(context.l10n.settingsAppLock)),
          Switch(
            value: enabled,
            onChanged: (v) => unawaited(_toggle(context, ref, enabled: v)),
          ),
        ],
      ),
    );
  }
}

/// Destructive "clear local data" row.
class _ClearDataRow extends ConsumerWidget {
  const _ClearDataRow();

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsClearData),
        content: Text(l10n.settingsClearDataConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: Text(l10n.settingsClearData),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(appDatabaseProvider).wipeAllData();
      await HiveService.cache.clear();
    } on Exception catch (_) {
      if (context.mounted) {
        AppSnackBar.show(context, l10n.settingsClearDataFailed, isError: true);
      }
      return;
    }
    if (context.mounted) {
      AppSnackBar.success(context, l10n.settingsClearDataDone);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => _SettingRow(
    icon: AppIcons.close,
    label: context.l10n.settingsClearData,
    destructive: true,
    onTap: () => unawaited(_confirmClear(context, ref)),
  );
}

/// About row → shows the standard about dialog with version.
class _AboutRow extends StatelessWidget {
  const _AboutRow();

  Future<void> _open(BuildContext context) async {
    final info = await PackageInfo.fromPlatform();
    if (!context.mounted) return;
    showAboutDialog(
      context: context,
      applicationName: 'Hometown Workforce',
      applicationVersion: '${info.version} (${info.buildNumber})',
      applicationLegalese: '© ${DateTime.now().year} Hometown Workforce LLC',
    );
  }

  @override
  Widget build(BuildContext context) => _SettingRow(
    icon: AppIcons.sparkle,
    label: context.l10n.settingsAbout,
    onTap: () => unawaited(_open(context)),
  );
}

/// Full-width, error-tinted sign-out at the page footer.
class _SignOutButton extends ConsumerWidget {
  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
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
      await ref.read(authProvider.notifier).signOut();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () => _confirmSignOut(context, ref),
        style: OutlinedButton.styleFrom(
          foregroundColor: context.colors.error,
          side: BorderSide(
            color: context.colors.error.withValues(alpha: 0.4),
          ),
        ),
        child: Text(context.l10n.authSignOut),
      ),
    );
  }
}
