import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/sync/conflict_banner.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/utils/trend_series.dart';
import 'package:hometown_workforce/core/widgets/action_sheets.dart';
import 'package:hometown_workforce/core/widgets/app_fab.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/avatar_tile.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/list_controls.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/core/widgets/skeleton_loader.dart';
import 'package:hometown_workforce/core/widgets/summary_stat_strip.dart';
import 'package:hometown_workforce/features/customers/data/customers_repository.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';
import 'package:hometown_workforce/features/jobs/presentation/job_status_pill.dart';
import 'package:hometown_workforce/features/jobs/presentation/new_job_sheet.dart';

/// The local jobs list (offline CRM). Streams from Drift, with search +
/// status filters (the standard list affordance app-wide). Swipe a row to
/// mark it done. Tap the FAB to add a job. Fully offline, no account needed.
class JobsPage extends ConsumerStatefulWidget {
  const JobsPage({super.key});

  @override
  ConsumerState<JobsPage> createState() => _JobsPageState();
}

enum _Filter { all, active, scheduled, done }

enum _Sort { newest, oldest, scheduledSoon, priceHigh }

class _JobsPageState extends ConsumerState<JobsPage> {
  String _query = '';
  _Filter _filter = _Filter.all;
  // Contractors think "what's next on my schedule", so date is the default.
  _Sort _sort = _Sort.scheduledSoon;

  Future<void> _pickSort() async {
    final l10n = context.l10n;
    final picked = await AppSortSheet.show<_Sort>(
      context,
      title: l10n.sortBy,
      selected: _sort,
      options: [
        SortOption(_Sort.newest, l10n.sortNewest),
        SortOption(_Sort.oldest, l10n.sortOldest),
        SortOption(_Sort.scheduledSoon, l10n.sortScheduledSoon),
        SortOption(_Sort.priceHigh, l10n.sortAmountHigh),
      ],
    );
    if (picked != null && mounted) setState(() => _sort = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final jobs = ref.watch(allJobsProvider);
    final hasData = (jobs.value ?? const []).isNotEmpty;
    return AppPageScaffold(
      title: l10n.jobsTitle,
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
        icon: AppIcons.add,
        tooltip: l10n.jobNew,
        onPressed: () => NewJobSheet.show(context),
      ),
      body: jobs.when(
        loading: _LoadingList.new,
        error: (_, _) => EmptyStateView(
          icon: AppIcons.job,
          title: l10n.errorGeneric,
        ),
        data: (rows) => rows.isEmpty
            ? _Empty(onAdd: () => NewJobSheet.show(context))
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
  final List<Job> rows;
  final String query;
  final _Filter filter;
  final _Sort sort;
  final ValueChanged<String> onQuery;
  final ValueChanged<_Filter> onFilter;

  static double _value(Job j) => j.priceMax ?? j.priceMin ?? 0;

  /// Sort key for "scheduled soonest": dated jobs first (by date), undated last.
  static DateTime _scheduledKey(Job j) =>
      j.scheduledAt ?? DateTime.fromMillisecondsSinceEpoch(8640000000000000);

  List<SummaryStat> _stats(BuildContext context) {
    final l10n = context.l10n;
    final active = rows.where((j) => j.status == JobStatus.inProgress).length;
    final scheduled = rows.where((j) => j.status == JobStatus.scheduled).length;
    final completed = rows.where((j) => j.status == JobStatus.completed).length;
    // Open pipeline = price of jobs not yet completed/cancelled.
    final pipeline = rows
        .where(
          (j) =>
              j.status != JobStatus.completed &&
              j.status != JobStatus.cancelled,
        )
        .fold<double>(0, (s, j) => s + _value(j));
    final trend = monthlyTrend(
      rows,
      date: (j) => j.createdAt,
      value: _value,
    );
    return [
      SummaryStat(label: l10n.jobStatActive, value: '$active'),
      SummaryStat(label: l10n.jobStatScheduled, value: '$scheduled'),
      SummaryStat(
        label: l10n.jobStatPipeline,
        value: Fmt.money(pipeline),
        sparkline: trend,
      ),
      SummaryStat(label: l10n.jobStatCompleted, value: '$completed'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final filtered = rows.where((j) {
      final matchesFilter = switch (filter) {
        _Filter.all => true,
        _Filter.active => j.status == JobStatus.inProgress,
        _Filter.scheduled => j.status == JobStatus.scheduled,
        _Filter.done => j.status == JobStatus.completed,
      };
      return matchesFilter &&
          listMatch(query, [j.serviceTitle, j.address, j.notes]);
    }).toList();
    filtered.sort(
      (a, b) => switch (sort) {
        _Sort.newest => b.createdAt.compareTo(a.createdAt),
        _Sort.oldest => a.createdAt.compareTo(b.createdAt),
        _Sort.scheduledSoon => _scheduledKey(a).compareTo(_scheduledKey(b)),
        _Sort.priceHigh => _value(b).compareTo(_value(a)),
      },
    );

    return Column(
      children: [
        const ConflictBanner(),
        Padding(
          padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s12, Sp.s16, 0),
          child: SummaryStatStrip(stats: _stats(context)),
        ),
        ListControls<_Filter>(
          searchHint: l10n.jobsSearchHint,
          query: query,
          onQuery: onQuery,
          selected: filter,
          onFilter: onFilter,
          filters: [
            (_Filter.all, l10n.commonAll),
            (_Filter.active, l10n.jobFilterActive),
            (_Filter.scheduled, l10n.jobFilterScheduled),
            (_Filter.done, l10n.jobFilterDone),
          ],
        ),
        Expanded(
          child: filtered.isEmpty
              ? DayAgendaEmptyOrSearch(query: query)
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    Sp.s16,
                    Sp.s4,
                    Sp.s16,
                    112,
                  ),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: Sp.s10),
                  itemBuilder: (_, i) => _JobRow(job: filtered[i]),
                ),
        ),
      ],
    );
  }
}

/// Small empty state for a filtered/searched-to-nothing list.
class DayAgendaEmptyOrSearch extends StatelessWidget {
  const DayAgendaEmptyOrSearch({required this.query, super.key});
  final String query;

  @override
  Widget build(BuildContext context) => EmptyStateView(
    icon: AppIcons.search,
    title: query.trim().isEmpty
        ? context.l10n.jobsEmpty
        : context.l10n.listNoMatches,
  );
}

class _JobRow extends ConsumerWidget {
  const _JobRow({required this.job});
  final Job job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final price = Fmt.priceRange(job.priceMin, job.priceMax);
    final when = job.scheduledAt != null
        ? Fmt.dayMonthTime(job.scheduledAt!)
        : context.l10n.jobNoSchedule;
    final done =
        job.status == JobStatus.completed || job.status == JobStatus.cancelled;
    final customer = job.customerId == null
        ? null
        : ref.watch(customerByIdProvider(job.customerId!)).value;
    final customerName = customer == null
        ? null
        : [customer.firstName, customer.lastName ?? ''].join(' ').trim();

    final card = SectionCard(
      onTap: () => context.push('/job/${job.id}'),
      child: Row(
        children: [
          AvatarTile(
            label: customerName?.isNotEmpty == true
                ? customerName!
                : job.serviceTitle,
            size: 44,
          ),
          const SizedBox(width: Sp.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: TitleText.s(job.serviceTitle, maxLines: 2)),
                    const SizedBox(width: Sp.s8),
                    JobStatusPill(job.status),
                  ],
                ),
                const SizedBox(height: Sp.s4),
                BodyText.s(
                  customerName?.isNotEmpty == true
                      ? '$customerName · $when'
                      : when,
                  muted: true,
                  maxLines: 1,
                ),
                if (price != null) ...[
                  const SizedBox(height: Sp.s4),
                  LabelText.m(price, color: context.portal.accentStrong),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    if (done) return card;

    return Dismissible(
      key: ValueKey('job-${job.id}'),
      direction: DismissDirection.startToEnd,
      background: _SwipeDoneBackground(),
      confirmDismiss: (_) async {
        final previous = job;
        final result = await ref.read(jobsRepositoryProvider).markDone(job);
        if (context.mounted && result.isSuccess) {
          unawaited(HapticFeedback.mediumImpact());
          AppSnackBar.success(
            context,
            context.l10n.jobMarkedDone,
            action: SnackBarAction(
              label: context.l10n.commonUndo,
              onPressed: () =>
                  unawaited(ref.read(jobsRepositoryProvider).update(previous)),
            ),
          );
        }
        // Returning false keeps the row; the stream re-renders it as completed.
        return false;
      },
      child: card,
    );
  }
}

class _SwipeDoneBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.only(left: Sp.s24),
      decoration: BoxDecoration(
        color: context.portal.accentSoft,
        borderRadius: BorderRadius.circular(Rd.large),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AppIcons.markDone, color: context.portal.accentStrong),
          const SizedBox(width: Sp.s8),
          LabelText.m(
            context.l10n.commonDone,
            color: context.portal.accentStrong,
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => EmptyStateView(
    icon: AppIcons.job,
    title: context.l10n.jobsTitle,
    message: context.l10n.jobsEmpty,
    steps: [
      context.l10n.jobStep1,
      context.l10n.jobStep2,
      context.l10n.jobStep3,
    ],
    actionLabel: context.l10n.jobNew,
    onAction: onAdd,
  );
}

class _LoadingList extends StatelessWidget {
  const _LoadingList();
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s12, Sp.s16, Sp.s24),
    children: const [
      SkeletonCard(height: 88),
      SkeletonCard(height: 88),
      SkeletonCard(height: 88),
      SkeletonCard(height: 88),
    ],
  );
}
