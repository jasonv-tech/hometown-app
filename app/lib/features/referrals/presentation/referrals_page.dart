import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/config/app_links.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/premium_gate.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/core/widgets/skeleton_loader.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

/// The user's real referral code + reward terms from the backend.
class ReferralInfo {
  const ReferralInfo({
    required this.code,
    required this.referredDays,
    required this.rewardDays,
    required this.maxRewards,
    required this.successful,
    required this.pending,
  });

  final String code;
  final int referredDays;
  final int rewardDays;
  final int maxRewards;
  final int successful;
  final int pending;
}

final referralInfoProvider = FutureProvider.autoDispose<ReferralInfo>((
  ref,
) async {
  final res = await ref
      .watch(apiClientProvider)
      .dio
      .get<Map<String, dynamic>>(ApiEndpoints.referral);
  final d = res.data ?? const {};
  return ReferralInfo(
    code: d['code'] as String? ?? '',
    referredDays: (d['referred_free_days'] as num?)?.toInt() ?? 30,
    rewardDays: (d['reward_days'] as num?)?.toInt() ?? 15,
    maxRewards: (d['max_rewards'] as num?)?.toInt() ?? 6,
    successful: (d['successful'] as num?)?.toInt() ?? 0,
    pending: (d['pending'] as num?)?.toInt() ?? 0,
  );
});

/// Invite a pro. Open to any signed-in account, so it's gated at
/// [GateTier.signedIn], not a paid tier. Shows the user's real referral code,
/// a scannable QR, and the reward terms served by the backend.
class ReferralsPage extends ConsumerWidget {
  const ReferralsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AppPageScaffold(
      title: l10n.referralsTitle,
      // _Body / the gate teaser manage their own scrolling.
      scrollable: false,
      padding: EdgeInsets.zero,
      body: PremiumGate(
        tier: GateTier.signedIn,
        next: '/referrals',
        child: _Body(),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final info = ref.watch(referralInfoProvider);

    return info.when(
      loading: () => ListView(
        padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s8, Sp.s16, Sp.s24),
        children: const [
          SkeletonCard(height: 180),
          SizedBox(height: Sp.s16),
          SkeletonCard(height: 120),
          SizedBox(height: Sp.s16),
          SkeletonCard(height: 120),
        ],
      ),
      error: (_, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(Sp.s24),
          child: BodyText.m(l10n.errorGeneric, muted: true),
        ),
      ),
      data: (data) => _content(context, data),
    );
  }

  Widget _content(BuildContext context, ReferralInfo data) {
    final l10n = context.l10n;
    final portal = context.portal;
    final code = data.code;
    final link = AppLinks.referralLink(code);

    return ListView(
      padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s8, Sp.s16, Sp.s24),
      children: [
        Icon(AppIcons.refer, size: 36, color: portal.accent),
        const SizedBox(height: Sp.s12),
        TitleText.l(l10n.referralsTitle),
        const SizedBox(height: Sp.s6),
        BodyText.m(l10n.referralsBody, muted: true),
        const SizedBox(height: Sp.s10),
        BodyText.m(
          l10n.referralsReward(
            data.referredDays,
            data.rewardDays,
            data.maxRewards,
          ),
        ),
        if (data.successful > 0 || data.pending > 0) ...[
          const SizedBox(height: Sp.s8),
          LabelText.s(
            l10n.referralsProgress(data.successful, data.pending),
            uppercase: true,
          ),
        ],
        const SizedBox(height: Sp.s20),
        // QR — scan to join with the code pre-attached.
        SectionCard(
          child: Column(
            children: [
              LabelText.s(l10n.referralsScanTitle, uppercase: true),
              const SizedBox(height: Sp.s12),
              Container(
                padding: const EdgeInsets.all(Sp.s12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(Rd.medium),
                ),
                child: QrImageView(
                  data: link,
                  size: 180,
                  eyeStyle: QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: portal.accentStrong,
                  ),
                  dataModuleStyle: QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: portal.accentStrong,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Sp.s12),
        // The code itself — tap to copy.
        SectionCard(
          onTap: () {
            unawaited(Clipboard.setData(ClipboardData(text: code)));
            unawaited(HapticFeedback.selectionClick());
            AppSnackBar.success(context, l10n.referralsCopied);
          },
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LabelText.s(l10n.referralsYourCode, uppercase: true),
                    const SizedBox(height: Sp.s4),
                    TitleText.m(code, color: portal.accentStrong),
                  ],
                ),
              ),
              Icon(
                AppIcons.attach,
                size: 18,
                color: context.colors.onSurface.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: Sp.s16),
        FilledButton.icon(
          onPressed: () => unawaited(
            SharePlus.instance.share(
              ShareParams(text: '${l10n.referralsBody}\n$link'),
            ),
          ),
          icon: const Icon(AppIcons.share, size: 18),
          label: Text(l10n.referralsShare),
        ),
      ],
    );
  }
}
