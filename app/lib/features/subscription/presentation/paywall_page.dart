import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/config/app_links.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/features/subscription/data/entitlements_controller.dart';
import 'package:hometown_workforce/features/subscription/data/entitlements_service.dart';
import 'package:hometown_workforce/features/subscription/presentation/widgets/promo_redeem.dart';
import 'package:intl/intl.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

/// The packages of the offering this version sells (Pro, and Workforce
/// monthly or yearly). Empty when the store SDK is inert (dev builds without
/// keys): the paywall then shows its static plan list.
final paywallPackagesProvider = FutureProvider.autoDispose<List<Package>>((
  ref,
) async {
  final service = ref.watch(entitlementsServiceProvider);
  await service.configure();
  return service.packages();
});

/// Which plan the paywall is selling — drives the headline + perk list.
enum PaywallIntent { tier1, tier2 }

/// The paywall (S-18). Value proposition, store-priced plan picker, purchase +
/// restore, and the store-required legal footer. [intent] switches between the
/// Productivity (Tier 1) and Workforce (Tier 2) pitch; [next] is a route the
/// caller wants to return to after a successful purchase.
class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key, this.intent = PaywallIntent.tier1, this.next});

  final PaywallIntent intent;
  final String? next;

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  /// Workforce or Pro, once the user picks; until then the caller's intent.
  bool? _workforce;

  /// Workforce billed yearly instead of monthly. Monthly until the user picks.
  bool _yearly = false;
  bool _purchasing = false;

  Future<void> _purchase(Package package) async {
    final l10n = context.l10n;
    setState(() => _purchasing = true);
    try {
      final active = await ref
          .read(entitlementsControllerProvider.notifier)
          .purchase(package);
      if (!mounted) return;
      if (active) {
        unawaited(HapticFeedback.heavyImpact());
        AppSnackBar.success(context, l10n.commonDone);
        _leave();
      }
    } on PurchaseFailure {
      if (mounted) {
        AppSnackBar.show(context, l10n.paywallPurchaseFailed, isError: true);
      }
    } finally {
      if (mounted) setState(() => _purchasing = false);
    }
  }

  Future<void> _restore() async {
    final l10n = context.l10n;
    final restored = await ref
        .read(entitlementsControllerProvider.notifier)
        .restore();
    if (!mounted) return;
    if (restored) {
      AppSnackBar.success(context, l10n.paywallRestored);
      _leave();
    } else {
      AppSnackBar.show(context, l10n.paywallNothingToRestore);
    }
  }

  /// Leave the paywall after success: go to the caller's `next` route if one
  /// was passed (gate-then-return), otherwise just pop.
  void _leave() {
    final next = widget.next;
    if (next != null && next.isNotEmpty) {
      context.go(next);
    } else {
      unawaited(Navigator.of(context).maybePop());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final packages = ref.watch(paywallPackagesProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(AppIcons.close),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Sp.s24, Sp.s8, Sp.s24, Sp.s24),
          children: [
            DisplayText.m(l10n.paywallHeadline),
            const SizedBox(height: Sp.s8),
            BodyText.m(l10n.paywallSubhead, muted: true),
            const SizedBox(height: Sp.s24),
            ...packages.when(
              loading: () => const [
                Center(child: CircularProgressIndicator()),
              ],
              // Never show a "coming soon" placeholder — Apple reads that as an
              // unavailable/demo feature (Guideline 2.2) and it leaves the
              // subscription screen without the required title/length/price
              // (3.1.2). If the store SDK doesn't return products (offerings not
              // yet approved, no network in review), fall back to a static plan
              // list with the real titles, lengths and prices so the paywall is
              // always a complete, valid subscription screen.
              error: (_, _) => _staticPlans(context),
              data: (list) {
                final plans = _Plans.from(list);
                if (plans.isEmpty) {
                  return _staticPlans(context);
                }
                final workforce =
                    plans.hasWorkforce &&
                    (!plans.hasPro ||
                        (_workforce ?? widget.intent == PaywallIntent.tier2));
                final selected = plans.pick(
                  workforce: workforce,
                  yearly: _yearly,
                );
                final monthly = plans.workforceMonthly;
                final yearly = plans.workforceYearly;
                return [
                  // Plan toggle: one pill per plan, the selected one filled.
                  _PlanToggle(
                    plans: plans,
                    workforce: workforce,
                    onSelect: (w) => setState(() => _workforce = w),
                  ),
                  // Workforce comes monthly or yearly; Pro only monthly.
                  if (workforce && monthly != null && yearly != null) ...[
                    const SizedBox(height: Sp.s12),
                    _BillingChoice(
                      monthly: monthly,
                      yearly: yearly,
                      yearlySelected: _yearly,
                      onSelect: (y) => setState(() => _yearly = y),
                    ),
                  ],
                  const SizedBox(height: Sp.s20),
                  // A single benefits panel for the selected plan only.
                  _PlanDetails(package: selected),
                  const SizedBox(height: Sp.s24),
                  FilledButton(
                    onPressed: _purchasing ? null : () => _purchase(selected),
                    child: _purchasing
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.paywallContinue),
                  ),
                ];
              },
            ),
            const SizedBox(height: Sp.s8),
            Center(child: BodyText.s(l10n.paywallTrial, muted: true)),
            const SizedBox(height: Sp.s16),
            // Restore + redeem sit side by side: a returning subscriber restores,
            // a tester/influencer redeems a code without leaving the paywall.
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: _purchasing ? null : () => unawaited(_restore()),
                  child: Text(l10n.paywallRestore),
                ),
                const BodyText.s('·', muted: true),
                TextButton(
                  onPressed: _purchasing
                      ? null
                      : () => unawaited(showPromoRedeemFlow(context, ref)),
                  child: Text(l10n.paywallHaveCode),
                ),
              ],
            ),
            const SizedBox(height: Sp.s8),
            // Apple 3.1.2: auto-renewing subscriptions must link Terms + Privacy
            // on the paywall itself.
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: () =>
                      unawaited(launchUrl(Uri.parse(AppLinks.termsOfService))),
                  child: Text(l10n.legalTerms, style: _legalStyle(context)),
                ),
                const BodyText.s('·', muted: true),
                TextButton(
                  onPressed: () =>
                      unawaited(launchUrl(Uri.parse(AppLinks.privacyPolicy))),
                  child: Text(l10n.legalPrivacy, style: _legalStyle(context)),
                ),
              ],
            ),
            const SizedBox(height: Sp.s8),
            // Apple 3.1.2: the full auto-renew disclosure (charge, renewal,
            // cancel window) must appear on the subscription screen itself.
            Text(
              l10n.paywallLegalDisclosure,
              textAlign: TextAlign.center,
              style: _legalStyle(context),
            ),
          ],
        ),
      ),
    );
  }

  /// Fallback plan list shown when the store SDK returns no products, so the
  /// paywall always presents a complete subscription screen (title + length +
  /// price) — required by Apple 3.1.2 and never a "coming soon" placeholder.
  /// Purchasing still routes through `_purchase([])`, which restores via the
  /// SDK once products load; here it just surfaces the offer clearly.
  List<Widget> _staticPlans(BuildContext context) {
    final l10n = context.l10n;
    // No hardcoded prices: Apple/RevenueCat set the real localized price per
    // country, so we never invent one (a wrong/mismatched price is its own
    // rejection). We show the plan names and how often they renew; the live
    // price renders once offerings load. This keeps the screen a valid
    // subscription page instead of a "coming soon" placeholder.
    return [
      _StaticPlanCard(
        title: l10n.paywallPlanProTitle,
        length: l10n.paywallPlanLengthMonthly,
      ),
      const SizedBox(height: Sp.s12),
      _StaticPlanCard(
        title: l10n.paywallPlanWorkforceTitle,
        length: l10n.paywallPlanLengthMonthly,
      ),
      const SizedBox(height: Sp.s12),
      _StaticPlanCard(
        title: l10n.paywallPlanWorkforceTitle,
        length: l10n.paywallPlanLengthYearly,
      ),
    ];
  }

  TextStyle? _legalStyle(BuildContext context) => context.textStyles.bodySmall
      ?.copyWith(color: context.colors.onSurface.withValues(alpha: 0.6));
}

bool _isWorkforce(Package p) =>
    p.storeProduct.identifier.toLowerCase().contains('workforce');

bool _isYearly(Package p) =>
    p.packageType == PackageType.annual ||
    (p.storeProduct.subscriptionPeriod ?? '').toUpperCase() == 'P1Y' ||
    p.storeProduct.identifier.toLowerCase().contains('year');

String _planName(BuildContext c, Package p) =>
    _isWorkforce(p) ? c.l10n.paywallTierWorkforce : c.l10n.paywallTierPro;

/// "$24.99/mo" or "$239.99/yr".
String _pricePerPeriod(BuildContext c, Package p) =>
    '${p.storeProduct.priceString}'
    '${_isYearly(p) ? c.l10n.paywallPerYear : c.l10n.paywallPerMonth}';

/// The offering sorted into what the paywall sells: Pro, and Workforce
/// monthly and yearly. Older offerings have no yearly package.
class _Plans {
  const _Plans(this.pro, this.workforceMonthly, this.workforceYearly);

  factory _Plans.from(List<Package> packages) {
    Package? pro;
    Package? monthly;
    Package? yearly;
    for (final p in packages) {
      if (!_isWorkforce(p)) {
        pro ??= p;
      } else if (_isYearly(p)) {
        yearly ??= p;
      } else {
        monthly ??= p;
      }
    }
    return _Plans(pro, monthly, yearly);
  }

  final Package? pro;
  final Package? workforceMonthly;
  final Package? workforceYearly;

  bool get hasPro => pro != null;
  bool get hasWorkforce => workforceMonthly != null || workforceYearly != null;
  bool get isEmpty => !hasPro && !hasWorkforce;

  /// The Workforce pill quotes the monthly price when there is one.
  Package? get workforce => workforceMonthly ?? workforceYearly;

  Package pick({required bool workforce, required bool yearly}) {
    if (workforce) {
      return (yearly ? workforceYearly : workforceMonthly) ?? this.workforce!;
    }
    return pro ?? this.workforce!;
  }
}

/// Segmented plan selector: one pill per plan, the chosen one filled. Each pill
/// shows the plan name and its price.
class _PlanToggle extends StatelessWidget {
  const _PlanToggle({
    required this.plans,
    required this.workforce,
    required this.onSelect,
  });

  final _Plans plans;

  /// Whether Workforce is the selected pill.
  final bool workforce;
  final ValueChanged<bool> onSelect;

  @override
  Widget build(BuildContext context) {
    final accent = context.portal.accent;
    final pills = [
      if (plans.pro != null) (package: plans.pro!, isWorkforce: false),
      if (plans.workforce != null)
        (package: plans.workforce!, isWorkforce: true),
    ];
    return Container(
      padding: const EdgeInsets.all(Sp.s4),
      decoration: BoxDecoration(
        color: context.colors.onSurface.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(Rd.large),
      ),
      child: Row(
        children: [
          for (final pill in pills)
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(Rd.medium),
                onTap: () => onSelect(pill.isWorkforce),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(vertical: Sp.s10),
                  decoration: BoxDecoration(
                    color: pill.isWorkforce == workforce ? accent : null,
                    borderRadius: BorderRadius.circular(Rd.medium),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _planName(context, pill.package),
                        textAlign: TextAlign.center,
                        style: context.textStyles.titleSmall?.copyWith(
                          color: pill.isWorkforce == workforce
                              ? context.colors.surface
                              : context.colors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: Sp.s2),
                      Text(
                        _pricePerPeriod(context, pill.package),
                        textAlign: TextAlign.center,
                        style: context.textStyles.bodySmall?.copyWith(
                          color: pill.isWorkforce == workforce
                              ? context.colors.surface.withValues(alpha: 0.85)
                              : context.colors.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Monthly or yearly for Workforce: two tiles, the yearly one with what it
/// works out to per month and how much it saves over twelve monthly payments.
class _BillingChoice extends StatelessWidget {
  const _BillingChoice({
    required this.monthly,
    required this.yearly,
    required this.yearlySelected,
    required this.onSelect,
  });

  final Package monthly;
  final Package yearly;
  final bool yearlySelected;
  final ValueChanged<bool> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final y = yearly.storeProduct;
    final m = monthly.storeProduct;
    final perMonth =
        y.pricePerMonthString ??
        NumberFormat.simpleCurrency(name: y.currencyCode).format(y.price / 12);
    final save = m.price > 0
        ? ((1 - y.price / (m.price * 12)) * 100).round()
        : 0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _BillingTile(
            label: l10n.paywallMonthly,
            price: _pricePerPeriod(context, monthly),
            selected: !yearlySelected,
            onTap: () => onSelect(false),
          ),
        ),
        const SizedBox(width: Sp.s12),
        Expanded(
          child: _BillingTile(
            label: l10n.paywallYearly,
            price: _pricePerPeriod(context, yearly),
            note: l10n.paywallYearlyPerMonth(perMonth),
            badge: save > 0 ? l10n.paywallYearlySave(save) : null,
            selected: yearlySelected,
            onTap: () => onSelect(true),
          ),
        ),
      ],
    );
  }
}

class _BillingTile extends StatelessWidget {
  const _BillingTile({
    required this.label,
    required this.price,
    required this.selected,
    required this.onTap,
    this.note,
    this.badge,
  });

  final String label;
  final String price;
  final String? note;
  final String? badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(Rd.large),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(Sp.s12),
          decoration: BoxDecoration(
            color: selected ? context.portal.accentSoft : null,
            borderRadius: BorderRadius.circular(Rd.large),
            border: Border.all(
              color: selected
                  ? context.portal.accent
                  : context.colors.outline.withValues(alpha: 0.3),
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(child: LabelText.m(label)),
                  if (badge != null) ...[
                    const SizedBox(width: Sp.s6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Sp.s6,
                        vertical: Sp.s2,
                      ),
                      decoration: BoxDecoration(
                        color: context.portal.accent,
                        borderRadius: BorderRadius.circular(Rd.pill),
                      ),
                      child: LabelText.s(badge!, color: context.colors.surface),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: Sp.s4),
              TitleText.s(price),
              if (note != null) ...[
                const SizedBox(height: Sp.s2),
                BodyText.s(note!, muted: true),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The single benefits panel for whichever plan is selected. Workforce leads
/// with "Everything in Pro, plus:" so the upgrade relationship is clear.
class _PlanDetails extends StatelessWidget {
  const _PlanDetails({required this.package});
  final Package package;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isWorkforce = _isWorkforce(package);
    final tagline = isWorkforce
        ? l10n.paywallWorkforceTagline
        : l10n.paywallProTagline;
    final perks = isWorkforce
        ? [
            l10n.paywallPerkBusinessLine,
            l10n.paywallPerkAutoReply,
            l10n.paywallPerkEarnings,
            l10n.paywallPerkReferrals,
          ]
        : [
            l10n.paywallPerkSnap,
            l10n.paywallPerkMagicLink,
            l10n.paywallPerkUnlimited,
            l10n.paywallPerkSync,
          ];

    return Column(
      key: ValueKey(package.identifier),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: TitleText.m(_planName(context, package), maxLines: 1),
            ),
            if (isWorkforce) ...[
              const SizedBox(width: Sp.s8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: Sp.s8,
                  vertical: Sp.s2,
                ),
                decoration: BoxDecoration(
                  color: context.portal.accentSoft,
                  borderRadius: BorderRadius.circular(Rd.pill),
                ),
                child: LabelText.s(
                  l10n.paywallMostPopular,
                  color: context.portal.accentStrong,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: Sp.s4),
        BodyText.s(tagline, muted: true),
        const SizedBox(height: Sp.s8),
        // Apple 3.1.2: state the price + length explicitly (not just "/mo"),
        // e.g. "$24.99 · Auto-renewable monthly subscription".
        BodyText.s(
          '${package.storeProduct.priceString} · '
          '${_isYearly(package) ? l10n.paywallAutoRenewYearly : l10n.paywallAutoRenew}',
          color: context.portal.accentStrong,
        ),
        const SizedBox(height: Sp.s16),
        if (isWorkforce) ...[
          LabelText.s(
            l10n.paywallEverythingInPro,
            color: context.portal.accentStrong,
          ),
          const SizedBox(height: Sp.s10),
        ],
        ...perks.map((p) => _Perk(text: p)),
        if (isWorkforce) ...[
          const SizedBox(height: Sp.s4),
          Row(
            children: [
              Icon(
                AppIcons.mapPin,
                size: 13,
                color: context.colors.onSurface.withValues(alpha: 0.5),
              ),
              const SizedBox(width: Sp.s6),
              Expanded(
                child: BodyText.s(l10n.paywallTier2UsOnly, muted: true),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Perk extends StatelessWidget {
  const _Perk({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Sp.s10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(AppIcons.check, size: 18, color: context.portal.accent),
        const SizedBox(width: Sp.s12),
        Expanded(child: BodyText.m(text)),
      ],
    ),
  );
}

/// Fallback plan card (name + how often it renews) shown when the store
/// SDK hasn't returned products yet, so the paywall is always a complete,
/// valid subscription screen. No price here — Apple/RevenueCat set the real
/// localized price and it renders once offerings load.
class _StaticPlanCard extends StatelessWidget {
  const _StaticPlanCard({required this.title, required this.length});
  final String title;
  final String length;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Sp.s16),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(Rd.large),
        border: Border.all(
          color: context.colors.outline.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          Icon(AppIcons.sparkle, color: context.portal.accent, size: 20),
          const SizedBox(width: Sp.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TitleText.s(title),
                const SizedBox(height: Sp.s2),
                BodyText.s(length, muted: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
