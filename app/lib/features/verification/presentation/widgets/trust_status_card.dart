import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/features/auth/data/auth_controller.dart';

/// The contractor's own trust-status card on their dashboard. NON-blocking:
/// it informs (and offers the free approval flow) without ever stopping the pro
/// from using their tools. Hidden entirely once approved (the "Approved Pro"
/// badge lives on their public profile instead) so the dashboard stays calm.
///
/// States: unverified → "Get approved" CTA · under_review → reassuring note ·
/// rejected → reason + resubmit · verified → nothing here.
class TrustStatusCard extends ConsumerWidget {
  const TrustStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    if (user == null || !user.isContractor || user.isVerifiedPro) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;

    final (String title, String body, String? cta, IconData icon, Color tint) =
        switch (user.verificationStatus) {
      'under_review' => (
        l10n.trustChipReviewTitle,
        l10n.trustChipReviewBody,
        null,
        AppIcons.pendingClock,
        context.colors.onSurfaceVariant,
      ),
      'rejected' => (
        l10n.trustChipRejectedTitle,
        user.verificationRejectionReason?.trim().isNotEmpty == true
            ? user.verificationRejectionReason!
            : l10n.trustChipRejectedBody,
        l10n.trustChipRejectedCta,
        AppIcons.close,
        context.colors.error,
      ),
      _ => (
        l10n.trustChipUnverifiedTitle,
        l10n.trustChipUnverifiedBody,
        l10n.trustChipUnverifiedCta,
        AppIcons.verified,
        context.portal.accent,
      ),
    };

    return Container(
      margin: const EdgeInsets.only(top: Sp.s12),
      padding: const EdgeInsets.all(Sp.s16),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(Rd.large),
        border: Border.all(color: tint.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: tint),
              const SizedBox(width: Sp.s10),
              Expanded(child: TitleText.s(title)),
            ],
          ),
          const SizedBox(height: Sp.s6),
          BodyText.s(body, muted: true),
          if (cta != null) ...[
            const SizedBox(height: Sp.s12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () =>
                    unawaited(context.push(AppRoutes.verification.path)),
                child: Text(cta),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Which trusted-network action a contractor was trying to do when they hit the
/// approval wall — only the copy differs.
enum ApprovalGateAction { receiveClients, receiveReferrals, publicProfile }

/// The contextual "Approval required" screen, shown ONLY when a contractor
/// reaches a trusted-network action they can't do yet (publish public profile,
/// etc.). Explains why, and routes to the free approval wizard. Never shown for
/// normal internal-tool use.
class ApprovalGateView extends StatelessWidget {
  const ApprovalGateView({required this.action, super.key});

  final ApprovalGateAction action;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final actionText = switch (action) {
      ApprovalGateAction.receiveClients => l10n.trustGateActionReceiveClients,
      ApprovalGateAction.receiveReferrals =>
        l10n.trustGateActionReceiveReferrals,
      ApprovalGateAction.publicProfile => l10n.trustGateActionPublicProfile,
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Sp.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.verified, size: 56, color: context.portal.accent),
            const SizedBox(height: Sp.s16),
            TitleText.m(l10n.trustGateTitle, align: TextAlign.center),
            const SizedBox(height: Sp.s8),
            BodyText.m(
              l10n.trustGateBody(actionText),
              align: TextAlign.center,
              muted: true,
            ),
            const SizedBox(height: Sp.s24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(AppIcons.verified, size: 18),
                label: Text(l10n.trustGateCta),
                onPressed: () =>
                    unawaited(context.push(AppRoutes.verification.path)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
