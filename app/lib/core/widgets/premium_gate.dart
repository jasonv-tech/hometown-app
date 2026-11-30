import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/features/store/domain/tool_rights.dart';
import 'package:hometown_workforce/features/subscription/data/entitlements_controller.dart';

/// What a feature requires to be usable.
enum GateTier { signedIn, tier1, tier2 }

/// Why a feature is locked for the current user — the states we always give
/// visual feedback for: signed out, signed in but no Productivity, no
/// Workforce, a tool not bought yet, or fully unlocked.
enum GateReason { needsSignIn, needsTier1, needsTier2, needsAddOn, unlocked }

/// Resolves the gate reason for [tier] against the current session.
GateReason gateReasonFor(WidgetRef ref, GateTier tier) {
  final signedIn = ref.watch(isSignedInProvider);
  if (!signedIn) return GateReason.needsSignIn;
  switch (tier) {
    case GateTier.signedIn:
      return GateReason.unlocked;
    case GateTier.tier1:
      return ref.watch(hasTier1Provider)
          ? GateReason.unlocked
          : GateReason.needsTier1;
    case GateTier.tier2:
      return ref.watch(hasTier2Provider)
          ? GateReason.unlocked
          : GateReason.needsTier2;
  }
}

/// Resolves the gate reason for a tool sold on its own or in the plans
/// ([ToolRights]): a pro without it is sent to the store, where it is bought
/// once or comes with a plan.
GateReason toolGateFor(WidgetRef ref, String tool) {
  if (!ref.watch(isSignedInProvider)) return GateReason.needsSignIn;
  return ref.watch(toolOpenProvider(tool))
      ? GateReason.unlocked
      : GateReason.needsAddOn;
}

/// Wraps a premium feature. When the user can use it, renders [child]. When
/// not, renders an explanatory teaser (icon + why + CTA) instead of silently
/// hiding or hard-blocking — so every one of the four user types always knows
/// *why* they can't use something and how to unlock it.
///
/// [next] is the route to return to after sign-in / purchase.
class PremiumGate extends ConsumerWidget {
  const PremiumGate({
    required this.child,
    super.key,
    this.tier = GateTier.tier1,
    this.tool,
    this.next,
    this.compact = false,
  });

  final GateTier tier;

  /// A tool of [ToolRights]: when set, it decides instead of [tier].
  final String? tool;
  final Widget child;
  final String? next;

  /// A tighter inline teaser (for cards/rows) vs. a full-bleed section.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tool = this.tool;
    final reason = tool == null
        ? gateReasonFor(ref, tier)
        : toolGateFor(ref, tool);
    if (reason == GateReason.unlocked) return child;
    return PremiumTeaser(
      reason: reason,
      next: next,
      tool: tool,
      compact: compact,
    );
  }
}

/// The locked-state surface shown by [PremiumGate]; also usable standalone
/// (e.g. over a blurred preview).
class PremiumTeaser extends StatelessWidget {
  const PremiumTeaser({
    required this.reason,
    super.key,
    this.next,
    this.tool,
    this.compact = false,
  });

  final GateReason reason;

  /// For [GateReason.needsAddOn]: the tool, so the store opens on it.
  final String? tool;
  final String? next;
  final bool compact;

  ({String title, String body, String cta, IconData icon, String path}) _spec(
    BuildContext context,
  ) {
    final l10n = context.l10n;
    switch (reason) {
      case GateReason.needsSignIn:
        return (
          title: l10n.gateSignInTitle,
          body: l10n.gateSignInBody,
          cta: l10n.gateSignInCta,
          icon: AppIcons.user,
          path: AppRoutes.signIn.path,
        );
      case GateReason.needsTier1:
        return (
          title: l10n.gateTier1Title,
          body: l10n.gateTier1Body,
          cta: l10n.gateTier1Cta,
          icon: AppIcons.sparkleFill,
          path: '${AppRoutes.paywall.path}?intent=tier1',
        );
      case GateReason.needsTier2:
        return (
          title: l10n.gateTier2Title,
          body: l10n.gateTier2Body,
          cta: l10n.gateTier2Cta,
          icon: AppIcons.verified,
          path: '${AppRoutes.paywall.path}?intent=tier2',
        );
      case GateReason.needsAddOn:
        return (
          title: l10n.gateAddOnTitle,
          body: l10n.gateAddOnBody,
          cta: l10n.gateAddOnCta,
          icon: AppIcons.addOns,
          path: tool == null
              ? AppRoutes.storeOver.path
              : ToolRights.storePathOf(tool!),
        );
      case GateReason.unlocked:
        return (
          title: '',
          body: '',
          cta: '',
          icon: AppIcons.check,
          path: '',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    final s = _spec(context);
    final dest = next == null
        ? s.path
        : '${s.path}${s.path.contains('?') ? '&' : '?'}next=$next';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? Sp.s14 : Sp.s20),
      decoration: BoxDecoration(
        color: portal.accentSoft,
        borderRadius: BorderRadius.circular(Rd.large),
        border: Border.all(color: portal.accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: portal.accent.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(s.icon, size: 18, color: portal.accentStrong),
              ),
              const SizedBox(width: Sp.s12),
              Expanded(child: TitleText.s(s.title, color: portal.accentStrong)),
            ],
          ),
          const SizedBox(height: Sp.s8),
          BodyText.s(s.body),
          const SizedBox(height: Sp.s12),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: () => context.push(dest),
              child: Text(s.cta),
            ),
          ),
        ],
      ),
    );
  }
}
