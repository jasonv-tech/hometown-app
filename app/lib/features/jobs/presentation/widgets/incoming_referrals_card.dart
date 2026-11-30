import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/features/jobs/data/job_referrals_repository.dart';

/// Jobs another pro has handed you, on the screen you actually open.
///
/// Jason, 2 September: "I'm still not sure how to refer jobs." Half of that was
/// that the job he wanted to pass on had no referral button. The other half is
/// here: a pro could SEND a referral from the app and nobody could ANSWER one.
/// Accept and cancel existed on the web portal only, and the push notification
/// deep-linked to the appointment rather than to a decision — so the pro on the
/// receiving end was, in practice, told to go and find a computer.
final incomingReferralsProvider =
    FutureProvider.autoDispose<List<IncomingReferral>>((ref) async {
      final result = await ref.watch(jobReferralsRepositoryProvider).inbox();
      return switch (result) {
        Success(value: final list) => list,
        // A referral inbox that fails is not worth a red banner on the home
        // screen; the card simply does not appear.
        Fail() => const <IncomingReferral>[],
      };
    });

class IncomingReferralsCard extends ConsumerWidget {
  const IncomingReferralsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final referrals = ref.watch(incomingReferralsProvider).value ?? const [];
    if (referrals.isEmpty) return const SizedBox.shrink();

    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: Sp.s12),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(Sp.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.referralInboxTitle(referrals.length),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: Sp.s12),
              for (final r in referrals) ...[
                _ReferralRow(referral: r),
                if (r != referrals.last)
                  Divider(height: Sp.s24, color: scheme.outlineVariant),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ReferralRow extends ConsumerStatefulWidget {
  const _ReferralRow({required this.referral});
  final IncomingReferral referral;

  @override
  ConsumerState<_ReferralRow> createState() => _ReferralRowState();
}

class _ReferralRowState extends ConsumerState<_ReferralRow> {
  bool _busy = false;

  Future<void> _answer({required bool accept}) async {
    setState(() => _busy = true);
    final repo = ref.read(jobReferralsRepositoryProvider);
    final result = accept
        ? await repo.accept(widget.referral.id)
        : await repo.decline(widget.referral.id);

    if (!mounted) return;
    setState(() => _busy = false);

    final l10n = context.l10n;
    switch (result) {
      case Success():
        AppSnackBar.show(
          context,
          accept ? l10n.referralAccepted : l10n.referralDeclined,
        );
        ref.invalidate(incomingReferralsProvider);
      case Fail(failure: final f):
        AppSnackBar.show(context, f.localized(l10n), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.referral;
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final when = r.scheduledAt;
    final subtitle = [
      if (when != null) Fmt.dayMonthTime(when),
      if (r.address != null && r.address!.isNotEmpty) r.address,
    ].whereType<String>().join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(r.serviceTitle, style: theme.textTheme.bodyLarge),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: Sp.s2),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (r.reason != null && r.reason!.isNotEmpty) ...[
          const SizedBox(height: Sp.s4),
          Text(
            r.reason!,
            style: theme.textTheme.bodySmall?.copyWith(
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
        // The cut is read before the job is taken, never after.
        const SizedBox(height: Sp.s4),
        Text(
          r.commissionBps > 0
              ? l10n.referralInboxCommission(r.commissionPercent)
              : l10n.referralInboxNoCommission,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: Sp.s8),
        Row(
          children: [
            TextButton(
              onPressed: _busy ? null : () => unawaited(_answer(accept: false)),
              child: Text(l10n.referralDecline),
            ),
            const SizedBox(width: Sp.s8),
            FilledButton(
              onPressed: _busy ? null : () => unawaited(_answer(accept: true)),
              child: Text(l10n.referralAccept),
            ),
          ],
        ),
      ],
    );
  }
}
