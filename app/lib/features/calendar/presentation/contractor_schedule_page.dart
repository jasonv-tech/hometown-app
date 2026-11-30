import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/theme/app_colors.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_fab.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/app_text_field.dart';
import 'package:hometown_workforce/core/widgets/day_timeline.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/month_grid.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/core/widgets/skeleton_loader.dart';
import 'package:hometown_workforce/core/widgets/summary_stat_strip.dart';
import 'package:hometown_workforce/core/widgets/week_calendar.dart';
import 'package:hometown_workforce/features/availability/data/availability_repository.dart';
import 'package:hometown_workforce/features/availability/data/contractor_calendar_api.dart';
import 'package:hometown_workforce/features/availability/domain/availability.dart';
import 'package:hometown_workforce/features/calendar/presentation/agenda_view_mode.dart';
import 'package:hometown_workforce/features/calendar/presentation/widgets/week_grid.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';
import 'package:hometown_workforce/features/jobs/presentation/job_status_color.dart';
import 'package:hometown_workforce/features/jobs/presentation/job_status_pill.dart';
import 'package:hometown_workforce/features/jobs/presentation/new_job_sheet.dart';
import 'package:hometown_workforce/features/schedule/data/appointments_api.dart';
import 'package:uuid/uuid.dart';

/// K-04: the contractor's calendar. A swipeable week strip on top (busy days
/// dotted) with the selected day's jobs below in time order — the modern
/// agenda pattern. Jobs without a date get a persistent "No date yet" card so
/// nothing silently disappears.
class ContractorSchedulePage extends ConsumerStatefulWidget {
  const ContractorSchedulePage({this.initialDay, super.key});

  /// Optional day to open on (deep-link from the home week strip).
  final DateTime? initialDay;

  @override
  ConsumerState<ContractorSchedulePage> createState() =>
      _ContractorSchedulePageState();
}

class _ContractorSchedulePageState
    extends ConsumerState<ContractorSchedulePage> {
  late DateTime _selected = widget.initialDay == null
      ? _todayDate()
      : DateTime(
          widget.initialDay!.year,
          widget.initialDay!.month,
          widget.initialDay!.day,
        );
  late DateTime _visibleMonth = DateTime(_selected.year, _selected.month);

  /// Status filter: empty = show all. Otherwise only the selected statuses.
  final Set<JobStatus> _statusFilter = {};
  final _searchCtrl = TextEditingController();
  String _query = '';
  bool _searching = false;
  bool _onlyOverlaps = false;

  /// Week-grid multi-select: a toolbar toggle enters the mode, then taps pick
  /// jobs for a bulk action.
  bool _selectMode = false;
  final Set<int> _selectedJobs = {};

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Drag a job block to a new day/time on the week grid → reschedule it there.
  ///
  /// A booked job's time is its appointment's, and the job sync does not move
  /// an appointment, so dropping one here used to write the new time on the
  /// phone, say "Rescheduled", and snap back to the old day on the next sync
  /// (reproduced 14 October after Jason's "I cant reschedule jobs"). A booked
  /// job moves through the same door as the swipe in Messages: the server
  /// checks the hour, tells the customer, and only then does the card move.
  Future<void> _rescheduleTo(Job job, DateTime newStart) async {
    if (job.scheduledAt == newStart) return;
    final appointmentId = job.appointmentRemoteId;
    if (appointmentId != null) {
      final moved = await ref
          .read(appointmentsApiProvider)
          .reschedule(appointmentId, newStart);
      if (!mounted) return;
      final refusal = moved.fold<String?>(
        (_) => null,
        (f) => f.localizedForScheduling(context.l10n),
      );
      if (refusal != null) {
        AppSnackBar.show(context, refusal, isError: true);
        return;
      }
    }
    await ref
        .read(jobsRepositoryProvider)
        .update(job.copyWith(scheduledAt: Value(newStart)));
    if (mounted) {
      AppSnackBar.success(
        context,
        '${context.l10n.jobRescheduled} · ${Fmt.dayMonthTime(newStart)}',
      );
    }
  }

  /// Drag across empty week-grid slots → either block the range off, or put a
  /// personal appointment there. Both make the contractor unavailable; a named
  /// one shows what it is, so a Thursday afternoon isn't just a red hole.
  Future<void> _blockOff(
    DateTime start,
    DateTime end,
    Availability availability,
  ) async {
    final choice = await showModalBottomSheet<_BlockChoice>(
      context: context,
      builder: (sheetContext) => _BlockOffSheet(start: start, end: end),
    );
    if (choice == null || !mounted) return;

    final slot = BusySlot(
      start: start,
      end: end,
      id: const Uuid().v4(),
      kind: choice.kind,
      reason: choice.title,
    );
    await _saveSlots(availability, [...availability.busySlots, slot]);
    if (!mounted) return;
    AppSnackBar.show(
      context,
      choice.kind == BusyKind.personal
          ? context.l10n.calendarPersonalAdded
          : context.l10n.scheduleTimeBlocked,
    );
  }

  /// Tap a red band → free that time, with an Undo so a mis-tap is harmless.
  Future<void> _unblock(BusySlot slot, Availability availability) async {
    final rest = _without(availability.busySlots, slot);
    await _saveSlots(availability, rest);
    if (!mounted) return;
    AppSnackBar.show(
      context,
      context.l10n.scheduleTimeUnblocked,
      action: SnackBarAction(
        label: context.l10n.commonUndo,
        onPressed: () => unawaited(_saveSlots(availability, [...rest, slot])),
      ),
    );
  }

  /// Tap an orange personal appointment → rename or delete it.
  Future<void> _editPersonal(BusySlot slot, Availability availability) async {
    final result = await showModalBottomSheet<_PersonalEdit>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => _EditPersonalSheet(slot: slot),
    );
    if (result == null || !mounted) return;

    final rest = _without(availability.busySlots, slot);
    if (result.delete) {
      await _saveSlots(availability, rest);
      if (!mounted) return;
      AppSnackBar.show(
        context,
        context.l10n.calendarPersonalRemoved,
        action: SnackBarAction(
          label: context.l10n.commonUndo,
          onPressed: () => unawaited(_saveSlots(availability, [...rest, slot])),
        ),
      );
      return;
    }
    await _saveSlots(availability, [
      ...rest,
      slot.copyWith(reason: result.title),
    ]);
  }

  /// Drag a personal appointment to a new day/time. Keeps its length, the same
  /// way rescheduling a job keeps its duration.
  Future<void> _movePersonal(
    BusySlot slot,
    DateTime newStart,
    Availability availability,
  ) async {
    final length = slot.end.difference(slot.start);
    final moved = slot.copyWith(start: newStart, end: newStart.add(length));
    await _saveSlots(availability, [
      ..._without(availability.busySlots, slot),
      moved,
    ]);
  }

  Future<void> _saveSlots(Availability availability, List<BusySlot> slots) =>
      ref
          .read(availabilityRepositoryProvider)
          .save(availability.copyWith(busySlots: slots));

  /// Every slot except [slot]. Matched by id when it has one — the list is
  /// rebuilt from JSON on every read, so identity only holds within a build,
  /// and an edited slot is a different object entirely.
  static List<BusySlot> _without(List<BusySlot> slots, BusySlot slot) => [
    for (final b in slots)
      if (slot.id != null
          ? b.id != slot.id
          : !(identical(b, slot) ||
                (b.start == slot.start && b.end == slot.end)))
        b,
  ];

  void _toggleJobSelect(Job job) => setState(() {
    _selectedJobs.contains(job.id)
        ? _selectedJobs.remove(job.id)
        : _selectedJobs.add(job.id);
  });

  void _toggleSelectMode() => setState(() {
    _selectMode = !_selectMode;
    if (!_selectMode) _selectedJobs.clear();
  });

  /// Mark every selected job done at once, then leave select mode.
  Future<void> _bulkMarkDone(List<Job> weekJobs) async {
    final repo = ref.read(jobsRepositoryProvider);
    final picked = weekJobs.where((j) => _selectedJobs.contains(j.id)).toList();
    for (final j in picked) {
      await repo.markDone(j);
    }
    if (!mounted) return;
    setState(() {
      _selectMode = false;
      _selectedJobs.clear();
    });
    AppSnackBar.success(context, context.l10n.jobMarkedDone);
  }

  void _select(DateTime d) => setState(() {
    _selected = d;
    _visibleMonth = DateTime(d.year, d.month);
    _onlyOverlaps = false;
  });

  void _toggleStatus(JobStatus s) => setState(() {
    _statusFilter.contains(s) ? _statusFilter.remove(s) : _statusFilter.add(s);
  });

  bool _matches(Job j) {
    if (_statusFilter.isNotEmpty && !_statusFilter.contains(j.status)) {
      return false;
    }
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return j.serviceTitle.toLowerCase().contains(q) ||
        (j.address ?? '').toLowerCase().contains(q) ||
        (j.notes ?? '').toLowerCase().contains(q);
  }

  /// Ids of jobs whose scheduled window intersects another's on the same day.
  /// A cancelled job never conflicts. Duration falls back to 60 minutes.
  static Set<int> _overlaps(List<Job> dayJobs) {
    final live = dayJobs
        .where((j) => j.scheduledAt != null && j.status != JobStatus.cancelled)
        .toList();
    final hit = <int>{};
    for (var i = 0; i < live.length; i++) {
      final aStart = live[i].scheduledAt!;
      final aEnd = aStart.add(
        Duration(minutes: live[i].durationMinutes ?? 60),
      );
      for (var k = i + 1; k < live.length; k++) {
        final bStart = live[k].scheduledAt!;
        final bEnd = bStart.add(
          Duration(minutes: live[k].durationMinutes ?? 60),
        );
        if (aStart.isBefore(bEnd) && bStart.isBefore(aEnd)) {
          hit
            ..add(live[i].id)
            ..add(live[k].id);
        }
      }
    }
    return hit;
  }

  static DateTime _todayDate() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// The next scheduled job or appointment from now, across both sources.
  static DateTime? _nextUpcoming(List<Job> jobs, List<CalendarEvent> events) {
    final now = DateTime.now();
    final times = <DateTime>[
      for (final j in jobs)
        // Work already finished is never "next up", even if a contractor
        // closed it out ahead of its slot.
        if (j.scheduledAt != null &&
            j.scheduledAt!.isAfter(now) &&
            j.status != JobStatus.completed)
          j.scheduledAt!,
      for (final e in events)
        if (e.start.isAfter(now)) e.start,
    ]..sort();
    return times.isEmpty ? null : times.first;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final jobs = ref.watch(scheduleJobsProvider);
    final viewMode = ref.watch(agendaViewModeProvider);
    return AppPageScaffold(
      title: l10n.calendarTitle,
      scrollable: false,
      padding: EdgeInsets.zero,
      actions: [
        // Multi-select toggle — only on the week grid, where blocks are tapped.
        if (viewMode == AgendaViewMode.week)
          IconButton(
            tooltip: l10n.scheduleSelectJobs,
            isSelected: _selectMode,
            icon: Icon(_selectMode ? AppIcons.close : AppIcons.check),
            onPressed: _toggleSelectMode,
          ),
        IconButton(
          tooltip: l10n.commonSearch,
          icon: Icon(_searching ? AppIcons.close : AppIcons.search),
          onPressed: () => setState(() {
            _searching = !_searching;
            if (!_searching) {
              _searchCtrl.clear();
              _query = '';
            }
          }),
        ),
        IconButton(
          tooltip: l10n.availabilityTitle,
          icon: const Icon(AppIcons.schedule),
          onPressed: () =>
              unawaited(context.push(AppRoutes.availabilityEditor.path)),
        ),
      ],
      floatingActionButton: AppFab(
        icon: AppIcons.add,
        tooltip: l10n.jobNew,
        onPressed: () => NewJobSheet.show(context),
      ),
      body: jobs.when(
        loading: () => ListView(
          padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s12, Sp.s16, Sp.s24),
          children: const [
            SkeletonCard(),
            SizedBox(height: Sp.s12),
            SkeletonCard(),
            SizedBox(height: Sp.s12),
            SkeletonCard(),
          ],
        ),
        error: (_, _) => EmptyStateView(
          icon: AppIcons.schedule,
          title: l10n.errorGeneric,
          actionLabel: l10n.commonRetry,
          onAction: () => ref.invalidate(scheduleJobsProvider),
        ),
        data: (rows) {
          final mode = ref.watch(agendaViewModeProvider);
          final availability =
              ref.watch(availabilityProvider).value ?? Availability.defaults();
          // Consumer appointments booked with this contractor — merged into the
          // same agenda so jobs + appointments share one timeline. A job made
          // on the phone syncs up as an appointment too; it shows once, as the job.
          final synced = {
            for (final j in rows) ?j.appointmentRemoteId,
          };
          final events = [
            for (final e
                in ref.watch(contractorEventsProvider(_visibleMonth)).value ??
                    const <CalendarEvent>[])
              if (!synced.contains(e.id)) e,
          ];
          final busy = <DateTime>{
            for (final j in rows)
              if (j.scheduledAt != null)
                DateTime(
                  j.scheduledAt!.year,
                  j.scheduledAt!.month,
                  j.scheduledAt!.day,
                ),
            for (final e in events)
              DateTime(e.start.year, e.start.month, e.start.day),
          };
          final vacation = <DateTime>{
            for (final v in availability.vacationDays)
              if (DateTime.tryParse(v) != null) DateTime.parse(v),
          };
          final overlapping = _overlaps(
            rows
                .where(
                  (j) =>
                      j.scheduledAt != null &&
                      _sameDay(j.scheduledAt!, _selected),
                )
                .toList(),
          );
          final dayJobs =
              rows
                  .where(
                    (j) =>
                        j.scheduledAt != null &&
                        // Cancelled work no longer holds its hour.
                        j.status != JobStatus.cancelled &&
                        _sameDay(j.scheduledAt!, _selected) &&
                        _matches(j) &&
                        (!_onlyOverlaps || overlapping.contains(j.id)),
                  )
                  .toList()
                ..sort((a, b) => a.scheduledAt!.compareTo(b.scheduledAt!));
          final undated = _onlyOverlaps
              ? const <Job>[]
              : rows
                    .where((j) => j.scheduledAt == null && _matches(j))
                    .toList();

          // --- This-week KPIs (the week containing the selected day) so the
          // screen reads as a dashboard even when one day is empty. ---
          final weekStart = _selected.subtract(
            Duration(days: _selected.weekday % 7),
          );
          final weekEnd = weekStart.add(const Duration(days: 7));
          bool inWeek(DateTime d) =>
              !d.isBefore(weekStart) && d.isBefore(weekEnd);
          final weekJobs = rows.where(
            (j) => j.scheduledAt != null && inWeek(j.scheduledAt!),
          );
          final weekEvents = events.where((e) => inWeek(e.start));
          final weekCount = weekJobs.length + weekEvents.length;
          final todayCount =
              rows
                  .where(
                    (j) =>
                        j.scheduledAt != null &&
                        _sameDay(j.scheduledAt!, _todayDate()),
                  )
                  .length +
              events.where((e) => _sameDay(e.start, _todayDate())).length;
          final nextUp = _nextUpcoming(rows, events);
          final stats = <SummaryStat>[
            SummaryStat(label: l10n.scheduleStatToday, value: '$todayCount'),
            SummaryStat(label: l10n.scheduleStatWeek, value: '$weekCount'),
            SummaryStat(
              label: l10n.scheduleStatUnscheduled,
              value: '${undated.length}',
            ),
            SummaryStat(
              label: l10n.scheduleStatNext,
              value: nextUp == null ? '—' : Fmt.dayMonth(nextUp),
            ),
          ];

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s10, Sp.s16, 0),
                // A single slim stat row (not a 2×2 card block) so the calendar
                // below gets the room to show a full month with no obstruction.
                child: _MiniStatRow(stats: stats),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s12, Sp.s16, 0),
                child: SegmentedButton<AgendaViewMode>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: AgendaViewMode.month,
                      label: Text(l10n.calendarMonth),
                    ),
                    ButtonSegment(
                      value: AgendaViewMode.week,
                      label: Text(l10n.calendarWeek),
                    ),
                    ButtonSegment(
                      value: AgendaViewMode.day,
                      label: Text(l10n.calendarDay),
                    ),
                  ],
                  selected: {mode},
                  onSelectionChanged: (s) =>
                      ref.read(agendaViewModeProvider.notifier).set(s.first),
                ),
              ),
              if (_searching)
                Padding(
                  padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s10, Sp.s16, 0),
                  child: TextField(
                    controller: _searchCtrl,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: l10n.scheduleSearchHint,
                      prefixIcon: const Icon(AppIcons.search, size: 18),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(Rd.pill),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              _StatusFilterBar(
                selected: _statusFilter,
                onToggle: _toggleStatus,
                onClear: () => setState(_statusFilter.clear),
              ),
              if (overlapping.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s4, Sp.s16, 0),
                  child: _OverlapBanner(
                    count: rows
                        .where(
                          (j) =>
                              j.scheduledAt != null &&
                              _sameDay(j.scheduledAt!, _selected) &&
                              overlapping.contains(j.id),
                        )
                        .length,
                    active: _onlyOverlaps,
                    onTap: () => setState(() => _onlyOverlaps = !_onlyOverlaps),
                  ),
                ),
              // Only the Day view keeps the week strip on top; Month carries its
              // own grid in its Stack, Week its own day header.
              if (mode == AgendaViewMode.day)
                WeekCalendar(
                  selectedDay: _selected,
                  busyDays: busy,
                  onSelect: _select,
                ),
              Expanded(
                child: switch (mode) {
                  // The sophisticated 7-day grid: jobs as status-colored blocks,
                  // drag to reschedule, drag empty slots to block off time.
                  AgendaViewMode.week => Column(
                    children: [
                      if (_selectMode)
                        _SelectBar(
                          count: _selectedJobs.length,
                          onDone: () => unawaited(_bulkMarkDone(rows)),
                          onCancel: _toggleSelectMode,
                        ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            Sp.s8,
                            Sp.s8,
                            Sp.s8,
                            0,
                          ),
                          child: WeekGrid(
                            weekStart: weekStart,
                            blocks: [
                              for (final j in rows)
                                // A cancelled job stops holding its slot: the
                                // hour is free again, so it shouldn't sit there
                                // looking booked.
                                if (j.scheduledAt != null &&
                                    j.status != JobStatus.cancelled &&
                                    inWeek(j.scheduledAt!) &&
                                    _matches(j))
                                  WeekBlock(
                                    job: j,
                                    start: j.scheduledAt!,
                                    minutes: j.durationMinutes ?? 60,
                                  ),
                            ],
                            availability: availability,
                            onTapJob: (job) => context.push('/job/${job.id}'),
                            onReschedule: _rescheduleTo,
                            onBlockTime: (s, e) =>
                                _blockOff(s, e, availability),
                            onRemoveBlock: (slot) =>
                                _unblock(slot, availability),
                            onEditPersonal: (slot) =>
                                unawaited(_editPersonal(slot, availability)),
                            onMovePersonal: (slot, at) => unawaited(
                              _movePersonal(slot, at, availability),
                            ),
                            selecting: _selectMode,
                            selectedJobIds: _selectedJobs,
                            onToggleSelect: _toggleJobSelect,
                          ),
                        ),
                      ),
                    ],
                  ),
                  AgendaViewMode.day => _DayView(
                    day: _selected,
                    jobs: dayJobs,
                    events: [
                      for (final e in events)
                        if (_sameDay(e.start, _selected)) e,
                    ],
                    availability: availability,
                    overlapping: overlapping,
                  ),
                  // Month: the full grid stays put; the tapped day's jobs ride
                  // up in a sheet you can drag to expand — no cramped agenda,
                  // no mega-scroll.
                  _ => Stack(
                    children: [
                      MonthGrid(
                        selectedDay: _selected,
                        busyDays: busy,
                        workDays: availability.workDays.toSet(),
                        vacationDays: vacation,
                        onSelect: _select,
                        onMonthChanged: (m) =>
                            setState(() => _visibleMonth = m),
                      ),
                      DraggableScrollableSheet(
                        initialChildSize: 0.32,
                        minChildSize: 0.14,
                        maxChildSize: 0.92,
                        snap: true,
                        snapSizes: const [0.32, 0.92],
                        builder: (context, controller) => Material(
                          color: context.colors.surface,
                          elevation: 12,
                          shadowColor: Colors.black26,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(Rd.large),
                          ),
                          child: _AgendaList(
                            controller: controller,
                            leading: const _SheetHandle(),
                            selected: _selected,
                            dayJobs: dayJobs,
                            dayEvents: [
                              for (final e in events)
                                if (_sameDay(e.start, _selected)) e,
                            ],
                            undated: undated,
                            availability: availability,
                            overlapping: overlapping,
                          ),
                        ),
                      ),
                    ],
                  ),
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The little grab handle at the top of the month day-sheet.
class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 36,
        height: 4,
        margin: const EdgeInsets.only(bottom: Sp.s10),
        decoration: BoxDecoration(
          color: context.colors.onSurface.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(Rd.pill),
        ),
      ),
    );
  }
}

/// The multi-select action bar shown above the week grid while selecting:
/// a live count on the left, "Mark done" for the batch, and a close button.
class _SelectBar extends StatelessWidget {
  const _SelectBar({
    required this.count,
    required this.onDone,
    required this.onCancel,
  });
  final int count;
  final VoidCallback onDone;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: context.portal.accentSoft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s4, Sp.s4, Sp.s4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.scheduleSelected(count),
                style: context.textStyles.titleSmall?.copyWith(
                  color: context.portal.accentStrong,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: count == 0 ? null : onDone,
              icon: const Icon(AppIcons.check, size: 18),
              label: Text(l10n.scheduleMarkDone),
            ),
            IconButton(
              tooltip: l10n.commonCancel,
              icon: const Icon(AppIcons.close),
              onPressed: onCancel,
            ),
          ],
        ),
      ),
    );
  }
}

/// A slim, single-row KPI bar for the calendar header — value over a tiny
/// label, split by hairline dividers. Compact by design so the calendar below
/// keeps the screen (no 2×2 card block eating a quarter of the page).
class _MiniStatRow extends StatelessWidget {
  const _MiniStatRow({required this.stats});
  final List<SummaryStat> stats;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.onSurface.withValues(alpha: 0.55);
    return Row(
      children: [
        for (var i = 0; i < stats.length; i++) ...[
          if (i > 0)
            Container(
              width: 1,
              height: 26,
              color: context.colors.outlineVariant.withValues(alpha: 0.5),
            ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  stats[i].value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: context.textStyles.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: stats[i].tone,
                  ),
                ),
                Text(
                  stats[i].label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: context.textStyles.labelSmall?.copyWith(
                    color: muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// A job row in the day agenda: a time rail on the left (like a calendar
/// timeline) + the job card, tappable into the job detail.
class _TimelineTile extends StatelessWidget {
  const _TimelineTile({
    required this.job,
    this.showTime = true,
    this.outsideHours = false,
    this.overlaps = false,
  });
  final Job job;
  final bool showTime;
  final bool outsideHours;
  final bool overlaps;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final portal = context.portal;
    final statusColor = jobStatusColor(job.status);
    // End = start + duration (defaults to 60m) so the contractor can see when
    // a job frees up and why two of them collide.
    final start = job.scheduledAt;
    final end = start?.add(Duration(minutes: job.durationMinutes ?? 60));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showTime)
          SizedBox(
            width: 62,
            child: Padding(
              padding: const EdgeInsets.only(top: Sp.s14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    start == null ? '' : Fmt.time(start),
                    style: context.textStyles.labelMedium?.copyWith(
                      color: portal.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (end != null)
                    Text(
                      Fmt.time(end),
                      style: context.textStyles.labelSmall?.copyWith(
                        color: context.colors.onSurface.withValues(alpha: 0.45),
                      ),
                    ),
                ],
              ),
            ),
          ),
        Expanded(
          child: SectionCard(
            onTap: () => context.push('/job/${job.id}'),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 38,
                  decoration: BoxDecoration(
                    color: outsideHours ? context.colors.error : statusColor,
                    borderRadius: BorderRadius.circular(Rd.pill),
                  ),
                ),
                const SizedBox(width: Sp.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: TitleText.s(job.serviceTitle)),
                          if (overlaps) ...[
                            const SizedBox(width: Sp.s6),
                            const _OverlapChip(),
                          ],
                        ],
                      ),
                      if (job.address != null && job.address!.isNotEmpty) ...[
                        const SizedBox(height: Sp.s2),
                        Row(
                          children: [
                            Icon(
                              AppIcons.mapPin,
                              size: 12,
                              color: context.colors.onSurface.withValues(
                                alpha: 0.5,
                              ),
                            ),
                            const SizedBox(width: Sp.s4),
                            Expanded(
                              child: BodyText.s(job.address!, muted: true),
                            ),
                          ],
                        ),
                      ] else if (!showTime)
                        BodyText.s(l10n.jobNoSchedule, muted: true),
                    ],
                  ),
                ),
                const SizedBox(width: Sp.s8),
                JobStatusPill(job.status),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Small amber "Overlaps" chip on a colliding job.
class _OverlapChip extends StatelessWidget {
  const _OverlapChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Sp.s6, vertical: 1),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(Rd.small),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(AppIcons.warning, size: 11, color: AppColors.warning),
          const SizedBox(width: 3),
          LabelText.s(
            context.l10n.scheduleOverlapBadge,
            color: AppColors.warning,
          ),
        ],
      ),
    );
  }
}

/// A day-level warning banner: N jobs overlap on the selected day. Tapping it
/// isolates just the colliding jobs so the contractor can see and fix them.
class _OverlapBanner extends StatelessWidget {
  const _OverlapBanner({
    required this.count,
    required this.active,
    required this.onTap,
  });
  final int count;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Rd.medium),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Sp.s12,
          vertical: Sp.s8,
        ),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: active ? 0.22 : 0.12),
          borderRadius: BorderRadius.circular(Rd.medium),
          border: Border.all(
            color: AppColors.warning.withValues(alpha: active ? 0.6 : 0),
          ),
        ),
        child: Row(
          children: [
            const Icon(AppIcons.warning, size: 16, color: AppColors.warning),
            const SizedBox(width: Sp.s8),
            Expanded(
              child: BodyText.s(l10n.scheduleOverlapWarning(count)),
            ),
            LabelText.s(
              active ? l10n.scheduleOverlapShowAll : l10n.scheduleOverlapView,
              color: AppColors.warning,
            ),
          ],
        ),
      ),
    );
  }
}

/// Horizontal status filter: an "All" chip plus one per status, tinted with
/// the status color so the legend and the filter read as one system.
class _StatusFilterBar extends StatelessWidget {
  const _StatusFilterBar({
    required this.selected,
    required this.onToggle,
    required this.onClear,
  });
  final Set<JobStatus> selected;
  final void Function(JobStatus) onToggle;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String label(JobStatus s) => switch (s) {
      JobStatus.pending => l10n.statusPending,
      JobStatus.estimated => l10n.statusEstimated,
      JobStatus.scheduled => l10n.statusScheduled,
      JobStatus.inProgress => l10n.statusInProgress,
      JobStatus.completed => l10n.statusCompleted,
      JobStatus.cancelled => l10n.statusCancelled,
    };
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s10, Sp.s16, Sp.s2),
      child: Row(
        children: [
          ChoiceChip(
            label: Text(l10n.scheduleFilterAll),
            selected: selected.isEmpty,
            onSelected: (_) => onClear(),
          ),
          for (final s in JobStatus.values) ...[
            const SizedBox(width: Sp.s8),
            FilterChip(
              label: Text(label(s)),
              selected: selected.contains(s),
              onSelected: (_) => onToggle(s),
              avatar: CircleAvatar(
                radius: 5,
                backgroundColor: jobStatusColor(s),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The scrolling day agenda (month/week modes): the selected day's jobs + an
/// "unscheduled" section, with an amber off-hours flag from availability.
class _AgendaList extends StatelessWidget {
  const _AgendaList({
    required this.selected,
    required this.dayJobs,
    required this.dayEvents,
    required this.undated,
    required this.availability,
    required this.overlapping,
    this.controller,
    this.leading,
  });

  final DateTime selected;
  final List<Job> dayJobs;
  final List<CalendarEvent> dayEvents;
  final List<Job> undated;
  final Availability availability;
  final Set<int> overlapping;

  /// When hosted in a draggable sheet, the sheet's scroll controller so the
  /// list and the sheet drag as one, plus a drag handle to show at the top.
  final ScrollController? controller;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final nothing = dayJobs.isEmpty && dayEvents.isEmpty;
    return ListView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s12, Sp.s16, Sp.s24),
      children: [
        ?leading,
        Padding(
          padding: const EdgeInsets.only(bottom: Sp.s8),
          child: LabelText.s(Fmt.weekdayFull(selected).toUpperCase()),
        ),
        if (nothing)
          Padding(
            padding: const EdgeInsets.only(top: Sp.s32),
            child: EmptyStateView(
              icon: AppIcons.schedule,
              title: l10n.scheduleEmptyTitle,
              message: l10n.scheduleEmptyMessage,
              actionLabel: l10n.scheduleAddJob,
              onAction: () => NewJobSheet.show(context),
              secondaryLabel: l10n.scheduleSetAvailability,
              onSecondary: () =>
                  unawaited(context.push(AppRoutes.availabilityEditor.path)),
            ),
          )
        else ...[
          // Appointments (customer bookings) first.
          for (final e in dayEvents) ...[
            _EventTile(event: e),
            const SizedBox(height: Sp.s10),
          ],
          for (final j in dayJobs) ...[
            _TimelineTile(
              job: j,
              outsideHours:
                  j.scheduledAt != null &&
                  availability.isOutsideHours(j.scheduledAt!),
              overlaps: overlapping.contains(j.id),
            ),
            const SizedBox(height: Sp.s10),
          ],
        ],
        if (undated.isNotEmpty) ...[
          const SizedBox(height: Sp.s16),
          LabelText.s(l10n.calendarUnscheduled, uppercase: true),
          const SizedBox(height: Sp.s8),
          for (final j in undated) ...[
            _TimelineTile(job: j, showTime: false),
            const SizedBox(height: Sp.s10),
          ],
        ],
      ],
    );
  }
}

/// What the block-off sheet came back with: red unavailable time, or an orange
/// personal appointment with a name.
class _BlockChoice {
  const _BlockChoice(this.kind, this.title);
  final BusyKind kind;
  final String title;
}

/// After dragging out a range on the week grid: is this time simply gone, or
/// is it something — the dentist, a kid's game — worth naming on the calendar?
class _BlockOffSheet extends StatefulWidget {
  const _BlockOffSheet({required this.start, required this.end});
  final DateTime start;
  final DateTime end;

  @override
  State<_BlockOffSheet> createState() => _BlockOffSheetState();
}

class _BlockOffSheetState extends State<_BlockOffSheet> {
  final _title = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: Sp.s16,
          right: Sp.s16,
          top: Sp.s16,
          bottom: MediaQuery.viewInsetsOf(context).bottom + Sp.s16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TitleText.m(
              '${Fmt.time(widget.start)} – ${Fmt.time(widget.end)}',
            ),
            const SizedBox(height: Sp.s14),
            FilledButton.icon(
              onPressed: () => Navigator.pop(
                context,
                const _BlockChoice(BusyKind.block, ''),
              ),
              icon: const Icon(AppIcons.close, size: 18),
              label: Text(l10n.calendarBlockTimeOff),
            ),
            const SizedBox(height: Sp.s16),
            AppTextField(
              controller: _title,
              label: l10n.calendarPersonalTitle,
              hint: l10n.calendarPersonalHint,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _savePersonal(),
            ),
            const SizedBox(height: Sp.s10),
            OutlinedButton.icon(
              onPressed: _savePersonal,
              icon: const Icon(AppIcons.schedule, size: 18),
              label: Text(l10n.calendarAddPersonal),
            ),
          ],
        ),
      ),
    );
  }

  void _savePersonal() {
    final title = _title.text.trim();
    Navigator.pop(
      context,
      _BlockChoice(
        BusyKind.personal,
        title.isEmpty ? context.l10n.calendarPersonalEvent : title,
      ),
    );
  }
}

/// The result of editing a personal appointment: a new name, or delete it.
class _PersonalEdit {
  const _PersonalEdit({required this.title, this.delete = false});
  final String title;
  final bool delete;
}

class _EditPersonalSheet extends StatefulWidget {
  const _EditPersonalSheet({required this.slot});
  final BusySlot slot;

  @override
  State<_EditPersonalSheet> createState() => _EditPersonalSheetState();
}

class _EditPersonalSheetState extends State<_EditPersonalSheet> {
  late final _title = TextEditingController(text: widget.slot.reason);

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: Sp.s16,
          right: Sp.s16,
          top: Sp.s16,
          bottom: MediaQuery.viewInsetsOf(context).bottom + Sp.s16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TitleText.m(
              '${Fmt.time(widget.slot.start)} – ${Fmt.time(widget.slot.end)}',
            ),
            const SizedBox(height: Sp.s14),
            AppTextField(
              controller: _title,
              label: l10n.calendarPersonalTitle,
              hint: l10n.calendarPersonalHint,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: Sp.s12),
            FilledButton(
              onPressed: _save,
              child: Text(l10n.commonSave),
            ),
            const SizedBox(height: Sp.s6),
            TextButton.icon(
              onPressed: () => Navigator.pop(
                context,
                const _PersonalEdit(title: '', delete: true),
              ),
              icon: Icon(
                AppIcons.trash,
                size: 18,
                color: context.colors.error,
              ),
              label: Text(
                l10n.commonDelete,
                style: TextStyle(color: context.colors.error),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    final title = _title.text.trim();
    Navigator.pop(
      context,
      _PersonalEdit(
        title: title.isEmpty ? context.l10n.calendarPersonalEvent : title,
      ),
    );
  }
}

/// The hour-by-hour day view: green work-hour bands + jobs positioned by time.
class _DayView extends StatelessWidget {
  const _DayView({
    required this.day,
    required this.jobs,
    required this.events,
    required this.availability,
    required this.overlapping,
  });

  final DateTime day;
  final List<Job> jobs;
  final List<CalendarEvent> events;
  final Availability availability;
  final Set<int> overlapping;

  @override
  Widget build(BuildContext context) {
    final bands = [
      for (final w in availability.workWindowsFor(day))
        WorkBand(startMinutes: w.startMinutes, endMinutes: w.endMinutes),
    ];
    // Time blocked off by hand ("out 9am-2pm"), in red. Spans are clipped to
    // this day so a block running past midnight shows on both days.
    final busyBands = [
      for (final b in availability.blocksOn(day))
        WorkBand(
          startMinutes: b.minutesOn(day).$1,
          endMinutes: b.minutesOn(day).$2,
        ),
    ];
    final items = [
      for (final e in events)
        TimelineItem(at: e.start, title: e.title, endsAt: e.end),
      // Personal appointments hold their slot here too - the hour is gone
      // whether or not somebody is paying for it.
      for (final p in availability.personalEventsOn(day))
        TimelineItem(
          at: p.start,
          title: p.reason.trim().isEmpty
              ? context.l10n.calendarPersonalEvent
              : p.reason.trim(),
          endsAt: p.end,
          accentColor: personalEventColor,
        ),
      for (final j in jobs)
        if (j.scheduledAt != null)
          TimelineItem(
            at: j.scheduledAt!,
            title: j.serviceTitle,
            subtitle: j.address,
            endsAt: j.scheduledAt!.add(
              Duration(minutes: j.durationMinutes ?? 60),
            ),
            accentColor: jobStatusColor(j.status),
            outsideHours: availability.isOutsideHours(j.scheduledAt!),
            overlaps: overlapping.contains(j.id),
            onTap: () => context.push('/job/${j.id}'),
          ),
    ];
    final now = DateTime.now();
    final isToday =
        day.year == now.year && day.month == now.month && day.day == now.day;
    return DayTimeline(
      items: items,
      bands: bands,
      busyBands: busyBands,
      isToday: isToday,
    );
  }
}

/// A customer-appointment row in the agenda (distinct from contractor jobs).
class _EventTile extends StatelessWidget {
  const _EventTile({required this.event});
  final CalendarEvent event;

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    return SectionCard(
      child: Row(
        children: [
          SizedBox(
            width: 50,
            child: Text(
              Fmt.time(event.start),
              style: context.textStyles.labelMedium?.copyWith(
                color: portal.accentStrong,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: Sp.s10),
          Icon(AppIcons.user, size: 18, color: portal.accent),
          const SizedBox(width: Sp.s8),
          Expanded(child: TitleText.s(event.title)),
        ],
      ),
    );
  }
}
