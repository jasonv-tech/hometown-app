import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/features/availability/domain/availability.dart';
import 'package:hometown_workforce/features/jobs/presentation/job_status_color.dart';

/// A block on the week grid — one scheduled [job] laid out by day + time.
class WeekBlock {
  const WeekBlock({
    required this.job,
    required this.start,
    required this.minutes,
  });
  final Job job;
  final DateTime start;
  final int minutes; // duration
  DateTime get end => start.add(Duration(minutes: minutes));
}

/// A sophisticated 7-day week grid: a shared hour rail with a column per day,
/// availability shaded green, blocked time red, and each job drawn as a
/// status-colored block in its slot. Long-press a block to pick it up and drag
/// it to another day/time to reschedule; drag across empty slots to block off
/// hours. Minimal, calm, and readable at a glance.
class WeekGrid extends StatefulWidget {
  const WeekGrid({
    required this.weekStart,
    required this.blocks,
    required this.availability,
    required this.onTapJob,
    required this.onReschedule,
    required this.onBlockTime,
    this.onRemoveBlock,
    this.onEditPersonal,
    this.onMovePersonal,
    this.selecting = false,
    this.selectedJobIds = const {},
    this.onToggleSelect,
    super.key,
    this.startHour = 6,
    this.endHour = 22,
    this.hourHeight = 56,
    this.snapMinutes = 15,
  });

  /// Sunday (00:00) of the week to show.
  final DateTime weekStart;
  final List<WeekBlock> blocks;
  final Availability availability;
  final void Function(Job job) onTapJob;

  /// Drop a job on a new (day, time) → reschedule to that start.
  final void Function(Job job, DateTime newStart) onReschedule;

  /// Drag over empty slots → block that range off as unavailable.
  final void Function(DateTime start, DateTime end) onBlockTime;

  /// Tap a red blocked band → free that time back up (reversible, so a
  /// mis-drag is one tap to undo).
  final void Function(BusySlot slot)? onRemoveBlock;

  /// Tap an orange personal appointment → rename it, move it, or delete it.
  final void Function(BusySlot slot)? onEditPersonal;

  /// Drop a personal appointment on a new (day, time) → move it there, keeping
  /// its length. Same gesture as rescheduling a job.
  final void Function(BusySlot slot, DateTime newStart)? onMovePersonal;

  /// Multi-select mode: while on, a tap toggles a block's selection (and drag /
  /// block-off are disabled) so the two gestures never fight.
  final bool selecting;
  final Set<int> selectedJobIds;
  final void Function(Job job)? onToggleSelect;

  final int startHour;
  final int endHour;
  final double hourHeight;
  final int snapMinutes;

  @override
  State<WeekGrid> createState() => _WeekGridState();
}

class _WeekGridState extends State<WeekGrid> {
  final _scroll = ScrollController();

  bool get _selecting => widget.selecting;

  // In-progress "block off" drag: the column and the start/end minute.
  int? _dragCol;
  int? _dragStartMin;
  int? _dragEndMin;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToFocus());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  double _yFor(int min) =>
      ((min - widget.startHour * 60) / 60) * widget.hourHeight;

  int _minFor(double y) =>
      (widget.startHour * 60 + (y / widget.hourHeight) * 60).round();

  int _snap(int min) => (min / widget.snapMinutes).round() * widget.snapMinutes;

  void _scrollToFocus() {
    if (!_scroll.hasClients) return;
    // Open near the earliest job of the week, else the work-day start, else 8am.
    int? focus;
    for (final b in widget.blocks) {
      final m = b.start.hour * 60 + b.start.minute;
      focus = focus == null ? m : (m < focus ? m : focus);
    }
    focus ??= 8 * 60;
    final target = (_yFor(focus) - widget.hourHeight).clamp(
      0.0,
      _scroll.position.maxScrollExtent,
    );
    _scroll.jumpTo(target);
  }

  ({double top, double height})? _bandRect(int startMin, int endMin) {
    final winStart = widget.startHour * 60;
    final winEnd = widget.endHour * 60;
    final s = startMin.clamp(winStart, winEnd);
    final e = endMin.clamp(winStart, winEnd);
    if (e <= s) return null;
    return (top: _yFor(s), height: (e - s) / 60 * widget.hourHeight);
  }

  bool _isToday(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    const gutter = 46.0;
    final hours = widget.endHour - widget.startHour;
    final totalHeight = hours * widget.hourHeight;
    final days = [for (var i = 0; i < 7; i++) _dayAt(i)];

    return Column(
      children: [
        _DayHeaderRow(gutter: gutter, days: days, isToday: _isToday),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final colW = (constraints.maxWidth - gutter) / 7;
              return SingleChildScrollView(
                controller: _scroll,
                child: SizedBox(
                  height: totalHeight,
                  width: constraints.maxWidth,
                  child: Stack(
                    children: [
                      _hourLines(gutter, constraints.maxWidth),
                      for (var c = 0; c < 7; c++)
                        ..._column(context, c, gutter, colW, totalHeight),
                      _nowLine(gutter, colW),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  DateTime _dayAt(int col) => DateTime(
    widget.weekStart.year,
    widget.weekStart.month,
    widget.weekStart.day + col,
  );

  // ---- hour gridlines + labels ----
  Widget _hourLines(double gutter, double width) {
    final onSurface = context.colors.onSurface;
    return Stack(
      children: [
        for (var h = widget.startHour; h < widget.endHour; h++)
          Positioned(
            left: 0,
            width: width,
            top: (h - widget.startHour) * widget.hourHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: gutter - 6,
                  child: Text(
                    _hourLabel(h),
                    textAlign: TextAlign.right,
                    style: context.textStyles.labelSmall?.copyWith(
                      color: onSurface.withValues(alpha: 0.6),
                      fontSize: 10,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    height: 1,
                    margin: const EdgeInsets.only(top: 6),
                    color: context.colors.outlineVariant.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // ---- one day column: bands + block-off target + drop target + job blocks ----
  List<Widget> _column(
    BuildContext context,
    int col,
    double gutter,
    double colW,
    double totalHeight,
  ) {
    final day = _dayAt(col);
    final left = gutter + col * colW;
    final accent = context.portal.accent;
    final err = context.colors.error;

    // Work-hour green bands from availability.
    final work = widget.availability.workWindowsFor(day);
    // Red: the hours outside the work windows (a vacation or non-work day is
    // the whole column), plus the blocks put there by hand. Only the explicit
    // blocks were ever painted, so a day off looked like a wide-open day.
    final offHours = widget.availability.offHoursSpansOn(day);
    final blocks = widget.availability.blocksOn(day);
    final personal = widget.availability.personalEventsOn(day);

    final children = <Widget>[
      // Column separator.
      Positioned(
        left: left,
        top: 0,
        height: totalHeight,
        width: 1,
        child: ColoredBox(
          color: context.colors.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      for (final w in work)
        if (_bandRect(w.startMinutes, w.endMinutes) case final r?)
          Positioned(
            left: left + 1,
            width: colW - 2,
            top: r.top,
            height: r.height,
            child: ColoredBox(color: accent.withValues(alpha: 0.05)),
          ),
      // A quiet wash for the routine off-hours...
      for (final (from, to) in offHours)
        if (_bandRect(from, to) case final r?)
          Positioned(
            left: left + 1,
            width: colW - 2,
            top: r.top,
            height: r.height,
            child: ColoredBox(color: err.withValues(alpha: 0.05)),
          ),
      // ...and real weight for time deliberately blocked off. Spans are clipped
      // to this day, so a block running past midnight draws on both days
      // instead of vanishing from the second one.
      for (final b in blocks)
        if (_bandRect(b.minutesOn(day).$1, b.minutesOn(day).$2) case final r?)
          Positioned(
            left: left + 1,
            width: colW - 2,
            top: r.top,
            height: r.height,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: err.withValues(alpha: 0.13),
                border: Border(
                  left: BorderSide(color: err.withValues(alpha: 0.5), width: 2),
                ),
              ),
            ),
          ),
      // Personal appointments: orange, named, and tappable to edit — a life
      // event belongs on the calendar without pretending to be paid work.
      for (final p in personal)
        if (_bandRect(p.minutesOn(day).$1, p.minutesOn(day).$2) case final r?)
          Positioned(
            left: left + 1,
            width: colW - 2,
            top: r.top,
            height: r.height,
            child: LongPressDraggable<BusySlot>(
              data: p,
              maxSimultaneousDrags: _selecting || widget.onMovePersonal == null
                  ? 0
                  : 1,
              feedback: Material(
                color: Colors.transparent,
                child: SizedBox(
                  width: colW - 2,
                  height: r.height,
                  child: _PersonalBlock(
                    slot: p,
                    width: colW - 2,
                    height: r.height,
                    dragging: true,
                  ),
                ),
              ),
              childWhenDragging: Opacity(
                opacity: 0.25,
                child: _PersonalBlock(
                  slot: p,
                  width: colW - 2,
                  height: r.height,
                ),
              ),
              onDragStarted: () => unawaited(HapticFeedback.selectionClick()),
              child: _PersonalBlock(
                slot: p,
                width: colW - 2,
                height: r.height,
                onTap: widget.onEditPersonal == null
                    ? null
                    : () => widget.onEditPersonal!(p),
              ),
            ),
          ),
      // In-progress block-off drag preview on this column.
      if (_dragCol == col && _dragStartMin != null && _dragEndMin != null)
        if (_bandRect(_dragStartMin!, _dragEndMin!) case final r?)
          Positioned(
            left: left + 1,
            width: colW - 2,
            top: r.top,
            height: r.height,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: err.withValues(alpha: 0.18),
                border: Border.all(color: err.withValues(alpha: 0.5)),
              ),
            ),
          ),
    ];

    // Empty-slot gesture layer: drag vertically to block off hours, and a
    // DragTarget so a picked-up job can be dropped here to reschedule.
    children.add(
      Positioned(
        left: left,
        width: colW,
        top: 0,
        height: totalHeight,
        child: DragTarget<Object>(
          // Jobs and personal appointments are both dropped the same way, so
          // one target handles both and routes by type.
          onWillAcceptWithDetails: (d) =>
              d.data is Job ||
              (d.data is BusySlot && widget.onMovePersonal != null),
          onAcceptWithDetails: (d) {
            final box = context.findRenderObject() as RenderBox?;
            if (box == null) return;
            final localY = box.globalToLocal(d.offset).dy + _scroll.offset;
            final snapped = _snap(_minFor(localY));
            final at = DateTime(
              day.year,
              day.month,
              day.day,
              snapped ~/ 60,
              snapped % 60,
            );
            switch (d.data) {
              case final Job job:
                widget.onReschedule(job, at);
              case final BusySlot slot:
                widget.onMovePersonal?.call(slot, at);
            }
          },
          // Block off time with a LONG-PRESS then drag — never a plain drag, so
          // scrolling the grid can't block hours off by accident. A short haptic
          // confirms the moment it's armed.
          builder: (context, cand, rej) => GestureDetector(
            behavior: HitTestBehavior.translucent,
            // Tap a blocked band to free it back up.
            onTapUp: (e) {
              if (_selecting || widget.onRemoveBlock == null) return;
              final min = _minFor(e.localPosition.dy);
              // Only hand-placed blocks are tappable to free. Off-hours are
              // derived from the schedule, and a personal appointment has its
              // own tap (edit), so neither is undone from here. Spans come
              // clipped to this day, so a block running past midnight is
              // matched on the day it ends on too.
              for (final s in widget.availability.blocksOn(day)) {
                final (sMin, eMin) = s.minutesOn(day);
                if (min >= sMin && min <= eMin) {
                  widget.onRemoveBlock!(s);
                  return;
                }
              }
            },
            onLongPressStart: (e) {
              if (_selecting) return;
              unawaited(HapticFeedback.selectionClick());
              setState(() {
                _dragCol = col;
                _dragStartMin = _snap(_minFor(e.localPosition.dy));
                _dragEndMin = _dragStartMin! + widget.snapMinutes;
              });
            },
            onLongPressMoveUpdate: (e) {
              if (_dragCol != col) return;
              setState(
                () => _dragEndMin = _snap(_minFor(e.localPosition.dy)).clamp(
                  _dragStartMin! + widget.snapMinutes,
                  widget.endHour * 60,
                ),
              );
            },
            onLongPressEnd: (_) {
              if (_dragCol == col &&
                  _dragEndMin! - _dragStartMin! >= widget.snapMinutes) {
                final s = _dragStartMin!;
                final en = _dragEndMin!;
                widget.onBlockTime(
                  DateTime(day.year, day.month, day.day, s ~/ 60, s % 60),
                  DateTime(day.year, day.month, day.day, en ~/ 60, en % 60),
                );
              }
              setState(() {
                _dragCol = null;
                _dragStartMin = null;
                _dragEndMin = null;
              });
            },
            child: cand.isNotEmpty
                ? ColoredBox(color: accent.withValues(alpha: 0.06))
                : const SizedBox.expand(),
          ),
        ),
      ),
    );

    // Job blocks on this day.
    for (final b in widget.blocks.where((b) => _sameDay(b.start, day))) {
      final startMin = b.start.hour * 60 + b.start.minute;
      final top = _yFor(startMin);
      final h = (b.minutes / 60 * widget.hourHeight).clamp(22.0, totalHeight);
      final selected = widget.selectedJobIds.contains(b.job.id);
      final card = _JobBlock(
        block: b,
        width: colW - 4,
        height: h,
        selected: selected,
      );
      children.add(
        Positioned(
          left: left + 2,
          width: colW - 4,
          top: top.clamp(0.0, totalHeight - h),
          height: h,
          child: LongPressDraggable<Job>(
            data: b.job,
            maxSimultaneousDrags: _selecting ? 0 : 1,
            feedback: Material(
              color: Colors.transparent,
              child: SizedBox(
                width: colW - 4,
                height: h,
                child: _JobBlock(
                  block: b,
                  width: colW - 4,
                  height: h,
                  selected: true,
                  dragging: true,
                ),
              ),
            ),
            childWhenDragging: Opacity(opacity: 0.25, child: card),
            onDragStarted: () => unawaited(HapticFeedback.selectionClick()),
            // Tap opens the job (or toggles it while a multi-selection is
            // active); long-press-drag reschedules — kept off the tap handler
            // so the two never fight.
            child: GestureDetector(
              onTap: () => _selecting
                  ? widget.onToggleSelect?.call(b.job)
                  : widget.onTapJob(b.job),
              child: card,
            ),
          ),
        ),
      );
    }

    return children;
  }

  Widget _nowLine(double gutter, double colW) {
    final now = DateTime.now();
    final col = now.difference(widget.weekStart).inDays;
    if (col < 0 || col > 6) return const SizedBox.shrink();
    final nowMin = now.hour * 60 + now.minute;
    if (nowMin < widget.startHour * 60 || nowMin > widget.endHour * 60) {
      return const SizedBox.shrink();
    }
    final left = gutter + col * colW;
    return Positioned(
      left: left,
      width: colW,
      top: _yFor(nowMin) - 1,
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: context.colors.error,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Container(height: 2, color: context.colors.error),
          ),
        ],
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _hourLabel(int h) {
    if (Fmt.use24Hour) return h.toString().padLeft(2, '0');
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '$h12${h < 12 ? 'a' : 'p'}';
  }
}

class _DayHeaderRow extends StatelessWidget {
  const _DayHeaderRow({
    required this.gutter,
    required this.days,
    required this.isToday,
  });
  final double gutter;
  final List<DateTime> days;
  final bool Function(DateTime) isToday;

  @override
  Widget build(BuildContext context) {
    final accent = context.portal.accent;
    return Padding(
      padding: const EdgeInsets.only(bottom: Sp.s4),
      child: Row(
        children: [
          SizedBox(width: gutter),
          for (final d in days)
            Expanded(
              child: Column(
                children: [
                  Text(
                    Fmt.weekday(d).toUpperCase(),
                    style: context.textStyles.labelSmall?.copyWith(
                      color: context.colors.onSurface.withValues(alpha: 0.5),
                      fontSize: 10,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isToday(d) ? accent : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${d.day}',
                      style: context.textStyles.labelMedium?.copyWith(
                        color: isToday(d)
                            ? context.portal.onAccent
                            : context.colors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Seven columns on a phone leaves about 50 logical pixels each, so a block's
/// label has roughly six characters per line to work with. At the normal size
/// every title collapsed to "QA …" and "Dentist" broke mid-word into
/// "Denti/st". Below this width the block drops to a smaller face, wraps to as
/// many lines as its height allows, and stops repeating the start time — the
/// block's position on the rail already says when it is.
const double _narrowColumn = 78;

/// How many lines of [fontSize] text fit in a block [height] logical pixels
/// tall, after its own padding. At least one, so a 15-minute job still shows
/// something.
int _linesThatFit(double height, double fontSize) =>
    ((height - 8) / (fontSize * 1.25)).floor().clamp(1, 3);

/// A personal appointment on the grid — the dentist, a kid's game. Orange and
/// visibly not a job, but it holds its slot the same way, because the hour is
/// gone either way.
class _PersonalBlock extends StatelessWidget {
  const _PersonalBlock({
    required this.slot,
    required this.width,
    required this.height,
    this.onTap,
    this.dragging = false,
  });
  final BusySlot slot;
  final double width;
  final double height;
  final VoidCallback? onTap;
  final bool dragging;

  @override
  Widget build(BuildContext context) {
    const color = personalEventColor;
    final label = slot.reason.trim().isEmpty
        ? context.l10n.calendarPersonalEvent
        : slot.reason.trim();
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color.withValues(alpha: dragging ? 0.95 : 0.18),
          borderRadius: BorderRadius.circular(Rd.small),
          border: const Border(left: BorderSide(color: color, width: 3)),
          boxShadow: dragging
              ? [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 8)]
              : null,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        child: () {
          final size = width < _narrowColumn ? 9.0 : 11.0;
          return Text(
            label,
            maxLines: _linesThatFit(height, size),
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: size,
              height: 1.15,
              color: dragging ? Colors.white : context.colors.onSurface,
            ),
          );
        }(),
      ),
    );
  }
}

class _JobBlock extends StatelessWidget {
  const _JobBlock({
    required this.block,
    required this.width,
    required this.height,
    this.selected = false,
    this.dragging = false,
  });
  final WeekBlock block;
  final double width;
  final double height;
  final bool selected;
  final bool dragging;

  @override
  Widget build(BuildContext context) {
    final color = jobStatusColor(block.job.status);
    final narrow = width < _narrowColumn;
    final size = narrow ? 9.0 : 11.0;
    // The start time is redundant in a narrow column - the block already sits
    // at that hour on the rail - and it was stealing the only line the title
    // had, so every job read "QA …".
    final showTime = !narrow && height >= 40;
    return Container(
      decoration: BoxDecoration(
        color: color.withValues(alpha: dragging ? 0.95 : 0.16),
        borderRadius: BorderRadius.circular(Rd.small),
        border: Border(left: BorderSide(color: color, width: 3)),
        boxShadow: dragging
            ? [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 8)]
            : null,
      ),
      foregroundDecoration: selected
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(Rd.small),
              border: Border.all(color: color, width: 2),
            )
          : null,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              block.job.serviceTitle,
              maxLines: showTime ? 1 : _linesThatFit(height, size),
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: size,
                height: 1.15,
                color: dragging ? Colors.white : context.colors.onSurface,
              ),
            ),
          ),
          if (showTime)
            Text(
              Fmt.time(block.start),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.labelSmall?.copyWith(
                fontSize: 10,
                color: dragging
                    ? Colors.white70
                    : context.colors.onSurface.withValues(alpha: 0.6),
              ),
            ),
        ],
      ),
    );
  }
}
