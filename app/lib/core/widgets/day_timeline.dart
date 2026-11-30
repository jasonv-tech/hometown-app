import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/theme/app_colors.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// An item placed on the day timeline at a specific time.
class TimelineItem {
  const TimelineItem({
    required this.at,
    required this.title,
    this.subtitle,
    this.endsAt,
    this.accentColor,
    this.outsideHours = false,
    this.overlaps = false,
    this.onTap,
  });
  final DateTime at;
  final String title;
  final String? subtitle;

  /// End of the job's window, shown as "start – end" so collisions are visible.
  final DateTime? endsAt;

  /// The status color for the left rail (falls back to the portal accent).
  final Color? accentColor;
  final bool outsideHours;
  final bool overlaps;
  final VoidCallback? onTap;
}

/// A green work-hour band on the timeline (from availability).
class WorkBand {
  const WorkBand({required this.startMinutes, required this.endMinutes});
  final int startMinutes; // minutes from midnight
  final int endMinutes;
}

/// An item resolved to a box on the rail: sized by its duration and, when it
/// collides with others, given one of [lanes] side-by-side columns.
class _Placed {
  const _Placed({
    required this.item,
    required this.top,
    required this.height,
    required this.lane,
    required this.lanes,
  });
  final TimelineItem item;
  final double top;
  final double height;
  final int lane;
  final int lanes;
}

/// A vertical hour rail (configurable range) that shades work-hour bands from
/// availability and positions [items] by their time. Outside-hours items get an
/// amber badge. On open it scrolls to the first job (or the current hour) so
/// the day never opens on an empty pre-dawn rail, and a live "now" line marks
/// the current time when today is shown.
class DayTimeline extends StatefulWidget {
  const DayTimeline({
    required this.items,
    super.key,
    this.bands = const [],
    this.busyBands = const [],
    this.isToday = false,
    this.startHour = 6,
    this.endHour = 21,
    this.hourHeight = 64,
  });

  final List<TimelineItem> items;
  final List<WorkBand> bands;

  /// One-off blocked time (e.g. "out 9am–2pm"), drawn as a red hatch over the
  /// work hours.
  final List<WorkBand> busyBands;

  /// Whether the shown day is today — enables the live "now" line.
  final bool isToday;
  final int startHour;
  final int endHour;
  final double hourHeight;

  @override
  State<DayTimeline> createState() => _DayTimelineState();
}

class _DayTimelineState extends State<DayTimeline> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToFocus());
  }

  @override
  void didUpdateWidget(DayTimeline old) {
    super.didUpdateWidget(old);
    final firstChanged = _firstMin(old.items) != _firstMin(widget.items);
    if (firstChanged || old.isToday != widget.isToday) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToFocus());
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  int? _firstMin(List<TimelineItem> items) => items.isEmpty
      ? null
      : items
            .map((i) => i.at.hour * 60 + i.at.minute)
            .reduce((a, b) => a < b ? a : b);

  /// Jump so the first job (or, if none, the current hour / work-day start) sits
  /// near the top — the day opens on what matters, not 6 AM whitespace.
  void _scrollToFocus() {
    if (!_scroll.hasClients) return;
    var focusMin = _firstMin(widget.items);
    if (focusMin == null && widget.isToday) {
      final now = DateTime.now();
      focusMin = now.hour * 60 + now.minute;
    }
    focusMin ??= widget.bands.isNotEmpty
        ? widget.bands.first.startMinutes
        : null;
    if (focusMin == null) return;
    final target = (_yFor(focusMin) - widget.hourHeight * 0.5).clamp(
      0.0,
      _maxScroll(),
    );
    _scroll.jumpTo(target);
  }

  double _maxScroll() => _scroll.position.hasContentDimensions
      ? _scroll.position.maxScrollExtent
      : double.infinity;

  double _yFor(int minutesFromMidnight) =>
      ((minutesFromMidnight - widget.startHour * 60) / 60) * widget.hourHeight;

  /// A job with no end time reserves an hour, matching the calendar's default
  /// everywhere else.
  static const _fallbackMinutes = 60;

  /// Floor for a block's drawn height. A 15-minute job would otherwise be 16px
  /// tall and unreadable, so short jobs draw at a legible minimum instead of
  /// exactly to scale (the same trade-off every calendar app makes).
  static const _minBlockHeight = 52.0;

  int _startMinOf(TimelineItem i) => i.at.hour * 60 + i.at.minute;

  int _endMinOf(TimelineItem i) {
    final end = i.endsAt;
    if (end == null || !end.isAfter(i.at)) {
      return _startMinOf(i) + _fallbackMinutes;
    }
    return _startMinOf(i) + end.difference(i.at).inMinutes;
  }

  /// Resolve every item to a box: top and height from its real start/end, and
  /// a lane so two jobs booked over each other sit side by side instead of one
  /// covering the other. Items that only collide because of [_minBlockHeight]
  /// padding are NOT split - lanes come from the real times.
  List<_Placed> _placeItems(double totalHeight) {
    final sorted = [...widget.items]
      ..sort((a, b) => _startMinOf(a).compareTo(_startMinOf(b)));
    final placed = <_Placed>[];

    // Walk in start order, breaking into clusters of transitively overlapping
    // items. Every item in a cluster shares the cluster's lane count so their
    // widths line up.
    var cluster = <TimelineItem>[];
    var clusterEnd = -1;

    void flush() {
      if (cluster.isEmpty) return;
      final laneEnds = <int>[];
      final lanes = <int>[];
      for (final item in cluster) {
        final start = _startMinOf(item);
        var lane = laneEnds.indexWhere((e) => e <= start);
        if (lane == -1) {
          lane = laneEnds.length;
          laneEnds.add(0);
        }
        laneEnds[lane] = _endMinOf(item);
        lanes.add(lane);
      }
      for (var i = 0; i < cluster.length; i++) {
        final item = cluster[i];
        final top = _yFor(_startMinOf(item)).clamp(0.0, totalHeight);
        final bottom = _yFor(_endMinOf(item));
        placed.add(
          _Placed(
            item: item,
            top: top,
            height: (bottom - top).clamp(_minBlockHeight, double.infinity),
            lane: lanes[i],
            lanes: laneEnds.length,
          ),
        );
      }
      cluster = [];
      clusterEnd = -1;
    }

    for (final item in sorted) {
      if (cluster.isNotEmpty && _startMinOf(item) >= clusterEnd) flush();
      cluster.add(item);
      final end = _endMinOf(item);
      if (end > clusterEnd) clusterEnd = end;
    }
    flush();
    return placed;
  }

  /// Visible top/height for a band, correctly clipping BOTH ends to the rail's
  /// startHour..endHour window (clamping only `top` would stretch a band that
  /// begins before the window to full height).
  ({double top, double height})? _bandRect(int startMin, int endMin) {
    final winStart = widget.startHour * 60;
    final winEnd = widget.endHour * 60;
    final s = startMin.clamp(winStart, winEnd);
    final e = endMin.clamp(winStart, winEnd);
    if (e <= s) return null;
    return (top: _yFor(s), height: (e - s) / 60 * widget.hourHeight);
  }

  @override
  Widget build(BuildContext context) {
    final startHour = widget.startHour;
    final endHour = widget.endHour;
    final hourHeight = widget.hourHeight;
    final hours = endHour - startHour;
    final totalHeight = hours * hourHeight;
    final accent = context.portal.accent;
    final onSurface = context.colors.onSurface;
    final nowMin = DateTime.now().hour * 60 + DateTime.now().minute;
    final showNow =
        widget.isToday && nowMin >= startHour * 60 && nowMin <= endHour * 60;

    // The rail's usable width, needed up front to split colliding jobs into
    // side-by-side lanes.
    return LayoutBuilder(
      builder: (context, constraints) {
        final railWidth = (constraints.maxWidth - 56 - Sp.s12).clamp(
          1.0,
          double.infinity,
        );
        return SingleChildScrollView(
          controller: _scroll,
          padding: const EdgeInsets.symmetric(vertical: Sp.s8),
          child: SizedBox(
            height: totalHeight + hourHeight,
            child: Stack(
              children: [
                // Work-hour bands (green) behind everything.
                for (final b in widget.bands)
                  if (_bandRect(b.startMinutes, b.endMinutes) case final r?)
                    Positioned(
                      left: 56,
                      right: Sp.s12,
                      top: r.top,
                      height: r.height,
                      child: Container(
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(Rd.medium),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.18),
                          ),
                        ),
                      ),
                    ),
                // Blocked / time-off bands (red) over the work hours.
                for (final b in widget.busyBands)
                  if (_bandRect(b.startMinutes, b.endMinutes) case final r?)
                    Positioned(
                      left: 56,
                      right: Sp.s12,
                      top: r.top,
                      height: r.height,
                      child: Container(
                        decoration: BoxDecoration(
                          color: context.colors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(Rd.medium),
                          border: Border.all(
                            color: context.colors.error.withValues(alpha: 0.3),
                          ),
                        ),
                      ),
                    ),
                // Hour grid lines + labels.
                for (var h = startHour; h <= endHour; h++)
                  Positioned(
                    left: 0,
                    right: Sp.s12,
                    top: (h - startHour) * hourHeight,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 48,
                          child: Text(
                            _hourLabel(h),
                            textAlign: TextAlign.right,
                            style: context.textStyles.labelSmall?.copyWith(
                              color: onSurface.withValues(alpha: 0.72),
                            ),
                          ),
                        ),
                        const SizedBox(width: Sp.s8),
                        Expanded(
                          child: Container(
                            height: 1,
                            margin: const EdgeInsets.only(top: 7),
                            color: context.colors.outlineVariant.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                // Items as blocks: positioned by start time, sized by duration, and
                // split into lanes when they collide.
                for (final p in _placeItems(totalHeight))
                  Positioned(
                    top: p.top,
                    height: p.height,
                    left: 56 + p.lane * (railWidth / p.lanes),
                    width: railWidth / p.lanes,
                    // With the collision drawn as side-by-side lanes, the
                    // "Overlaps" chip says nothing the layout hasn't already said,
                    // and in a half-width lane it eats the title down to "QA Ov…".
                    child: _TimelineCard(
                      item: p.item,
                      showOverlapChip: p.lanes == 1,
                    ),
                  ),
                // Live "now" line — a thin accent rule with a dot on the rail,
                // shown only when today is on screen.
                if (showNow)
                  Positioned(
                    left: 44,
                    right: Sp.s12,
                    top: _yFor(nowMin),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: context.colors.error,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 2,
                            color: context.colors.error.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _hourLabel(int h) {
    final period = h < 12 ? 'AM' : 'PM';
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '$h12 $period';
  }
}

/// A job drawn as a calendar block. It fills the slot the rail gave it, so its
/// height IS its duration; the status color runs the full left edge to make
/// that length readable at a glance. Content is clipped rather than allowed to
/// overflow, so a 15-minute job in a short block degrades to its title.
class _TimelineCard extends StatelessWidget {
  const _TimelineCard({required this.item, this.showOverlapChip = true});
  final TimelineItem item;

  /// Off when the card already sits in a lane beside the job it collides with.
  final bool showOverlapChip;

  @override
  Widget build(BuildContext context) {
    final rail = item.outsideHours
        ? context.colors.error
        : (item.accentColor ?? context.portal.accent);
    final timeRange = item.endsAt == null
        ? Fmt.time(item.at)
        : '${Fmt.time(item.at)} – ${Fmt.time(item.endsAt!)}';
    return Padding(
      padding: const EdgeInsets.only(right: Sp.s4, bottom: Sp.s4),
      child: Material(
        color: context.colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(Rd.medium),
        clipBehavior: Clip.antiAlias,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: rail, width: 4)),
          ),
          child: InkWell(
            onTap: item.onTap,
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.topLeft,
                maxHeight: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.all(Sp.s10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TitleText.s(item.title, maxLines: 1),
                          ),
                          if (item.overlaps && showOverlapChip) ...[
                            const SizedBox(width: Sp.s6),
                            const _OverlapChip(),
                          ],
                        ],
                      ),
                      BodyText.s(
                        item.subtitle == null
                            ? timeRange
                            : '$timeRange · ${item.subtitle}',
                        muted: true,
                        maxLines: 1,
                      ),
                      if (item.outsideHours) ...[
                        const SizedBox(height: Sp.s4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Sp.s6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: context.colors.error.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(Rd.pill),
                          ),
                          child: Text(
                            context.l10n.availabilityOutsideHours,
                            style: context.textStyles.labelSmall?.copyWith(
                              color: context.colors.error,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The amber "Overlaps" chip reused on the day timeline.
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
