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
import 'package:hometown_workforce/core/widgets/premium_gate.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/core/widgets/summary_stat_strip.dart';
import 'package:hometown_workforce/features/mileage/data/mileage_repository.dart';
import 'package:hometown_workforce/features/mileage/domain/mileage_deduction.dart';
import 'package:hometown_workforce/features/mileage/presentation/new_mileage_sheet.dart';
import 'package:share_plus/share_plus.dart';

/// The mileage log list — search + date-window filters (app-standard). The
/// total header and CSV export both recompute from the filtered subset. The
/// FAB logs a manual trip.
class MileagePage extends ConsumerStatefulWidget {
  const MileagePage({super.key});

  @override
  ConsumerState<MileagePage> createState() => _MileagePageState();
}

enum _Sort { newest, oldest, longest, shortest }

class _MileagePageState extends ConsumerState<MileagePage> {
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
        SortOption(_Sort.longest, l10n.sortMilesHigh),
        SortOption(_Sort.shortest, l10n.sortMilesLow),
      ],
    );
    if (picked != null && mounted) setState(() => _sort = picked);
  }

  Future<void> _exportCsv(List<MileageLog> rows) async {
    final csv = StringBuffer('date,miles,notes\n');
    for (final m in rows) {
      final notes = (m.notes ?? '').replaceAll('"', "'");
      csv.writeln(
        '${m.startedAt.toIso8601String()},${m.miles.toStringAsFixed(1)},"$notes"',
      );
    }
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            utf8.encode(csv.toString()),
            mimeType: 'text/csv',
            name: 'mileage.csv',
          ),
        ],
        fileNameOverrides: ['mileage.csv'],
      ),
    );
  }

  /// KPI strip over the full log set: this year's deductible $ (the headline
  /// value of tracking miles), total miles, trip count, and average trip.
  List<SummaryStat> _stats(List<MileageLog> rows) {
    final l10n = context.l10n;
    final year = DateTime.now().year;
    final yearMiles = rows
        .where((m) => m.startedAt.year == year)
        .fold<double>(0, (s, m) => s + m.miles);
    final totalMiles = rows.fold<double>(0, (s, m) => s + m.miles);
    final avg = rows.isEmpty ? 0.0 : totalMiles / rows.length;
    final trend = monthlyTrend(
      rows,
      date: (m) => m.startedAt,
      value: (m) => m.miles,
    );
    return [
      SummaryStat(
        label: l10n.mileageStatDeduction,
        value: Fmt.money(MileageDeduction.forMiles(yearMiles)),
        sparkline: trend,
      ),
      SummaryStat(
        label: l10n.mileageStatYearMiles,
        value: '${yearMiles.toStringAsFixed(0)} mi',
      ),
      SummaryStat(label: l10n.mileageStatTrips, value: '${rows.length}'),
      SummaryStat(
        label: l10n.mileageStatAvg,
        value: '${avg.toStringAsFixed(1)} mi',
      ),
    ];
  }

  List<MileageLog> _apply(List<MileageLog> rows) {
    final list = rows
        .where((m) =>
            _window.contains(m.startedAt) &&
            listMatch(_query, [m.notes, m.purpose, Fmt.dayMonth(m.startedAt)]))
        .toList();
    list.sort((a, b) => switch (_sort) {
          _Sort.newest => b.startedAt.compareTo(a.startedAt),
          _Sort.oldest => a.startedAt.compareTo(b.startedAt),
          _Sort.longest => b.miles.compareTo(a.miles),
          _Sort.shortest => a.miles.compareTo(b.miles),
        });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mileage = ref.watch(allMileageProvider);
    final all = mileage.value ?? const <MileageLog>[];
    // Productivity, or Mileage Log bought on its own (Jason, 7 Nov). Anon →
    // "sign in", anyone else → the store — no FAB / actions while locked.
    final gate = toolGateFor(ref, 'mileage');
    final locked = gate != GateReason.unlocked;
    return AppPageScaffold(
      title: l10n.mileageTitle,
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
              icon: AppIcons.add,
              tooltip: l10n.mileageNew,
              onPressed: () => NewMileageSheet.show(context),
            ),
      body: locked
          ? Padding(
              padding: const EdgeInsets.all(Sp.s16),
              child: PremiumTeaser(reason: gate, next: '/mileage', tool: 'mileage'),
            )
          : mileage.when(
        loading: () => const SizedBox.shrink(),
        error: (_, _) => EmptyStateView(
          icon: AppIcons.mileage,
          title: l10n.errorGeneric,
        ),
        data: (rows) => rows.isEmpty
            ? EmptyStateView(
                icon: AppIcons.mileage,
                title: l10n.mileageTitle,
                message: l10n.mileageEmpty,
                steps: [
                  l10n.mileageStep1,
                  l10n.mileageStep2,
                  l10n.mileageStep3,
                ],
                actionLabel: l10n.mileageNew,
                onAction: () => NewMileageSheet.show(context),
              )
            : Column(
                children: [
                  Padding(
                    padding:
                        const EdgeInsets.fromLTRB(Sp.s16, Sp.s12, Sp.s16, 0),
                    child: SummaryStatStrip(stats: _stats(rows)),
                  ),
                  ListControls<TimeWindow>(
                    searchHint: l10n.mileageSearchHint,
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
  final List<MileageLog> rows;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (rows.isEmpty) {
      return EmptyStateView(
        icon: AppIcons.search,
        title: context.l10n.listNoMatches,
      );
    }
    final totalMiles = rows.fold<double>(0, (sum, m) => sum + m.miles);
    final l10n = context.l10n;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s4, Sp.s16, 112),
      itemCount: rows.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: Sp.s10),
      itemBuilder: (_, index) {
        if (index == 0) {
          // Filtered total + its deductible value.
          return SectionCard(
            tonal: true,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LabelText.m(l10n.commonTotal, uppercase: true),
                      BodyText.s(
                        '${l10n.mileageDeductionLabel} '
                        '${Fmt.money(MileageDeduction.forMiles(totalMiles))}',
                        muted: true,
                      ),
                    ],
                  ),
                ),
                TitleText.m('${totalMiles.toStringAsFixed(1)} mi'),
              ],
            ),
          );
        }
        final i = index - 1;
        final m = rows[i];
        final label = (m.purpose != null && m.purpose!.isNotEmpty)
            ? m.purpose!
            : (m.notes ?? '');
        final duration = _durationLabel(m);
        return _dismissible(
          context,
          ref,
          m,
          SectionCard(
            onTap: () => context.push('/mileage/${m.id}'),
            child: Row(
              children: [
                Icon(AppIcons.mileage, size: 20, color: context.portal.accent),
                const SizedBox(width: Sp.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TitleText.s(
                                '${m.miles.toStringAsFixed(1)} mi',
                                maxLines: 1),
                          ),
                          const SizedBox(width: Sp.s8),
                          Flexible(
                            child: BodyText.s(
                              Fmt.money(MileageDeduction.forMiles(m.miles)),
                              color: context.portal.accent,
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: Sp.s2),
                      BodyText.s(
                        [
                          Fmt.dayMonth(m.startedAt),
                          ?duration,
                        ].join(' · '),
                        muted: true,
                      ),
                      if (label.isNotEmpty) ...[
                        const SizedBox(height: Sp.s2),
                        BodyText.s(label, muted: true, maxLines: 1),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(AppIcons.more, size: 20),
                  tooltip:
                      MaterialLocalizations.of(context).moreButtonTooltip,
                  onPressed: () => unawaited(_rowActions(context, ref, m)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static String? _durationLabel(MileageLog m) {
    if (m.endedAt == null) return null;
    final mins = m.endedAt!.difference(m.startedAt).inMinutes;
    if (mins <= 0) return null;
    if (mins < 60) return '$mins min';
    final h = mins ~/ 60;
    final r = mins % 60;
    return r == 0 ? '${h}h' : '${h}h ${r}m';
  }

  Future<void> _rowActions(
    BuildContext context,
    WidgetRef ref,
    MileageLog m,
  ) async {
    final l10n = context.l10n;
    await RowActionMenu.show(context, [
      RowAction(
        label: l10n.commonEdit,
        icon: AppIcons.edit,
        onTap: () => NewMileageSheet.show(context, existing: m),
      ),
      RowAction(
        label: l10n.invoiceActionDelete,
        icon: AppIcons.delete,
        destructive: true,
        onTap: () async {
          final ok = await ConfirmDialog.show(
            context,
            title: l10n.mileageDeleteConfirmTitle,
            message: l10n.mileageDeleteConfirmBody,
            confirmLabel: l10n.commonDelete,
            destructive: true,
          );
          if (ok != true) return;
          await ref.read(mileageRepositoryProvider).delete(m);
          if (context.mounted) AppSnackBar.success(context, l10n.mileageDeleted);
        },
      ),
    ]);
  }

  Widget _dismissible(
    BuildContext context,
    WidgetRef ref,
    MileageLog m,
    Widget child,
  ) {
    return Dismissible(
      key: ValueKey('mileage-${m.id}'),
      direction: DismissDirection.endToStart,
      background: const _DeleteBackground(),
      onDismissed: (_) =>
          unawaited(ref.read(mileageRepositoryProvider).delete(m)),
      child: child,
    );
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
