import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_fab.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/notification_bell.dart';
import 'package:hometown_workforce/core/widgets/premium_gate.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/core/widgets/skeleton_loader.dart';
import 'package:hometown_workforce/core/widgets/week_calendar.dart';
import 'package:hometown_workforce/features/account/presentation/avatar_menu_sheet.dart';
import 'package:hometown_workforce/features/schedule/data/appointments_api.dart';
import 'package:hometown_workforce/features/schedule/presentation/appointment_status.dart';

/// C-03: the consumer's bookings on a swipeable week calendar — busy days
/// dotted, the selected day's appointments below. Online first with a Hive
/// snapshot fallback so it works offline. The FAB opens the AI booking chat.
class ConsumerSchedulePage extends ConsumerStatefulWidget {
  const ConsumerSchedulePage({super.key});

  @override
  ConsumerState<ConsumerSchedulePage> createState() =>
      _ConsumerSchedulePageState();
}

class _ConsumerSchedulePageState extends ConsumerState<ConsumerSchedulePage> {
  late DateTime _selected = _todayDate();

  static DateTime _todayDate() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appointments = ref.watch(consumerAppointmentsProvider);
    // Your bookings need an account (they sync + reminders reach you anywhere).
    // Anon gets the sign-in teaser instead of an empty list that misleadingly
    // implies they can already book.
    final needsSignIn =
        gateReasonFor(ref, GateTier.signedIn) != GateReason.unlocked;

    return AppPageScaffold(
      title: l10n.scheduleTitle,
      actions: const [NotificationBell(), ShellAvatarButton()],
      scrollable: false,
      padding: EdgeInsets.zero,
      floatingActionButton: needsSignIn
          ? null
          : AppFab(
              icon: AppIcons.search,
              tooltip: l10n.searchPrompt,
              onPressed: () => context.push('/search/results'),
            ),
      body: needsSignIn
          ? const Padding(
              padding: EdgeInsets.all(Sp.s16),
              child: PremiumTeaser(
                reason: GateReason.needsSignIn,
                next: '/schedule',
              ),
            )
          : appointments.when(
        loading: () => const _Loading(),
        error: (_, _) => const _Empty(),
        data: (rows) {
          if (rows.isEmpty) return const _Empty();
          final busy = <DateTime>{
            for (final a in rows)
              if (a.startsAt != null)
                DateTime(a.startsAt!.year, a.startsAt!.month, a.startsAt!.day),
          };
          final dayItems =
              rows
                  .where(
                    (a) => a.startsAt != null && _sameDay(a.startsAt!, _selected),
                  )
                  .toList()
                ..sort((a, b) => a.startsAt!.compareTo(b.startsAt!));
          // Upcoming = future appointments not already shown under the selected
          // day, so the agenda always surfaces what's next instead of an empty
          // "nothing today" when bookings exist on other days.
          final nowDay = _todayDate();
          final upcoming =
              rows
                  .where(
                    (a) =>
                        a.startsAt != null &&
                        !a.startsAt!.isBefore(nowDay) &&
                        !_sameDay(a.startsAt!, _selected),
                  )
                  .toList()
                ..sort((a, b) => a.startsAt!.compareTo(b.startsAt!));
          return Column(
            children: [
              WeekCalendar(
                selectedDay: _selected,
                busyDays: busy,
                onSelect: (d) => setState(() => _selected = d),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async =>
                      ref.invalidate(consumerAppointmentsProvider),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s12, Sp.s16, 96),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: Sp.s8),
                        child: LabelText.s(
                          Fmt.weekdayFull(_selected).toUpperCase(),
                        ),
                      ),
                      if (dayItems.isEmpty)
                        DayAgendaEmpty(message: l10n.scheduleDayEmpty)
                      else
                        for (final a in dayItems) ...[
                          _AppointmentCard(appointment: a),
                          const SizedBox(height: Sp.s10),
                        ],
                      // Always surface what's next, even when the selected day
                      // is empty — the agenda shouldn't feel dead on a free day.
                      if (upcoming.isNotEmpty) ...[
                        const SizedBox(height: Sp.s16),
                        LabelText.s(l10n.scheduleUpcoming, uppercase: true),
                        const SizedBox(height: Sp.s8),
                        for (final a in upcoming) ...[
                          _AppointmentCard(appointment: a),
                          const SizedBox(height: Sp.s10),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({required this.appointment});

  final ConsumerAppointment appointment;

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    final when = a.startsAt == null ? null : Fmt.dayMonthTime(a.startsAt!);
    return SectionCard(
      onTap: () => context.push('/schedule/${a.id}'),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: TitleText.s(a.serviceTitle, maxLines: 1)),
                    const SizedBox(width: Sp.s8),
                    apptStatusPill(context, a.status),
                  ],
                ),
                const SizedBox(height: Sp.s4),
                BodyText.s(
                  a.contractorName.isEmpty
                      ? context.l10n.scheduleYourPro
                      : a.contractorName,
                  muted: true,
                  maxLines: 1,
                ),
                if (when != null) ...[
                  const SizedBox(height: Sp.s4),
                  Row(
                    children: [
                      Icon(
                        AppIcons.schedule,
                        size: 13,
                        color: context.colors.onSurface.withValues(alpha: 0.5),
                      ),
                      const SizedBox(width: Sp.s4),
                      BodyText.s(when, muted: true),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Icon(
            AppIcons.chevronRight,
            size: 16,
            color: context.colors.onSurface.withValues(alpha: 0.4),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: [
      SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.6,
        child: EmptyStateView(
          icon: AppIcons.schedule,
          title: context.l10n.scheduleTitle,
          message: context.l10n.scheduleEmpty,
        ),
      ),
    ],
  );
}

class _Loading extends StatelessWidget {
  const _Loading();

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
