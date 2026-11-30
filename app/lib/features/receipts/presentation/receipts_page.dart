import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/utils/time_window.dart';
import 'package:hometown_workforce/core/utils/trend_series.dart';
import 'package:hometown_workforce/core/widgets/action_sheets.dart';
import 'package:hometown_workforce/core/widgets/app_fab.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/confirm_dialog.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/list_controls.dart';
import 'package:hometown_workforce/core/widgets/photo_viewer.dart';
import 'package:hometown_workforce/core/widgets/premium_gate.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/core/widgets/summary_stat_strip.dart';
import 'package:hometown_workforce/features/receipts/data/receipts_repository.dart';
import 'package:hometown_workforce/features/receipts/presentation/capture_receipt_page.dart';
import 'package:hometown_workforce/features/receipts/presentation/widgets/receipt_photo.dart';
import 'package:share_plus/share_plus.dart';

/// The receipts list — search + date-window filters (app-standard). The total
/// header and the CSV export both recompute from the filtered subset, so what
/// you export is exactly what you see. The FAB opens the on-device OCR capture.
class ReceiptsPage extends ConsumerStatefulWidget {
  const ReceiptsPage({super.key});

  @override
  ConsumerState<ReceiptsPage> createState() => _ReceiptsPageState();
}

enum _Sort { newest, oldest, highest, lowest }

class _ReceiptsPageState extends ConsumerState<ReceiptsPage> {
  String _query = '';
  TimeWindow _window = TimeWindow.all;
  _Sort _sort = _Sort.newest;

  Future<void> _pickSort() async {
    final l10n = context.l10n;
    final picked = await AppSortSheet.show<_Sort>(
      context,
      title: l10n.sortBy,
      selected: _sort,
      options: [
        SortOption(_Sort.newest, l10n.sortNewest),
        SortOption(_Sort.oldest, l10n.sortOldest),
        SortOption(_Sort.highest, l10n.sortAmountHigh),
        SortOption(_Sort.lowest, l10n.sortAmountLow),
      ],
    );
    if (picked != null && mounted) setState(() => _sort = picked);
  }

  /// KPI strip: this-month spend, this-year spend, receipt count, top vendor.
  List<SummaryStat> _stats(List<Receipt> rows) {
    final l10n = context.l10n;
    final now = DateTime.now();
    double sumWhere(bool Function(Receipt) t) => rows
        .where(t)
        .fold<double>(0, (s, r) => s + (r.totalCents ?? 0) / 100);
    final month = sumWhere(
      (r) => r.capturedAt.year == now.year && r.capturedAt.month == now.month,
    );
    final year = sumWhere((r) => r.capturedAt.year == now.year);
    // Top vendor by spend.
    final byVendor = <String, double>{};
    for (final r in rows) {
      final v = r.vendor?.trim();
      if (v != null && v.isNotEmpty) {
        byVendor[v] = (byVendor[v] ?? 0) + (r.totalCents ?? 0) / 100;
      }
    }
    var topVendor = '—';
    if (byVendor.isNotEmpty) {
      topVendor = byVendor.entries
          .reduce((a, b) => a.value >= b.value ? a : b)
          .key;
    }
    final trend = monthlyTrend(
      rows,
      date: (r) => r.capturedAt,
      value: (r) => (r.totalCents ?? 0) / 100,
    );
    return [
      SummaryStat(
        label: l10n.receiptStatMonth,
        value: Fmt.money(month),
        sparkline: trend,
      ),
      SummaryStat(label: l10n.receiptStatYear, value: Fmt.money(year)),
      SummaryStat(label: l10n.receiptStatCount, value: '${rows.length}'),
      SummaryStat(label: l10n.receiptStatTopVendor, value: topVendor),
    ];
  }

  void _capture() {
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const CaptureReceiptPage()),
      ),
    );
  }

  Future<void> _exportCsv(List<Receipt> rows) async {
    final csv = StringBuffer('date,vendor,total\n');
    for (final r in rows) {
      final vendor = (r.vendor ?? '').replaceAll('"', "'");
      final total = r.totalCents == null
          ? ''
          : (r.totalCents! / 100).toStringAsFixed(2);
      csv.writeln('${r.capturedAt.toIso8601String()},"$vendor",$total');
    }
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            utf8.encode(csv.toString()),
            mimeType: 'text/csv',
            name: 'receipts.csv',
          ),
        ],
        fileNameOverrides: ['receipts.csv'],
      ),
    );
  }

  List<Receipt> _apply(List<Receipt> rows) {
    final list = rows
        .where((r) =>
            _window.contains(r.capturedAt) &&
            listMatch(
                _query, [r.vendor, r.category, Fmt.dayMonth(r.capturedAt)]))
        .toList();
    list.sort((a, b) => switch (_sort) {
          _Sort.newest => b.capturedAt.compareTo(a.capturedAt),
          _Sort.oldest => a.capturedAt.compareTo(b.capturedAt),
          _Sort.highest =>
            (b.totalCents ?? 0).compareTo(a.totalCents ?? 0),
          _Sort.lowest => (a.totalCents ?? 0).compareTo(b.totalCents ?? 0),
        });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final receipts = ref.watch(allReceiptsProvider);
    final all = receipts.value ?? const <Receipt>[];
    // Productivity, or Receipt Scanner bought on its own (Jason, 7 Nov). Anon
    // → "sign in", anyone else → the store — no FAB / actions while locked.
    final gate = toolGateFor(ref, 'receipts');
    final locked = gate != GateReason.unlocked;
    return AppPageScaffold(
      title: l10n.receiptsTitle,
      scrollable: false,
      padding: EdgeInsets.zero,
      actions: [
        if (!locked && all.isNotEmpty) ...[
          IconButton(
            icon: const Icon(AppIcons.sort),
            tooltip: l10n.sortBy,
            onPressed: _pickSort,
          ),
          IconButton(
            icon: const Icon(AppIcons.share),
            tooltip: l10n.commonExportCsv,
            onPressed: () => unawaited(_exportCsv(_apply(all))),
          ),
        ],
      ],
      floatingActionButton: locked
          ? null
          : AppFab(
              icon: AppIcons.camera,
              tooltip: l10n.receiptCapture,
              onPressed: _capture,
            ),
      body: locked
          ? Padding(
              padding: const EdgeInsets.all(Sp.s16),
              child: PremiumTeaser(reason: gate, next: '/receipts', tool: 'receipts'),
            )
          : receipts.when(
        loading: () => const SizedBox.shrink(),
        error: (_, _) => EmptyStateView(
          icon: AppIcons.receipt,
          title: l10n.errorGeneric,
        ),
        data: (rows) => rows.isEmpty
            ? EmptyStateView(
                icon: AppIcons.receipt,
                title: l10n.receiptsTitle,
                message: l10n.receiptsEmpty,
                steps: [
                  l10n.receiptStep1,
                  l10n.receiptStep2,
                  l10n.receiptStep3,
                ],
                actionLabel: l10n.receiptCapture,
                onAction: _capture,
              )
            : Column(
                children: [
                  Padding(
                    padding:
                        const EdgeInsets.fromLTRB(Sp.s16, Sp.s12, Sp.s16, 0),
                    child: SummaryStatStrip(stats: _stats(rows)),
                  ),
                  ListControls<TimeWindow>(
                    searchHint: l10n.receiptsSearchHint,
                    query: _query,
                    onQuery: (q) => setState(() => _query = q),
                    selected: _window,
                    onFilter: (w) => setState(() => _window = w),
                    filters: TimeWindow.filters(l10n),
                  ),
                  Expanded(child: _List(rows: _apply(rows))),
                ],
              ),
      ),
    );
  }
}

class _List extends ConsumerWidget {
  const _List({required this.rows});
  final List<Receipt> rows;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (rows.isEmpty) {
      return EmptyStateView(
        icon: AppIcons.search,
        title: context.l10n.listNoMatches,
      );
    }
    final totalCents = rows.fold<double>(
      0,
      (sum, r) => sum + (r.totalCents ?? 0),
    );
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s4, Sp.s16, 112),
      itemCount: rows.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: Sp.s10),
      itemBuilder: (_, index) {
        if (index == 0) {
          return SectionCard(
            tonal: true,
            child: Row(
              children: [
                Expanded(
                  child: LabelText.m(
                    context.l10n.commonTotal,
                    uppercase: true,
                  ),
                ),
                const SizedBox(width: Sp.s8),
                Flexible(
                  child: TitleText.m(
                    Fmt.moneyCents(totalCents / 100),
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          );
        }
        final i = index - 1;
        final r = rows[i];
        final subtitle = [
          Fmt.dayMonth(r.capturedAt),
          if (r.category != null && r.category!.isNotEmpty) r.category!,
        ].join(' · ');
        return Dismissible(
          key: ValueKey('receipt-${r.id}'),
          direction: DismissDirection.endToStart,
          background: const _DeleteBackground(),
          onDismissed: (_) =>
              unawaited(ref.read(receiptsRepositoryProvider).delete(r)),
          child: SectionCard(
            onTap: () => unawaited(context.push('/receipt/${r.id}')),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => _viewPhoto(context, r),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(Rd.small),
                    child: ReceiptPhoto(receipt: r, width: 44, height: 44),
                  ),
                ),
                const SizedBox(width: Sp.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TitleText.s(
                        r.vendor ?? context.l10n.receiptVendor,
                        maxLines: 1,
                      ),
                      BodyText.s(subtitle, muted: true, maxLines: 1),
                    ],
                  ),
                ),
                if (r.totalCents != null) ...[
                  const SizedBox(width: Sp.s8),
                  Flexible(
                    child: TitleText.s(
                      Fmt.moneyCents(r.totalCents! / 100),
                      maxLines: 1,
                    ),
                  ),
                ],
                IconButton(
                  icon: const Icon(AppIcons.more, size: 20),
                  tooltip:
                      MaterialLocalizations.of(context).moreButtonTooltip,
                  onPressed: () => unawaited(_rowActions(context, ref, r)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _viewPhoto(BuildContext context, Receipt r) {
    final image = receiptPhotoProvider(r);
    if (image != null) unawaited(PhotoViewer.show(context, [image]));
  }

  Future<void> _rowActions(
    BuildContext context,
    WidgetRef ref,
    Receipt r,
  ) async {
    final l10n = context.l10n;
    await RowActionMenu.show(context, [
      RowAction(
        label: l10n.receiptViewPhoto,
        icon: AppIcons.receipt,
        onTap: () => _viewPhoto(context, r),
      ),
      RowAction(
        label: l10n.invoiceActionDelete,
        icon: AppIcons.delete,
        destructive: true,
        onTap: () async {
          final ok = await ConfirmDialog.show(
            context,
            title: l10n.receiptDeleteConfirmTitle,
            message: l10n.receiptDeleteConfirmBody,
            confirmLabel: l10n.commonDelete,
            destructive: true,
          );
          if (ok != true) return;
          await ref.read(receiptsRepositoryProvider).delete(r);
          if (context.mounted) AppSnackBar.success(context, l10n.receiptDeleted);
        },
      ),
    ]);
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) => Container(
    alignment: Alignment.centerRight,
    padding: const EdgeInsets.only(right: Sp.s20),
    decoration: BoxDecoration(
      color: context.colors.errorContainer,
      borderRadius: BorderRadius.circular(Rd.large),
    ),
    child: Icon(AppIcons.close, color: context.colors.onErrorContainer),
  );
}
