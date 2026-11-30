import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/theme/app_colors.dart';
import 'package:hometown_workforce/core/theme/portal_theme.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';

/// The hero of the contractor home: one big tonal card that answers
/// "what's my day?" at a glance — today's estimated money + job count, and a
/// LIVE status line that reflects the real clock: what's happening right now,
/// what's next, or what's already done today. The visual anchor of the
/// dashboard (fintech-grade).
class HeroTodayCard extends ConsumerWidget {
  const HeroTodayCard({required this.summary, super.key});
  final DashboardSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final portal = context.portal;
    // ALL jobs (including completed/in-progress) so the live line can reflect
    // the true state of the day — upcomingJobsProvider hides completed work.
    final jobsAsync = ref.watch(allJobsProvider);
    final isLoading = jobsAsync.isLoading && !jobsAsync.hasValue;
    final allJobs = jobsAsync.value ?? const [];
    final focus = _DayFocus.from(allJobs, DateTime.now());

    final c = context.colors;
    // A dark tonal surface (consistent with the rest of the home) lifted by a
    // soft accent tint + border + glow — premium without a saturated block of
    // color that fights the rest of the screen. Accent lives in the numbers.
    final onCard = c.onSurface;
    // Tapping the card opens the job it's spotlighting (the one in the live
    // line) — not the whole list. Falls back to the list when there's no
    // specific job (done/empty states).
    final focusJob = focus.job;
    return GestureDetector(
      onTap: () => focusJob != null
          ? context.push('/job/${focusJob.id}')
          : context.push(AppRoutes.jobs.path),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(Sp.s20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Rd.xl + 4),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.alphaBlend(
                portal.accent.withValues(alpha: 0.16),
                c.surfaceContainerHigh,
              ),
              c.surfaceContainerHigh,
            ],
          ),
          border: Border.all(color: portal.accent.withValues(alpha: 0.28)),
          boxShadow: [
            BoxShadow(
              color: portal.accent.withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Eyebrow: just the section label (the header already shows date).
            Row(
              children: [
                Icon(
                  AppIcons.sparkleFill,
                  size: 13,
                  color: portal.accentStrong,
                ),
                const SizedBox(width: Sp.s6),
                LabelText.s(
                  l10n.dashFocusTitle.toUpperCase(),
                  color: portal.accentStrong,
                ),
              ],
            ),
            const SizedBox(height: Sp.s16),
            // Two halves of the pipeline, each with its own money and count.
            //
            // Jason: "Approved Jobs [...] jobs whos start date has been
            // assigned but the start date/time has not arrived yet [...] you
            // have enough space to the right of Upcoming Jobs to have Pending
            // Jobs [...] jobs that are still waiting for an assigned date.
            // This way contractors know, they need to check back on these."
            //
            // Money on both sides, not just the left, because the reason he
            // wants pending visible is the revenue sitting in it: "it tells
            // the contractor what revenue they can expect from the jobs that
            // haven't started." The two amounts never overlap — a job is
            // dated or it is not.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _HeroStat(
                    caption: l10n.dashHeroApproved,
                    value: Fmt.money(summary.estimatedTotal),
                    label: l10n.dashHeroApprovedJobs(summary.upcomingCount),
                    valueColor: portal.accentStrong,
                    labelColor: onCard.withValues(alpha: 0.6),
                    captionColor: onCard.withValues(alpha: 0.45),
                  ),
                ),
                Container(
                  width: 1,
                  height: 52,
                  margin: const EdgeInsets.symmetric(horizontal: Sp.s16),
                  color: c.outline.withValues(alpha: 0.3),
                ),
                Expanded(
                  child: _HeroStat(
                    caption: l10n.dashHeroPending,
                    value: Fmt.money(summary.pendingTotal),
                    label: l10n.dashHeroPendingJobs(summary.pendingCount),
                    // Deliberately not the accent: pending is not money in
                    // hand, and colouring it the same as booked work would
                    // read as a bigger pipeline than there is.
                    valueColor: onCard,
                    labelColor: onCard.withValues(alpha: 0.6),
                    captionColor: onCard.withValues(alpha: 0.45),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Sp.s16),
            // The LIVE status line — changes with the clock and with what's
            // available (in-progress > next up > done today > all clear). While
            // jobs are still loading, show a quiet skeleton instead of a false
            // "all clear".
            if (isLoading)
              const _FocusLineSkeleton()
            else
              _FocusLine(
                focus: focus,
                portal: portal,
                l10n: l10n,
                overdueCount: summary.overdueCount,
              ),
          ],
        ),
      ),
    );
  }
}

/// Which kind of "what's happening" line to show, chosen by the real clock.
enum _FocusKind { now, next, doneToday, allDone, empty }

/// Picks the single most relevant thing to surface about today, given the
/// wall clock. Priority: a job in progress right now > the next upcoming job >
/// what was finished today > a clean "all done" / "all clear".
class _DayFocus {
  const _DayFocus({
    required this.kind,
    this.job,
    this.doneCount = 0,
    this.isOverdue = false,
  });

  factory _DayFocus.from(List<Job> jobs, DateTime now) {
    Job? inProgress; // explicit inProgress status, earliest scheduled
    Job? overdueToday; // scheduled today, time passed, still open
    Job? nextUp; // earliest scheduled in the future
    var doneToday = 0;

    for (final j in jobs) {
      if (j.status == JobStatus.cancelled) continue;

      if (j.status == JobStatus.completed) {
        final done = j.completedAt ?? j.scheduledAt;
        if (done != null && _sameDay(done, now)) doneToday++;
        continue;
      }

      if (j.status == JobStatus.inProgress) {
        if (inProgress == null ||
            _earlier(j.scheduledAt, inProgress.scheduledAt)) {
          inProgress = j;
        }
        continue;
      }

      final at = j.scheduledAt;
      if (at == null) continue;
      if (at.isAfter(now)) {
        if (nextUp == null || at.isBefore(nextUp.scheduledAt!)) nextUp = j;
      } else if (_sameDay(at, now)) {
        // Scheduled earlier today but not marked started — treat as "running".
        if (overdueToday == null || at.isAfter(overdueToday.scheduledAt!)) {
          overdueToday = j;
        }
      }
    }

    // Priority 1: something is actively running right now.
    if (inProgress != null) {
      return _DayFocus(kind: _FocusKind.now, job: inProgress);
    }
    // Priority 2: a job scheduled earlier TODAY that was never started — it's
    // slipping away and must not be buried under a job for next week. It only
    // yields to a future job that's ALSO today (that one is genuinely "next").
    final nextIsToday = nextUp != null && _sameDay(nextUp.scheduledAt!, now);
    if (overdueToday != null && !nextIsToday) {
      return _DayFocus(
        kind: _FocusKind.now,
        job: overdueToday,
        isOverdue: true,
      );
    }
    // Priority 3: the next upcoming job (today-later or a future day).
    if (nextUp != null) {
      return _DayFocus(kind: _FocusKind.next, job: nextUp);
    }
    // Priority 4: a leftover overdue (only reached if there was a future job
    // today that already won above — keep the overdue visible as a fallback).
    if (overdueToday != null) {
      return _DayFocus(
        kind: _FocusKind.now,
        job: overdueToday,
        isOverdue: true,
      );
    }
    // Priority 5: nothing pending, but work was finished today.
    if (doneToday > 0) {
      return _DayFocus(kind: _FocusKind.allDone, doneCount: doneToday);
    }
    // Priority 6: genuinely empty.
    return const _DayFocus(kind: _FocusKind.empty);
  }

  static bool _earlier(DateTime? a, DateTime? b) {
    if (a == null) return false;
    if (b == null) return true;
    return a.isBefore(b);
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  final _FocusKind kind;

  /// The job to name (for `now`/`next`); null for `doneToday`/`allDone`/`empty`.
  final Job? job;

  /// Count of jobs completed today (for `doneToday`/`allDone`).
  final int doneCount;

  /// For `now`: true when the job's scheduled time already passed (so we frame
  /// it as "right now / running late" rather than "starting").
  final bool isOverdue;
}

/// The live status pill inside the hero. Title + detail + trailing time/badge,
/// all driven by [_DayFocus].
class _FocusLine extends StatelessWidget {
  const _FocusLine({
    required this.focus,
    required this.portal,
    required this.l10n,
    this.overdueCount = 0,
  });

  /// Open jobs whose date has already passed. Shown when nothing is upcoming,
  /// so they are not silently dropped now that they no longer count as
  /// pipeline.
  final int overdueCount;
  final _DayFocus focus;
  final PortalTheme portal;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final accent = portal.accent;

    final (IconData icon, String title, String detail, Color titleColor) =
        _content(c, accent);

    // Overdue is framed as a live, urgent state in amber — NOT a struck-out,
    // greyed-out "lost" thing (that reads as cancelled to a non-tech user).
    final isLive = focus.kind == _FocusKind.now;
    final liveColor = focus.isOverdue ? AppColors.warning : accent;

    // Trailing: the job's time for now/next, kept fully legible (urgent, not
    // crossed out). For a "next up" job that is NOT today, show the day too —
    // "5:30 AM" alone reads as today and confuses (Abraham caught this).
    Widget? trailing;
    if (focus.kind == _FocusKind.now || focus.kind == _FocusKind.next) {
      final at = focus.job?.scheduledAt;
      if (at != null) {
        final now = DateTime.now();
        final isToday = _DayFocus._sameDay(at, now);
        final label = isToday
            ? Fmt.time(at)
            : '${Fmt.relativeDay(at, today: l10n.dateToday, tomorrow: l10n.dateTomorrow)} ${Fmt.time(at)}';
        trailing = Text(
          label,
          textAlign: TextAlign.end,
          style: context.textStyles.titleSmall?.copyWith(
            color: isLive ? liveColor : accent,
            fontWeight: FontWeight.w800,
          ),
        );
      }
    }

    // Jobs past their date no longer count as pipeline, so they need saying
    // out loud. Only the empty state names them in the line above, and that
    // state needs *nothing else at all* to be happening — one job booked next
    // week and six stale ones would show the booked job and hide the six.
    final showsOverdueAlready =
        focus.kind == _FocusKind.empty && overdueCount > 0;
    final overdueNote = overdueCount > 0 && !showsOverdueAlready
        ? Padding(
            padding: const EdgeInsets.only(top: Sp.s8),
            child: Row(
              children: [
                const Icon(
                  AppIcons.schedule,
                  size: 14,
                  color: AppColors.warning,
                ),
                const SizedBox(width: Sp.s6),
                Expanded(
                  child: Text(
                    l10n.dashHeroToCloseOutCount(overdueCount),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.labelSmall?.copyWith(
                      color: AppColors.warning,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          )
        : null;

    final line = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: Sp.s14, vertical: Sp.s12),
      decoration: BoxDecoration(
        color: c.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(Rd.large),
      ),
      child: Row(
        children: [
          // A pulsing dot marks ANY live job (in-progress or overdue); the dot
          // colour distinguishes urgent-amber from running-accent. Other states
          // use their contextual icon.
          if (isLive)
            _PulseDot(color: liveColor)
          else
            Icon(icon, size: 18, color: titleColor),
          const SizedBox(width: Sp.s10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.textStyles.labelSmall?.copyWith(
                    color: titleColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.titleSmall?.copyWith(
                    color: c.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: Sp.s8),
            trailing,
          ],
        ],
      ),
    );

    if (overdueNote == null) return line;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [line, overdueNote],
    );
  }

  (IconData, String, String, Color) _content(ColorScheme c, Color accent) {
    final muted = c.onSurface.withValues(alpha: 0.6);
    switch (focus.kind) {
      case _FocusKind.now:
        return (
          AppIcons.schedule,
          focus.isOverdue ? l10n.dashHeroOverdue : l10n.dashHeroNow,
          focus.job?.serviceTitle ?? l10n.dashHeroNowHint,
          focus.isOverdue ? AppColors.warning : accent,
        );
      case _FocusKind.next:
        return (
          AppIcons.schedule,
          l10n.dashHeroNext,
          focus.job?.serviceTitle ?? '',
          accent,
        );
      case _FocusKind.doneToday:
      case _FocusKind.allDone:
        return (
          AppIcons.check,
          l10n.dashHeroDoneToday,
          l10n.dashHeroDoneTodayCount(focus.doneCount),
          muted,
        );
      case _FocusKind.empty:
        // "All clear" is only true if there is genuinely nothing. Jobs whose
        // date has passed and were never closed out are not clear — they are
        // the reason the card used to claim six upcoming jobs and no jobs
        // scheduled in the same breath.
        if (overdueCount > 0) {
          return (
            AppIcons.schedule,
            l10n.dashHeroToCloseOut,
            l10n.dashHeroToCloseOutCount(overdueCount),
            AppColors.warning,
          );
        }
        return (
          AppIcons.sparkle,
          l10n.dashHeroNoNext,
          l10n.dashHeroNoNextHint,
          muted,
        );
    }
  }
}

/// A quiet placeholder shown in the live-line slot while jobs load, so the
/// hero never flashes a false "all clear".
class _FocusLineSkeleton extends StatelessWidget {
  const _FocusLineSkeleton();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget bar(double w, double h) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: c.onSurface.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(Rd.small),
      ),
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: Sp.s14, vertical: Sp.s14),
      decoration: BoxDecoration(
        color: c.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(Rd.large),
      ),
      child: Row(
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: c.onSurface.withValues(alpha: 0.10),
            ),
          ),
          const SizedBox(width: Sp.s10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              bar(70, 9),
              const SizedBox(height: Sp.s6),
              bar(130, 12),
            ],
          ),
        ],
      ),
    );
  }
}

/// A small pulsing dot that signals a live, in-progress job.
class _PulseDot extends StatefulWidget {
  const _PulseDot({required this.color});
  final Color color;

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 18,
      height: 18,
      child: Center(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            return Stack(
              alignment: Alignment.center,
              children: [
                // Expanding soft halo.
                Container(
                  width: 8 + t * 10,
                  height: 8 + t * 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.color.withValues(alpha: 0.25 * (1 - t)),
                  ),
                ),
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.color,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.caption,
    required this.value,
    required this.label,
    required this.valueColor,
    required this.labelColor,
    required this.captionColor,
  });

  /// Which half of the pipeline this is: Approved or Pending. Without it two
  /// dollar amounts sit side by side with nothing saying which is which.
  final String caption;
  final String value;
  final String label;
  final Color valueColor;
  final Color labelColor;
  final Color captionColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          caption.toUpperCase(),
          style: context.textStyles.labelSmall?.copyWith(
            color: captionColor,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: Sp.s4),
        // Two amounts now share a row that used to hold one, so a five-figure
        // pipeline has half the width it had. Shrink the digits rather than
        // clip them: a truncated price is worse than a small one.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            maxLines: 1,
            style: context.textStyles.headlineMedium?.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
        ),
        const SizedBox(height: Sp.s6),
        Text(
          label,
          style: context.textStyles.labelMedium?.copyWith(color: labelColor),
        ),
      ],
    );
  }
}
