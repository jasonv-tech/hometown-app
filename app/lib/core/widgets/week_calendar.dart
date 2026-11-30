import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// A modern week-strip calendar header (Fantastical / Things style): a
/// horizontally swipeable row of seven days with a load dot on busy days,
/// the selected day highlighted, and a month/"Today" header above. Pair it
/// with a day agenda below ([WeekCalendar] only renders the header).
///
/// Stateless + controlled: parent owns [selectedDay] and the set of busy
/// days. Swiping left/right moves the visible week; tapping a day selects it.
class WeekCalendar extends StatefulWidget {
  const WeekCalendar({
    required this.selectedDay,
    required this.onSelect,
    required this.busyDays,
    super.key,
  });

  /// The currently selected day (date-only).
  final DateTime selectedDay;
  final ValueChanged<DateTime> onSelect;

  /// Date-only days that have at least one item (render a dot).
  final Set<DateTime> busyDays;

  @override
  State<WeekCalendar> createState() => _WeekCalendarState();
}

class _WeekCalendarState extends State<WeekCalendar> {
  // Page 1000 = the week containing today; each page is one week.
  static const _initialPage = 1000;
  late final PageController _controller = PageController(
    initialPage: _initialPage,
  );
  late DateTime _visibleWeekStart;

  DateTime get _today {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  DateTime _weekStart(DateTime d) =>
      d.subtract(Duration(days: d.weekday % 7)); // Sunday-first

  @override
  void initState() {
    super.initState();
    _visibleWeekStart = _weekStart(widget.selectedDay);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  DateTime _weekForPage(int page) =>
      _weekStart(_today).add(Duration(days: (page - _initialPage) * 7));

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s8, Sp.s16, Sp.s4),
          child: Row(
            children: [
              Expanded(child: TitleText.s(Fmt.monthYear(_visibleWeekStart))),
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
        SizedBox(
          height: 92,
          child: PageView.builder(
            controller: _controller,
            onPageChanged: (p) =>
                setState(() => _visibleWeekStart = _weekForPage(p)),
            itemBuilder: (_, page) {
              final start = _weekForPage(page);
              return Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: _DayCell(
                        day: start.add(Duration(days: i)),
                        today: _today,
                        selected: widget.selectedDay,
                        busy: widget.busyDays,
                        accent: portal.accent,
                        onTap: widget.onSelect,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.today,
    required this.selected,
    required this.busy,
    required this.accent,
    required this.onTap,
  });
  final DateTime day;
  final DateTime today;
  final DateTime selected;
  final Set<DateTime> busy;
  final Color accent;
  final ValueChanged<DateTime> onTap;

  bool _same(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final isSel = _same(day, selected);
    final isToday = _same(day, today);
    final isBusy = busy.contains(DateTime(day.year, day.month, day.day));
    final onSurface = context.colors.onSurface;
    return InkWell(
      borderRadius: BorderRadius.circular(Rd.medium),
      onTap: () => onTap(DateTime(day.year, day.month, day.day)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Sp.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              Fmt.weekday(day).toUpperCase(),
              style: context.textStyles.labelSmall?.copyWith(
                color: onSurface.withValues(alpha: 0.72),
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: Sp.s6),
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSel ? accent : Colors.transparent,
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
            const SizedBox(height: Sp.s4),
            // Load dot — hidden under the selected pill to avoid clutter.
            SizedBox(
              height: 6,
              child: isBusy && !isSel
                  ? Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// A reusable "nothing on this day" agenda placeholder.
class DayAgendaEmpty extends StatelessWidget {
  const DayAgendaEmpty({required this.message, super.key});
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Sp.s48),
    child: Column(
      children: [
        Icon(
          AppIcons.schedule,
          size: 40,
          color: context.colors.onSurface.withValues(alpha: 0.25),
        ),
        const SizedBox(height: Sp.s12),
        BodyText.m(message, muted: true, align: TextAlign.center),
      ],
    ),
  );
}
