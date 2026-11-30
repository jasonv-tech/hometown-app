import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/features/availability/data/availability_repository.dart';
import 'package:hometown_workforce/features/availability/domain/availability.dart';

/// A dynamic per-day availability editor: each weekday is its own expandable
/// card with an on/off toggle and its OWN independent time ranges (Monday can
/// be a half day, Tuesday a different schedule). Plus a "time off" section for
/// one-off partial blocks ("Tuesday I'm out 9am–2pm") that don't take the whole
/// day. Times render in the device's 12h/24h format.
class AvailabilityEditorPage extends ConsumerStatefulWidget {
  const AvailabilityEditorPage({super.key});

  @override
  ConsumerState<AvailabilityEditorPage> createState() =>
      _AvailabilityEditorPageState();
}

class _AvailabilityEditorPageState
    extends ConsumerState<AvailabilityEditorPage> {
  // weekday (1=Mon..7=Sun) -> its time ranges. Empty list = day off.
  final Map<int, List<WorkSlot>> _byDay = {};
  final List<BusySlot> _timeOff = [];
  // Full days off — preserved across saves (set elsewhere / future UI) so the
  // editor never silently wipes them.
  List<String> _vacationDays = const [];
  int? _expanded; // which day card is open
  bool _loaded = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final a = await ref.read(availabilityRepositoryProvider).current();
    if (!mounted) return;
    setState(() {
      for (var d = 1; d <= 7; d++) {
        final windows = a.windowsForWeekday(d);
        // A day is "on" if it's a work day; seed its ranges (default 8–6).
        _byDay[d] = a.workDays.contains(d)
            ? (windows.isEmpty
                ? [const WorkSlot(start: '08:00', end: '18:00')]
                : windows.map((w) => WorkSlot(start: w.start, end: w.end)).toList())
            : <WorkSlot>[];
      }
      _timeOff
        ..clear()
        ..addAll(a.busySlots);
      _vacationDays = List.of(a.vacationDays);
      _loaded = true;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    // Flatten the per-day map back into workDays + day-tagged slots.
    final workDays = <int>[];
    final slots = <WorkSlot>[];
    for (var d = 1; d <= 7; d++) {
      final ranges = _byDay[d] ?? const [];
      if (ranges.isEmpty) continue;
      workDays.add(d);
      for (final r in ranges) {
        slots.add(WorkSlot(start: r.start, end: r.end, days: [d]));
      }
    }
    await ref.read(availabilityRepositoryProvider).save(
          Availability(
            workDays: workDays,
            slots: slots,
            vacationDays: _vacationDays,
            busySlots: _timeOff,
            isActive: true,
          ),
        );
    if (!mounted) return;
    AppSnackBar.success(context, context.l10n.availabilitySaved);
    unawaited(Navigator.of(context).maybePop());
  }

  String _dayLabel(int iso) {
    final l = context.l10n;
    return switch (iso) {
      1 => l.dayMon,
      2 => l.dayTue,
      3 => l.dayWed,
      4 => l.dayThu,
      5 => l.dayFri,
      6 => l.daySat,
      _ => l.daySun,
    };
  }

  TimeOfDay _parse(String hhmm) {
    final p = hhmm.split(':');
    return TimeOfDay(
      hour: int.tryParse(p.first) ?? 0,
      minute: p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0,
    );
  }

  String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _editRange(int day, int index, {required bool isStart}) async {
    final r = _byDay[day]![index];
    final picked = await showTimePicker(
      context: context,
      initialTime: _parse(isStart ? r.start : r.end),
    );
    if (picked == null) return;
    setState(() {
      _byDay[day]![index] = WorkSlot(
        start: isStart ? _fmt(picked) : r.start,
        end: isStart ? r.end : _fmt(picked),
      );
    });
  }

  void _copyToAll(int from) {
    final source = _byDay[from] ?? const [];
    setState(() {
      for (var d = 1; d <= 7; d++) {
        if (d == from) continue;
        if ((_byDay[d] ?? const []).isNotEmpty) {
          _byDay[d] = source.map((s) => WorkSlot(start: s.start, end: s.end)).toList();
        }
      }
    });
  }

  Future<void> _addTimeOff() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );
    if (date == null || !mounted) return;
    final from = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
      helpText: context.l10n.availabilityFrom,
    );
    if (from == null || !mounted) return;
    final to = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 14, minute: 0),
      helpText: context.l10n.availabilityTo,
    );
    if (to == null || !mounted) return;
    setState(() {
      _timeOff.add(
        BusySlot(
          start: DateTime(date.year, date.month, date.day, from.hour, from.minute),
          end: DateTime(date.year, date.month, date.day, to.hour, to.minute),
        ),
      );
    });
  }

  static String _dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  String _vacationChipLabel(String key) {
    final d = DateTime.tryParse(key);
    return d == null ? key : Fmt.dayMonth(d);
  }

  /// Pick a whole-day range off ("out from X to Y") and expand it into the day
  /// keys vacationDays stores.
  Future<void> _addVacationRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
    );
    if (range == null) return;
    setState(() {
      for (var d = range.start;
          !d.isAfter(range.end);
          d = d.add(const Duration(days: 1))) {
        final key = _dateKey(d);
        if (!_vacationDays.contains(key)) _vacationDays = [..._vacationDays, key];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!_loaded) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.availabilityTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return AppPageScaffold(
      title: l10n.availabilityTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BodyText.m(l10n.availabilitySubtitle, muted: true),
          const SizedBox(height: Sp.s20),
          LabelText.s(l10n.availabilityWeekly, uppercase: true),
          const SizedBox(height: Sp.s4),
          BodyText.s(l10n.availabilityWeeklyHint, muted: true),
          const SizedBox(height: Sp.s10),
          for (var d = 1; d <= 7; d++) ...[
            _DayCard(
              label: _dayLabel(d),
              ranges: _byDay[d] ?? const [],
              expanded: _expanded == d,
              onToggleExpand: () =>
                  setState(() => _expanded = _expanded == d ? null : d),
              onToggleOn: (on) => setState(() {
                _byDay[d] = on
                    ? [const WorkSlot(start: '08:00', end: '18:00')]
                    : <WorkSlot>[];
                if (on) _expanded = d;
              }),
              onEditStart: (i) => _editRange(d, i, isStart: true),
              onEditEnd: (i) => _editRange(d, i, isStart: false),
              onAddRange: () => setState(
                () => (_byDay[d] ??= []).add(
                  const WorkSlot(start: '09:00', end: '17:00'),
                ),
              ),
              onRemoveRange: (i) => setState(() => _byDay[d]!.removeAt(i)),
              onCopyToAll: () => _copyToAll(d),
            ),
            const SizedBox(height: Sp.s8),
          ],
          const SizedBox(height: Sp.s16),
          // One-off time off (partial blocks).
          Row(
            children: [
              Expanded(
                child: LabelText.s(l10n.availabilityTimeOff, uppercase: true),
              ),
              TextButton.icon(
                onPressed: _addTimeOff,
                icon: const Icon(AppIcons.add, size: 16),
                label: Text(
                  l10n.availabilityAddTimeOff,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          BodyText.s(l10n.availabilityTimeOffHint, muted: true),
          const SizedBox(height: Sp.s8),
          if (_timeOff.isEmpty)
            BodyText.s(l10n.availabilityNoTimeOff, muted: true)
          else
            for (var i = 0; i < _timeOff.length; i++) ...[
              SectionCard(
                child: Row(
                  children: [
                    Icon(AppIcons.close, size: 16, color: context.colors.error),
                    const SizedBox(width: Sp.s10),
                    Expanded(
                      child: BodyText.m(
                        '${Fmt.dayMonth(_timeOff[i].start)} · '
                        '${Fmt.time(_timeOff[i].start)} – ${Fmt.time(_timeOff[i].end)}',
                        maxLines: 2,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(AppIcons.close, size: 18),
                      onPressed: () => setState(() => _timeOff.removeAt(i)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Sp.s8),
            ],
          const SizedBox(height: Sp.s16),
          // Whole days off (vacation) — a fast way to block a range of days.
          Row(
            children: [
              Expanded(
                child: LabelText.s(l10n.availabilityVacation, uppercase: true),
              ),
              TextButton.icon(
                onPressed: _addVacationRange,
                icon: const Icon(AppIcons.add, size: 16),
                label: Text(
                  l10n.availabilityAddVacationRange,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          BodyText.s(l10n.availabilityVacationHint, muted: true),
          const SizedBox(height: Sp.s8),
          if (_vacationDays.isEmpty)
            BodyText.s(l10n.availabilityNoVacation, muted: true)
          else
            Wrap(
              spacing: Sp.s8,
              runSpacing: Sp.s8,
              children: [
                for (final v in [..._vacationDays]..sort())
                  InputChip(
                    label: Text(_vacationChipLabel(v)),
                    onDeleted: () =>
                        setState(() => _vacationDays = [..._vacationDays]..remove(v)),
                  ),
              ],
            ),
          const SizedBox(height: Sp.s24),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
  }
}

/// One weekday row: a header with the day name + an on/off switch + a summary;
/// when on and expanded, shows its independent time ranges with pickers.
class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.label,
    required this.ranges,
    required this.expanded,
    required this.onToggleExpand,
    required this.onToggleOn,
    required this.onEditStart,
    required this.onEditEnd,
    required this.onAddRange,
    required this.onRemoveRange,
    required this.onCopyToAll,
  });

  final String label;
  final List<WorkSlot> ranges;
  final bool expanded;
  final VoidCallback onToggleExpand;
  final ValueChanged<bool> onToggleOn;
  final ValueChanged<int> onEditStart;
  final ValueChanged<int> onEditEnd;
  final VoidCallback onAddRange;
  final ValueChanged<int> onRemoveRange;
  final VoidCallback onCopyToAll;

  /// 'HH:mm' wall-clock → the app's time style (12h AM/PM).
  String _fmtHm(String hhmm) {
    final p = hhmm.split(':');
    return Fmt.hourMinute(
      int.tryParse(p.first) ?? 0,
      p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final on = ranges.isNotEmpty;
    final summary = on
        ? ranges.map((r) => '${_fmtHm(r.start)}–${_fmtHm(r.end)}').join(', ')
        : l10n.availabilityDayOff;
    return SectionCard(
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(width: 44, child: TitleText.s(label)),
              const SizedBox(width: Sp.s8),
              Expanded(
                child: GestureDetector(
                  onTap: on ? onToggleExpand : null,
                  child: BodyText.m(summary, muted: !on),
                ),
              ),
              Switch(value: on, onChanged: onToggleOn),
            ],
          ),
          if (on && expanded)
            Column(
              children: [
                const SizedBox(height: Sp.s8),
                for (var i = 0; i < ranges.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Sp.s8),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => onEditStart(i),
                            child: Text(_fmtHm(ranges[i].start)),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: Sp.s8),
                          child: Text('–'),
                        ),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => onEditEnd(i),
                            child: Text(_fmtHm(ranges[i].end)),
                          ),
                        ),
                        if (ranges.length > 1)
                          IconButton(
                            icon: const Icon(AppIcons.close, size: 18),
                            onPressed: () => onRemoveRange(i),
                          ),
                      ],
                    ),
                  ),
                // Stacked (not a Row) so the two labels never overflow on
                // narrow screens — they're full-width, left-aligned actions.
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: onAddRange,
                    icon: const Icon(AppIcons.add, size: 16),
                    label: Text(l10n.availabilityAddRange),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: onCopyToAll,
                    icon: const Icon(AppIcons.check, size: 16),
                    label: Text(l10n.availabilityCopyToAll),
                  ),
                ),
              ],
            ).animate().fadeIn(duration: 180.ms).slideY(begin: -0.05, end: 0),
        ],
      ),
    );
  }
}
