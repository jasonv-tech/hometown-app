import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/utils/trend_series.dart';
import 'package:hometown_workforce/core/widgets/action_sheets.dart';
import 'package:hometown_workforce/core/widgets/app_fab.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/confirm_dialog.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/linked_entity_chip.dart';
import 'package:hometown_workforce/core/widgets/list_controls.dart';
import 'package:hometown_workforce/core/widgets/premium_gate.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/core/widgets/skeleton_loader.dart';
import 'package:hometown_workforce/core/widgets/summary_stat_strip.dart';
import 'package:hometown_workforce/features/customers/data/customers_repository.dart';
import 'package:hometown_workforce/features/invoices/data/invoices_repository.dart';
import 'package:hometown_workforce/features/invoices/presentation/invoice_status_pill.dart';

/// The invoices ledger: a KPI header (overdue / outstanding / paid / avg days
/// to pay), search + status filters + sort, and rich rows showing the client,
/// invoice age, and per-row actions. A real accounts-receivable view.
class InvoicesPage extends ConsumerStatefulWidget {
  const InvoicesPage({super.key});

  @override
  ConsumerState<InvoicesPage> createState() => _InvoicesPageState();
}

enum _Filter { all, sent, paid, draft }

enum _Sort { newest, oldest, amountHigh, amountLow }

class _InvoicesPageState extends ConsumerState<InvoicesPage> {
  _Filter _filter = _Filter.all;
  _Sort _sort = _Sort.newest;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final invoices = ref.watch(allInvoicesProvider);
    final customers = ref.watch(allCustomersProvider).value ?? const [];
    final locked = gateReasonFor(ref, GateTier.signedIn) != GateReason.unlocked;

    return AppPageScaffold(
      title: l10n.invoicesTitle,
      scrollable: false,
      padding: EdgeInsets.zero,
      actions: locked
          ? null
          : [
              IconButton(
                icon: const Icon(AppIcons.sort),
                tooltip: l10n.sortBy,
                onPressed: _pickSort,
              ),
            ],
      floatingActionButton: locked
          ? null
          : AppFab(
              icon: AppIcons.add,
              tooltip: l10n.invoiceNew,
              onPressed: () => context.push(AppRoutes.invoiceNew.path),
            ),
      body: locked
          ? const Padding(
              padding: EdgeInsets.all(Sp.s16),
              child:
                  PremiumTeaser(reason: GateReason.needsSignIn, next: '/invoices'),
            )
          : invoices.when(
              loading: _LoadingList.new,
              error: (_, _) => EmptyStateView(
                icon: AppIcons.receipt,
                title: l10n.errorGeneric,
              ),
              data: (rows) => rows.isEmpty
                  ? _Empty(onAdd: () => context.push(AppRoutes.invoiceNew.path))
                  : _buildList(rows, customers),
            ),
    );
  }

  Future<void> _pickSort() async {
    final l10n = context.l10n;
    final picked = await AppSortSheet.show<_Sort>(
      context,
      title: l10n.sortBy,
      selected: _sort,
      options: [
        SortOption(_Sort.newest, l10n.sortNewest),
        SortOption(_Sort.oldest, l10n.sortOldest),
        SortOption(_Sort.amountHigh, l10n.sortAmountHigh),
        SortOption(_Sort.amountLow, l10n.sortAmountLow),
      ],
    );
    if (picked != null && mounted) setState(() => _sort = picked);
  }

  Widget _buildList(List<Invoice> rows, List<Customer> customers) {
    final l10n = context.l10n;
    final nameById = {for (final c in customers) c.id: _fullName(c)};

    // --- KPIs over the full set (not the filtered view) ---
    double sumWhere(bool Function(Invoice) test) => rows
        .where(test)
        .fold<double>(0, (s, i) => s + i.totalCents / 100);
    final overdue = sumWhere((i) => i.status == InvoiceStatus.overdue);
    final outstanding = sumWhere((i) =>
        i.status == InvoiceStatus.sent || i.status == InvoiceStatus.overdue);
    final paid = sumWhere((i) => i.status == InvoiceStatus.paid);
    final avgDays = _avgDaysToPay(rows);
    // Collected-revenue trend: paid invoices by when they were paid.
    final paidTrend = monthlyTrend(
      rows.where((i) => i.status == InvoiceStatus.paid && i.paidAt != null),
      date: (i) => i.paidAt!,
      value: (i) => i.totalCents / 100,
    );

    final stats = <SummaryStat>[
      SummaryStat(
        label: l10n.invoiceStatOverdue,
        value: Fmt.money(overdue),
        tone: overdue > 0 ? context.colors.error : null,
      ),
      SummaryStat(label: l10n.invoiceFilterOutstanding, value: Fmt.money(outstanding)),
      SummaryStat(
        label: l10n.invoiceFilterPaid,
        value: Fmt.money(paid),
        sparkline: paidTrend,
      ),
      SummaryStat(
        label: l10n.invoiceStatAvgDays,
        value: avgDays == null ? '—' : l10n.invoiceStatDays(avgDays),
      ),
    ];

    // --- filter + search + sort ---
    final list = rows.where((i) {
      final byFilter = switch (_filter) {
        _Filter.all => true,
        _Filter.sent => i.status == InvoiceStatus.sent ||
            i.status == InvoiceStatus.overdue,
        _Filter.paid => i.status == InvoiceStatus.paid,
        _Filter.draft => i.status == InvoiceStatus.draft,
      };
      if (!byFilter) return false;
      if (_query.trim().isEmpty) return true;
      final q = _query.toLowerCase();
      final name = (nameById[i.customerId] ?? '').toLowerCase();
      final amount = (i.totalCents / 100).toStringAsFixed(2);
      return name.contains(q) ||
          amount.contains(q) ||
          '#${i.id}'.contains(q);
    }).toList();
    list.sort((a, b) => switch (_sort) {
          _Sort.newest => b.createdAt.compareTo(a.createdAt),
          _Sort.oldest => a.createdAt.compareTo(b.createdAt),
          _Sort.amountHigh => b.totalCents.compareTo(a.totalCents),
          _Sort.amountLow => a.totalCents.compareTo(b.totalCents),
        });

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s12, Sp.s16, 0),
          child: SummaryStatStrip(stats: stats),
        ),
        ListControls<_Filter>(
          searchHint: l10n.invoiceSearchHint,
          query: _query,
          onQuery: (q) => setState(() => _query = q),
          selected: _filter,
          onFilter: (f) => setState(() => _filter = f),
          filters: [
            (_Filter.all, l10n.commonAll),
            (_Filter.sent, l10n.invoiceFilterOutstanding),
            (_Filter.paid, l10n.invoiceFilterPaid),
            (_Filter.draft, l10n.invoiceFilterDraft),
          ],
        ),
        Expanded(
          child: list.isEmpty
              ? EmptyStateView(
                  icon: AppIcons.receipt,
                  title: l10n.invoicesTitle,
                  message: l10n.invoicesEmpty,
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s4, Sp.s16, 96),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: Sp.s10),
                  itemBuilder: (_, i) => _InvoiceRow(
                    invoice: list[i],
                    customerName: nameById[list[i].customerId],
                    onActions: () => _rowActions(list[i]),
                  ),
                ),
        ),
      ],
    );
  }

  Future<void> _rowActions(Invoice inv) async {
    final l10n = context.l10n;
    final repo = ref.read(invoicesRepositoryProvider);
    await RowActionMenu.show(context, [
      if (inv.status != InvoiceStatus.paid)
        RowAction(
          label: l10n.commonEdit,
          icon: AppIcons.edit,
          onTap: () => context.push('/invoice/${inv.id}/edit'),
        ),
      if (inv.status != InvoiceStatus.paid)
        RowAction(
          label: l10n.invoiceMarkPaid,
          icon: AppIcons.check,
          onTap: () => unawaited(repo.markPaid(inv)),
        ),
      if (inv.status != InvoiceStatus.draft)
        RowAction(
          label: l10n.invoiceActionResend,
          icon: AppIcons.send,
          onTap: () => unawaited(repo.send(inv)),
        ),
      RowAction(
        label: l10n.invoiceActionDuplicate,
        icon: AppIcons.copy,
        onTap: () async {
          await repo.duplicate(inv);
          if (mounted) AppSnackBar.success(context, l10n.invoiceDuplicated);
        },
      ),
      RowAction(
        label: l10n.invoiceActionCopyNumber,
        icon: AppIcons.copy,
        onTap: () async {
          await Clipboard.setData(ClipboardData(text: '#${inv.id}'));
          if (mounted) AppSnackBar.success(context, l10n.invoiceNumberCopied);
        },
      ),
      RowAction(
        label: l10n.invoiceActionDelete,
        icon: AppIcons.delete,
        destructive: true,
        onTap: () => unawaited(_confirmDelete(inv)),
      ),
    ]);
  }

  Future<void> _confirmDelete(Invoice inv) async {
    final l10n = context.l10n;
    final ok = await ConfirmDialog.show(
      context,
      title: l10n.invoiceDeleteConfirmTitle,
      message: l10n.invoiceDeleteConfirmBody,
      confirmLabel: l10n.commonDelete,
      destructive: true,
    );
    if (ok != true) return;
    await ref.read(invoicesRepositoryProvider).delete(inv);
    if (mounted) AppSnackBar.success(context, l10n.invoiceDeleted);
  }

  static String _fullName(Customer c) =>
      [c.firstName, c.lastName].where((s) => s != null && s.isNotEmpty).join(' ');

  /// Average days between sent and paid, across paid invoices that have both.
  static int? _avgDaysToPay(List<Invoice> rows) {
    final spans = <int>[];
    for (final i in rows) {
      if (i.paidAt != null && i.sentAt != null) {
        spans.add(i.paidAt!.difference(i.sentAt!).inDays);
      }
    }
    if (spans.isEmpty) return null;
    return (spans.reduce((a, b) => a + b) / spans.length).round();
  }
}

class _InvoiceRow extends StatelessWidget {
  const _InvoiceRow({
    required this.invoice,
    required this.customerName,
    required this.onActions,
  });
  final Invoice invoice;
  final String? customerName;
  final VoidCallback onActions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final overdueDays = invoice.status == InvoiceStatus.overdue &&
            invoice.sentAt != null
        ? DateTime.now().difference(invoice.sentAt!).inDays
        : null;
    final dateLabel = invoice.paidAt != null
        ? '${l10n.invoicePaidOn} · ${Fmt.dayMonth(invoice.paidAt!)}'
        : invoice.sentAt != null
            ? '${l10n.invoiceSentOn} · ${Fmt.dayMonth(invoice.sentAt!)}'
            : Fmt.dayMonth(invoice.createdAt);

    final invoiceNo = '#${invoice.id.toString().padLeft(4, '0')}';

    return SectionCard(
      onTap: () => context.push('/invoice/${invoice.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top line: folio number on the left, status + actions on the right.
          Row(
            children: [
              Expanded(child: LabelText.s(invoiceNo)),
              InvoiceStatusPill(invoice.status),
              SizedBox(
                width: 36,
                height: 36,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  icon: const Icon(AppIcons.more, size: 20),
                  tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
                  onPressed: onActions,
                ),
              ),
            ],
          ),
          const SizedBox(height: Sp.s2),
          // Headline amount.
          TitleText.l(Fmt.moneyCents(invoice.totalCents / 100)),
          const SizedBox(height: Sp.s4),
          // Date + overdue badge on one muted line.
          Row(
            children: [
              BodyText.s(dateLabel, muted: true),
              if (overdueDays != null && overdueDays > 0) ...[
                const SizedBox(width: Sp.s8),
                BodyText.s(
                  '· ${l10n.invoiceOverdueDays(overdueDays)}',
                  color: context.colors.error,
                ),
              ],
            ],
          ),
          if (customerName != null && customerName!.isNotEmpty) ...[
            const SizedBox(height: Sp.s10),
            LinkedEntityChip.customer(
              name: customerName!,
              id: invoice.customerId!,
            ),
          ],
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return EmptyStateView(
      icon: AppIcons.receipt,
      title: l10n.invoicesTitle,
      message: l10n.invoicesEmpty,
      steps: [
        l10n.invoiceStep1,
        l10n.invoiceStep2,
        l10n.invoiceStep3,
      ],
      actionLabel: l10n.invoiceNew,
      onAction: onAdd,
    );
  }
}

class _LoadingList extends StatelessWidget {
  const _LoadingList();
  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s12, Sp.s16, Sp.s24),
        children: const [SkeletonCard(), SkeletonCard(), SkeletonCard()],
      );
}
