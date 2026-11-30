import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/list_controls.dart';
import 'package:hometown_workforce/core/widgets/number_ticker.dart';
import 'package:hometown_workforce/core/widgets/premium_gate.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/features/earnings/presentation/widgets/referral_payments_card.dart';
import 'package:hometown_workforce/features/invoices/data/invoices_repository.dart';

/// Tier-2 earnings dashboard: paid revenue over a selected window with the
/// outstanding balance and an invoice count. Computed entirely from local
/// invoices, so it works offline. Gated — non-Workforce contractors see the
/// upgrade teaser instead.
class EarningsPage extends ConsumerStatefulWidget {
  const EarningsPage({super.key});

  @override
  ConsumerState<EarningsPage> createState() => _EarningsPageState();
}

class _EarningsPageState extends ConsumerState<EarningsPage> {
  _Window _window = _Window.month;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppPageScaffold(
      title: l10n.earningsTitle,
      scrollable: false,
      padding: EdgeInsets.zero,
      body: PremiumGate(
        tool: 'earnings',
        next: '/earnings',
        child: _Body(window: _window, onWindow: (w) => setState(() => _window = w)),
      ),
    );
  }
}

enum _Window { today, week, month, year, all }

class _Body extends ConsumerWidget {
  const _Body({required this.window, required this.onWindow});
  final _Window window;
  final ValueChanged<_Window> onWindow;

  DateTime _since(DateTime now) => switch (window) {
        _Window.today => DateTime(now.year, now.month, now.day),
        _Window.week =>
          DateTime(now.year, now.month, now.day).subtract(
            Duration(days: now.weekday % 7),
          ),
        _Window.month => DateTime(now.year, now.month),
        _Window.year => DateTime(now.year),
        _Window.all => DateTime(1970),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final invoices =
        ref.watch(allInvoicesProvider).value ?? const <Invoice>[];
    final now = DateTime.now();
    final since = _since(now);

    final paid = invoices.where((i) =>
        i.status == InvoiceStatus.paid &&
        i.paidAt != null &&
        !i.paidAt!.isBefore(since));
    final paidTotal = paid.fold<double>(0, (s, i) => s + i.totalCents) / 100;
    final paidCount = paid.length;
    final outstanding = invoices
            .where((i) => i.status == InvoiceStatus.sent)
            .fold<double>(0, (s, i) => s + i.totalCents) /
        100;
    final avg = paidCount == 0 ? 0.0 : paidTotal / paidCount;

    return ListView(
      padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s8, Sp.s16, Sp.s24),
      children: [
        ListControls<_Window>(
          showSearch: false,
          searchHint: '',
          query: '',
          onQuery: (_) {},
          selected: window,
          onFilter: onWindow,
          filters: [
            (_Window.today, l10n.earningsToday),
            (_Window.week, l10n.earningsWeek),
            (_Window.month, l10n.earningsMonth),
            (_Window.year, l10n.earningsYear),
            (_Window.all, l10n.earningsAllTime),
          ],
        ),
        const SizedBox(height: Sp.s4),
        // Hero paid figure.
        SectionCard(
          tonal: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LabelText.s(l10n.earningsPaid, uppercase: true),
              const SizedBox(height: Sp.s4),
              NumberTicker(
                Fmt.money(paidTotal),
                style: context.textStyles.displayMedium?.copyWith(
                  color: context.portal.accentStrong,
                ),
              ),
              const SizedBox(height: Sp.s2),
              BodyText.s(l10n.earningsJobsPaid(paidCount), muted: true),
            ],
          ),
        ),
        const SizedBox(height: Sp.s12),
        Row(
          children: [
            Expanded(
              child: _Stat(
                label: l10n.earningsOutstanding,
                value: Fmt.money(outstanding),
              ),
            ),
            const SizedBox(width: Sp.s12),
            Expanded(
              child: _Stat(
                label: l10n.earningsAvgInvoice,
                value: Fmt.money(avg),
              ),
            ),
          ],
        ),
        if (paidCount == 0) ...[
          const SizedBox(height: Sp.s24),
          EmptyStateView(icon: AppIcons.price, title: l10n.earningsEmpty),
        ],
        const ReferralPaymentsCard(),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LabelText.s(label, uppercase: true),
            const SizedBox(height: Sp.s4),
            TitleText.m(value),
          ],
        ),
      );
}
