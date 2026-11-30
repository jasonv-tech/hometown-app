import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/config/app_links.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/features/jobs/data/job_referrals_repository.dart';
import 'package:url_launcher/url_launcher.dart';

/// The commissions of referred jobs: what this pro owes and what is owed to
/// them, once each invoice is paid. Paying opens the portal, where Stripe
/// takes the money. Nothing shows until there is one.
class ReferralPaymentsCard extends ConsumerWidget {
  const ReferralPaymentsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settlements =
        ref.watch(referralSettlementsProvider).value ?? const [];
    if (settlements.isEmpty) return const SizedBox.shrink();

    final l10n = context.l10n;
    final open = settlements.where((s) => !s.isSettled);
    return Padding(
      padding: const EdgeInsets.only(top: Sp.s24),
      child: SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TitleText.s(l10n.settlementsTitle),
            const SizedBox(height: Sp.s8),
            for (final s in settlements.take(10)) _Row(settlement: s),
            if (open.isNotEmpty) ...[
              const SizedBox(height: Sp.s12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonal(
                  onPressed: () => unawaited(
                    launchUrl(
                      Uri.parse(AppLinks.portalReferrals),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                  child: Text(
                    open.any((s) => s.owe)
                        ? l10n.settlementsPay
                        : l10n.settlementsOpenPortal,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.settlement});
  final ReferralSettlement settlement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = settlement;
    final amount = Fmt.moneyCents(s.amountCents / 100);
    final when = s.settledAt ?? s.dueAt;
    final whenText = when == null
        ? null
        : s.isSettled
        ? l10n.settlementsSettled(Fmt.dayMonth(when))
        : l10n.settlementsDue(Fmt.dayMonth(when));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Sp.s6),
      child: Row(
        children: [
          Expanded(
            child: BodyText.m(
              s.owe ? l10n.settlementsYouOwe(amount) : l10n.settlementsOwedToYou(amount),
            ),
          ),
          if (whenText != null) BodyText.s(whenText, muted: true),
        ],
      ),
    );
  }
}
