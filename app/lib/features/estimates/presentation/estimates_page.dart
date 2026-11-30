import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/features/estimates/data/estimate_price.dart';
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
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/list_controls.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/core/widgets/skeleton_loader.dart';
import 'package:hometown_workforce/core/widgets/summary_stat_strip.dart';
import 'package:hometown_workforce/features/estimates/data/estimates_repository.dart';
import 'package:hometown_workforce/features/estimates/presentation/estimate_status_pill.dart';

/// The estimates list — search + status filters (app-standard). The FAB opens
/// the AI photo estimator (S-01).
class EstimatesPage extends ConsumerStatefulWidget {
  const EstimatesPage({super.key});

  @override
  ConsumerState<EstimatesPage> createState() => _EstimatesPageState();
}

enum _Filter { all, draft, sent, accepted, expired }

enum _Sort { newest, oldest, priceHigh, priceLow }

class _EstimatesPageState extends ConsumerState<EstimatesPage> {
  String _query = '';
  _Filter _filter = _Filter.all;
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
        SortOption(_Sort.priceHigh, l10n.sortAmountHigh),
        SortOption(_Sort.priceLow, l10n.sortAmountLow),
      ],
    );
    if (picked != null && mounted) setState(() => _sort = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final estimates = ref.watch(allEstimatesProvider);
    final hasData = (estimates.value ?? const []).isNotEmpty;
    return AppPageScaffold(
      title: l10n.estimatesTitle,
      scrollable: false,
      padding: EdgeInsets.zero,
      actions: hasData
          ? [
              IconButton(
                icon: const Icon(AppIcons.sort),
                tooltip: l10n.sortBy,
                onPressed: _pickSort,
              ),
            ]
          : null,
      floatingActionButton: AppFab(
        icon: AppIcons.camera,
        tooltip: l10n.estimatorTitle,
        onPressed: () => context.push(AppRoutes.estimateNew.path),
      ),
      body: estimates.when(
        loading: _LoadingList.new,
        error: (_, _) => EmptyStateView(
          icon: AppIcons.quote,
          title: l10n.errorGeneric,
        ),
        data: (rows) => rows.isEmpty
            ? _Empty(onAdd: () => context.push(AppRoutes.estimateNew.path))
            : _Body(
                rows: rows,
                query: _query,
                filter: _filter,
                sort: _sort,
                onQuery: (q) => setState(() => _query = q),
                onFilter: (f) => setState(() => _filter = f),
              ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.rows,
    required this.query,
    required this.filter,
    required this.sort,
    required this.onQuery,
    required this.onFilter,
  });
  final List<Estimate> rows;
  final String query;
  final _Filter filter;
  final _Sort sort;
  final ValueChanged<String> onQuery;
  final ValueChanged<_Filter> onFilter;

  static double _value(Estimate e) =>
      e.quotedTotal ?? e.priceMax ?? e.priceMin ?? 0;

  List<SummaryStat> _stats(BuildContext context) {
    final l10n = context.l10n;
    double sumWhere(bool Function(Estimate) t) =>
        rows.where(t).fold<double>(0, (s, e) => s + _value(e));
    final pipeline = sumWhere((e) =>
        e.status == EstimateStatus.sent || e.status == EstimateStatus.draft);
    final won = sumWhere((e) => e.status == EstimateStatus.accepted);
    final decided = rows
        .where((e) =>
            e.status == EstimateStatus.accepted ||
            e.status == EstimateStatus.expired)
        .length;
    final acceptedCount =
        rows.where((e) => e.status == EstimateStatus.accepted).length;
    final winRate = decided == 0 ? null : (acceptedCount / decided * 100).round();
    final wonTrend = monthlyTrend(
      rows.where((e) => e.status == EstimateStatus.accepted),
      date: (e) => e.createdAt,
      value: _value,
    );
    return [
      SummaryStat(label: l10n.estimateStatPipeline, value: Fmt.money(pipeline)),
      SummaryStat(
        label: l10n.estimateStatWon,
        value: Fmt.money(won),
        sparkline: wonTrend,
      ),
      SummaryStat(
        label: l10n.estimateStatWinRate,
        value: winRate == null ? '—' : '$winRate%',
      ),
      SummaryStat(label: l10n.estimateStatCount, value: '${rows.length}'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final filtered = rows.where((e) {
      final byStatus = filter == _Filter.all || e.status.name == filter.name;
      return byStatus && listMatch(query, [e.serviceTitle]);
    }).toList();
    filtered.sort((a, b) => switch (sort) {
          _Sort.newest => b.createdAt.compareTo(a.createdAt),
          _Sort.oldest => a.createdAt.compareTo(b.createdAt),
          _Sort.priceHigh => _value(b).compareTo(_value(a)),
          _Sort.priceLow => _value(a).compareTo(_value(b)),
        });
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s12, Sp.s16, 0),
          child: SummaryStatStrip(stats: _stats(context)),
        ),
        ListControls<_Filter>(
          searchHint: l10n.estimatesSearchHint,
          query: query,
          onQuery: onQuery,
          selected: filter,
          onFilter: onFilter,
          filters: [
            (_Filter.all, l10n.commonAll),
            (_Filter.draft, l10n.estimateStatusDraft),
            (_Filter.sent, l10n.estimateStatusSent),
            (_Filter.accepted, l10n.estimateStatusAccepted),
            (_Filter.expired, l10n.estimateStatusExpired),
          ],
        ),
        Expanded(
          child: filtered.isEmpty
              ? EmptyStateView(icon: AppIcons.search, title: l10n.listNoMatches)
              : _List(rows: filtered),
        ),
      ],
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.rows});
  final List<Estimate> rows;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s4, Sp.s16, 112),
      itemCount: rows.length,
      separatorBuilder: (_, _) => const SizedBox(height: Sp.s10),
      itemBuilder: (_, i) {
        final e = rows[i];
        final price = e.priceLabel;
        return SectionCard(
          onTap: () => context.push('/estimate/${e.id}'),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: TitleText.s(e.serviceTitle)),
                        const SizedBox(width: Sp.s8),
                        EstimateStatusPill(e.status),
                      ],
                    ),
                    const SizedBox(height: Sp.s4),
                    BodyText.s(
                      price == null
                          ? Fmt.dayMonth(e.createdAt)
                          : '$price · ${Fmt.dayMonth(e.createdAt)}',
                      muted: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => EmptyStateView(
    icon: AppIcons.quote,
    title: context.l10n.estimatesTitle,
    message: context.l10n.estimatesEmpty,
    steps: [
      context.l10n.estimateStep1,
      context.l10n.estimateStep2,
      context.l10n.estimateStep3,
    ],
    actionLabel: context.l10n.estimatorTitle,
    onAction: onAdd,
  );
}

class _LoadingList extends StatelessWidget {
  const _LoadingList();
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s12, Sp.s16, Sp.s24),
    children: const [
      SkeletonCard(),
      SkeletonCard(),
      SkeletonCard(),
    ],
  );
}
