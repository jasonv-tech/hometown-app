import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// A swipeable month calendar (7×6) using the same page-1000 trick as
/// `WeekCalendar`. Days are color-coded: a load dot for busy days, a muted look
/// for non-work days, and a small red dot for vacation. Lazy [PageView] so we
/// never pre-build thousands of months.
class MonthGrid extends StatefulWidget {
  const MonthGrid({
    required this.selectedDay,
    required this.onSelect,
    required this.busyDays,
    super.key,
    this.onMonthChanged,
    this.workDays = const {1, 2, 3, 4, 5},
    this.vacationDays = const {},
  });

  final DateTime selectedDay;
  final ValueChanged<DateTime> onSelect;

  /// Fires with the first day of the newly visible month on swipe, so callers
  /// can refetch data for that range.
  final ValueChanged<DateTime>? onMonthChanged;

  final Set<DateTime> busyDays;

  /// ISO weekdays (1=Mon..7=Sun) the contractor works — others render muted.
  final Set<int> workDays;

  /// Date-only days marked off.
  final Set<DateTime> vacationDays;

  @override
  State<MonthGrid> createState() => _MonthGridState();
}

class _MonthGridState extends State<MonthGrid> {
  static const _initialPage = 1000;
  late final PageController _controller = PageController(
    initialPage: _initialPage,
  );
  late DateTime _visibleMonth;

  DateTime get _today {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  DateTime _monthStart(DateTime d) => DateTime(d.year, d.month);

  DateTime _monthForPage(int page) {
    final base = _monthStart(_today);
    return DateTime(base.year, base.month + (page - _initialPage));
  }

  @override
  void initState() {
    super.initState();
    _visibleMonth = _monthStart(widget.selectedDay);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s8, Sp.s16, Sp.s4),
          child: Row(
            children: [
              Expanded(child: TitleText.s(Fmt.monthYear(_visibleMonth))),
              TextButton(
                onPressed: () {
                  widget.onSelect(_today);
                  unawaited(
                    _controller.animateToPage(
                      _initialPage,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                    ),
                  );
                },
                child: Text(context.l10n.calendarToday),
              ),
            ],
          ),
        ),
        // Weekday header (Sun-first to match WeekCalendar).
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Sp.s12),
          child: Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Center(
                    child: Text(
                      Fmt.weekday(
                        DateTime(2024, 1, 7).add(Duration(days: i)),
                      ).toUpperCase(),
                      style: context.textStyles.labelSmall?.copyWith(
                        color: context.colors.onSurface.withValues(alpha: 0.72),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          height: 342,
          child: PageView.builder(
            controller: _controller,
            onPageChanged: (p) {
              final month = _monthForPage(p);
              setState(() => _visibleMonth = month);
              widget.onMonthChanged?.call(month);
            },
            itemBuilder: (context, page) => _MonthPage(
              month: _monthForPage(page),
              today: _today,
              selected: widget.selectedDay,
              busyDays: widget.busyDays,
              workDays: widget.workDays,
              vacationDays: widget.vacationDays,
              onSelect: widget.onSelect,
            ),
          ),
        ),
      ],
    );
  }
}

class _MonthPage extends StatelessWidget {
  const _MonthPage({
    required this.month,
    required this.today,
    required this.selected,
    required this.busyDays,
    required this.workDays,
    required this.vacationDays,
    required this.onSelect,
  });

  final DateTime month; // first of the month
  final DateTime today;
  final DateTime selected;
  final Set<DateTime> busyDays;
  final Set<int> workDays;
  final Set<DateTime> vacationDays;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    // Grid starts on the Sunday on/before the 1st.
    final first = DateTime(month.year, month.month);
    final leading = first.weekday % 7; // Sun=0
    final gridStart = first.subtract(Duration(days: leading));
    final accent = context.portal.accent;

    bool same(DateTime a, DateTime b) =>
        a.year == b.year && a.month == b.month && a.day == b.day;

    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: Sp.s8, vertical: Sp.s4),
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1.25,
      ),
      itemCount: 42,
      itemBuilder: (context, i) {
        final day = DateTime(
          gridStart.year,
          gridStart.month,
          gridStart.day + i,
        );
        final inMonth = day.month == month.month;
        final isSel = same(day, selected);
        final isToday = same(day, today);
        final isBusy = busyDays.contains(
          DateTime(day.year, day.month, day.day),
        );
        final isVacation = vacationDays.contains(
          DateTime(day.year, day.month, day.day),
        );
        final isWork = workDays.contains(day.weekday) && !isVacation;
        final onSurface = context.colors.onSurface;

        return InkWell(
          borderRadius: BorderRadius.circular(Rd.medium),
          onTap: () => onSelect(DateTime(day.year, day.month, day.day)),
          child: Opacity(
            opacity: inMonth ? 1 : 0.35,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSel
                        ? accent
                        : (isWork && inMonth
                              ? accent.withValues(alpha: 0.08)
                              : Colors.transparent),
                    shape: BoxShape.circle,
                    border: isToday && !isSel
                        ? Border.all(color: accent, width: 1.5)
                        : null,
                  ),
                  child: Text(
                    Fmt.dayNumber(day),
                    style: context.textStyles.titleSmall?.copyWith(
                      color: isSel
                          ? context.portal.onAccent
                          : (isToday ? accent : onSurface),
                      fontWeight: (isSel || isToday)
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: Sp.s2),
                SizedBox(
                  height: 6,
                  child: isVacation
                      ? _dot(context.colors.error)
                      : (isBusy && !isSel ? _dot(accent) : null),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _dot(Color c) => Container(
    width: 5,
    height: 5,
    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
  );
}
