import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/features/store/data/store_repository.dart';
import 'package:hometown_workforce/features/store/domain/plugin_card.dart';
import 'package:hometown_workforce/features/subscription/data/entitlements_controller.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

/// The add-ons Hometown serves, as the server lists them for this pro: turn a
/// free one on, or buy a paid one and its AI on the pro portal (ADR-05: no
/// third-party app is installed from here). It is the Store tab.
class AddOnsPage extends ConsumerStatefulWidget {
  const AddOnsPage({super.key, this.first});

  /// The add-on a locked tool sent the pro for, shown at the top.
  final String? first;

  @override
  ConsumerState<AddOnsPage> createState() => _AddOnsPageState();
}

class _AddOnsPageState extends ConsumerState<AddOnsPage> {
  late final AppLifecycleListener _lifecycle;
  bool _awayToPay = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _backFromPaying);
  }

  // Back from paying on the website, the store and the home show what was bought.
  void _backFromPaying() {
    if (!_awayToPay) return;
    _awayToPay = false;
    ref.invalidate(storeCatalogProvider);
    unawaited(ref.read(entitlementsControllerProvider.notifier).refresh());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _wentToPay() => _awayToPay = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final catalog = ref.watch(storeCatalogProvider(locale));

    return AppPageScaffold(
      title: l10n.navStore,
      scrollable: false,
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(storeCatalogProvider(locale).future),
        child: catalog.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => _Message(l10n.addOnsLoadFailed),
          data: (all) {
            final cards = _withFirst(all);
            return cards.isEmpty
              ? _Message(l10n.addOnsEmpty)
              : ListView.separated(
                  padding: const EdgeInsets.only(bottom: Sp.s24),
                  itemCount: cards.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: Sp.s12),
                  itemBuilder: (_, i) => i == 0
                      ? BodyText.m(l10n.addOnsSubtitle, muted: true)
                      : _AddOnCard(
                          card: cards[i - 1],
                          locale: locale,
                          onCheckout: _wentToPay,
                        ),
                );
          },
        ),
      ),
    );
  }

  List<PluginCard> _withFirst(List<PluginCard> cards) {
    final first = widget.first;
    if (first == null) return cards;
    return [
      ...cards.where((c) => c.slug == first),
      ...cards.where((c) => c.slug != first),
    ];
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      const SizedBox(height: Sp.s48),
      BodyText.m(text, muted: true, align: TextAlign.center),
    ],
  );
}

class _AddOnCard extends ConsumerStatefulWidget {
  const _AddOnCard({
    required this.card,
    required this.locale,
    required this.onCheckout,
  });

  final PluginCard card;
  final String locale;
  final VoidCallback onCheckout;

  @override
  ConsumerState<_AddOnCard> createState() => _AddOnCardState();
}

class _AddOnCardState extends ConsumerState<_AddOnCard> {
  bool _busy = false;

  String _price(BuildContext context) {
    final card = widget.card;
    final l10n = context.l10n;
    switch (card.plan) {
      case 'every':
        return l10n.addOnsEveryAccount;
      case 'pro':
        return l10n.addOnsPartOfPro;
      case 'workforce':
        return l10n.addOnsPartOfWorkforce;
    }
    if (card.isFree) return l10n.addOnsFree;
    if (card.isOneTime) {
      return card.entitled
          ? l10n.addOnsOwned
          : l10n.addOnsOnce(_money(card.oneTimePriceCents));
    }
    return l10n.addOnsPerMonth(_money(card.monthlyPriceCents));
  }

  String _money(int cents) => NumberFormat.simpleCurrency(
    locale: widget.locale,
    name: widget.card.currency,
  ).format(cents / 100);

  /// Buying happens on the pro portal; the right arrives from Stripe, and the
  /// page refreshes when the pro comes back.
  Future<void> _checkout() async {
    final url = ref.read(storeRepositoryProvider).webPage(widget.card.slug);
    widget.onCheckout();
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!mounted) return;
    final l10n = context.l10n;
    if (opened) {
      AppSnackBar.show(context, l10n.addOnsCheckoutHint);
    } else {
      AppSnackBar.show(context, l10n.addOnsActionFailed, isError: true);
    }
  }

  Future<void> _toggle() async {
    final l10n = context.l10n;
    final card = widget.card;
    final repository = ref.read(storeRepositoryProvider);
    setState(() => _busy = true);
    try {
      if (card.installed) {
        await repository.deactivate(card.slug);
      } else {
        await repository.activate(card.slug);
      }
      ref.invalidate(storeCatalogProvider(widget.locale));
      unawaited(ref.read(entitlementsControllerProvider.notifier).refresh());
      if (mounted) {
        AppSnackBar.success(
          context,
          card.installed
              ? l10n.addOnsTurnedOff(card.name)
              : l10n.addOnsTurnedOn(card.name),
        );
      }
    } on PluginNeedsSubscription catch (e) {
      if (mounted) {
        AppSnackBar.show(
          context,
          l10n.addOnsNeedsSubscription(card.name),
          action: SnackBarAction(
            label: l10n.addOnsSubscribe,
            onPressed: () => unawaited(
              launchUrl(
                Uri.parse(e.webUrl),
                mode: LaunchMode.externalApplication,
              ),
            ),
          ),
        );
      }
    } on Object {
      if (mounted)
        AppSnackBar.show(context, l10n.addOnsActionFailed, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final card = widget.card;
    final credits = NumberFormat.decimalPattern(
      widget.locale,
    ).format(card.includedCredits);

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: TitleText.m(card.name)),
              if (card.installed) LabelText.s(l10n.addOnsOn),
            ],
          ),
          const SizedBox(height: Sp.s4),
          BodyText.s(card.tagline, muted: true),
          const SizedBox(height: Sp.s8),
          BodyText.s(card.description),
          const SizedBox(height: Sp.s12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LabelText.m(_price(context)),
                    if (card.sellsAi && !card.aiEntitled)
                      LabelText.s(
                        l10n.addOnsAiPerMonth(
                          _money(card.aiMonthlyPriceCents),
                        ),
                      ),
                    if (card.includedCredits > 0)
                      LabelText.s(l10n.addOnsCreditsIncluded(credits)),
                  ],
                ),
              ),
              if (card.included && !card.installed)
                LabelText.m(l10n.addOnsIncludedInPlan)
              else if (card.plan == null &&
                  !card.isFree &&
                  !card.entitled &&
                  !card.onSale)
                // No price set yet: nothing to pay, so nothing to press.
                LabelText.m(l10n.addOnsComingSoon)
              else if (card.isOneTime && !card.entitled)
                FilledButton(
                  onPressed: _busy ? null : () => unawaited(_checkout()),
                  child: Text(l10n.addOnsBuy(_money(card.oneTimePriceCents))),
                )
              else if (card.plan != null)
                // A plan's feature: the way in is the plan, bought in the app.
                OutlinedButton(
                  onPressed: () => context.push(
                    '${AppRoutes.paywall.path}?intent=${card.plan == 'workforce' ? 'tier2' : 'tier1'}',
                  ),
                  child: Text(l10n.addOnsSeePlans),
                )
              else if (card.installed)
                OutlinedButton(
                  onPressed: _busy ? null : _toggle,
                  child: Text(l10n.addOnsTurnOff),
                )
              else
                FilledButton(
                  onPressed: _busy ? null : _toggle,
                  child: Text(
                    card.entitled ? l10n.addOnsTurnOn : l10n.addOnsSubscribe,
                  ),
                ),
            ],
          ),
          // A tool bought once sells its AI by the month, once the pro owns it.
          if (card.sellsAi && card.entitled) ...[
            const SizedBox(height: Sp.s8),
            Align(
              alignment: Alignment.centerRight,
              child: card.aiEntitled
                  ? LabelText.s(l10n.addOnsAiOn)
                  : card.aiOnSale
                  ? OutlinedButton(
                      onPressed: () => unawaited(_checkout()),
                      child: Text(l10n.addOnsAddAi),
                    )
                  : LabelText.s(l10n.addOnsComingSoon),
            ),
          ],
        ],
      ),
    );
  }
}
