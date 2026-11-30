import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/router/scroll_to_top.dart';
import 'package:hometown_workforce/core/services/engagement_prompts.dart';
import 'package:hometown_workforce/core/storage/hive_service.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_fab.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/app_text_field.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/kpi_ticker_card.dart';
import 'package:hometown_workforce/core/widgets/notification_bell.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/core/widgets/skeleton_loader.dart';
import 'package:hometown_workforce/core/widgets/staggered_entrance.dart';
import 'package:hometown_workforce/core/widgets/sync_dot.dart';
import 'package:hometown_workforce/features/account/presentation/avatar_menu_sheet.dart';
import 'package:hometown_workforce/features/auth/data/auth_controller.dart';
import 'package:hometown_workforce/features/availability/data/availability_repository.dart';
import 'package:hometown_workforce/features/availability/domain/availability.dart';
import 'package:hometown_workforce/features/customers/data/customers_repository.dart';
import 'package:hometown_workforce/features/home_contractor/presentation/widgets/bento_action.dart';
import 'package:hometown_workforce/features/home_contractor/presentation/widgets/home_tiles_sheet.dart';
import 'package:hometown_workforce/features/home_contractor/presentation/widgets/hero_today_card.dart';
import 'package:hometown_workforce/features/invoices/data/invoices_repository.dart';
import 'package:hometown_workforce/features/jobs/data/job_text_parser_repository.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';
import 'package:hometown_workforce/features/jobs/presentation/new_job_sheet.dart';
import 'package:hometown_workforce/features/jobs/presentation/widgets/incoming_referrals_card.dart';
import 'package:hometown_workforce/features/messenger/presentation/new_sms_sheet.dart';
import 'package:hometown_workforce/features/notifications/data/notification_service.dart';
import 'package:hometown_workforce/features/settings/presentation/phone_settings_page.dart';
import 'package:hometown_workforce/features/store/domain/tool_rights.dart';
import 'package:hometown_workforce/features/subscription/data/entitlements_controller.dart';

/// The contractor home (K-01). In Phase B everything is computed locally from
/// Drift: the focus card, week strip, and KPIs read live job data and need no
/// network or account. The AI brief + cloud KPIs layer on top in Phase C.
class ContractorDashboardPage extends ConsumerStatefulWidget {
  const ContractorDashboardPage({super.key});

  @override
  ConsumerState<ContractorDashboardPage> createState() =>
      _ContractorDashboardPageState();
}

class _ContractorDashboardPageState
    extends ConsumerState<ContractorDashboardPage>
    with ScrollToTopMixin {
  @override
  final ScrollController scrollController = ScrollController();
  @override
  int get scrollToTopBranch => 0; // contractor tab 0 (Today)

  @override
  void initState() {
    super.initState();
    // OS home-screen "Text to job" quick action lands on /dash?action=texttojob.
    // Pop the New Job sheet (paste-a-message box on top) once we're mounted.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final uri = GoRouterState.of(context).uri;
      if (uri.queryParameters['action'] == 'texttojob') {
        unawaited(NewJobSheet.show(context));
      }
      unawaited(
        EngagementPrompts.onAppOpened(
          context,
          ref.read(notificationServiceProvider),
        ),
      );
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    listenScrollToTop();
    final summary = ref.watch(dashboardSummaryProvider);
    final eyebrow = Fmt.dayMonthTime(DateTime.now()).split(',').first;
    final firstName = ref.watch(authProvider)?.firstName;

    return AppPageScaffold(
      scrollController: scrollController,
      // Extra bottom padding so the stacked FABs never cover the last cards
      // (earnings / actions) — chrome must never occlude content. Sized for the
      // two stacked FABs (~56+56+gap) plus margin.
      padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s16, Sp.s16, 150),
      title: firstName == null || firstName.isEmpty
          ? context.l10n.dashHelloThere
          : context.l10n.dashGreeting(firstName),
      eyebrow: eyebrow,
      // Clean header: the amber setup badge is gone (its tasks live in the
      // welcome screen now), leaving a consistent sync + bell + avatar.
      actions: const [
        SyncDot(),
        NotificationBell(),
        ShellAvatarButton(),
      ],
      // Two FABs (Jason): the pen (send a text — the #1 Workforce action) sits
      // above the +, shown only to Workforce/tier2; the + goes straight to the
      // new-job form.
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ref.watch(hasTier2Provider)) ...[
            AppFab(
              heroTag: 'fab_text',
              icon: AppIcons.newText,
              tooltip: context.l10n.dashSendText,
              onPressed: () => unawaited(NewSmsSheet.show(context)),
            ),
            const SizedBox(height: Sp.s12),
          ],
          AppFab(
            heroTag: 'fab_job',
            icon: AppIcons.add,
            tooltip: context.l10n.jobNew,
            onPressed: () => NewJobSheet.show(context),
          ),
        ],
      ),
      body: summary.when(
        loading: () => const Column(
          children: [
            SkeletonCard(height: 140),
            SizedBox(height: Sp.s16),
            SkeletonCard(height: 120),
            SizedBox(height: Sp.s16),
            SkeletonCard(height: 88),
          ],
        ),
        error: (_, _) => Padding(
          padding: const EdgeInsets.only(top: Sp.s48),
          child: EmptyStateView(
            icon: AppIcons.job,
            title: context.l10n.errorGeneric,
            actionLabel: context.l10n.commonRetry,
            onAction: () => ref.invalidate(dashboardSummaryProvider),
          ),
        ),
        data: (s) => s.isEmpty
            ? _EmptyDashboard(onAddJob: () => NewJobSheet.show(context))
            : _Dashboard(summary: s),
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.summary});
  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    // Each top-level block fades + slides in on first paint (honors
    // reduced-motion). Section labels ride with the block below them.
    // Action-first order (UX research for non-tech users): the things a pro
    // does most — turn a text into a job + the quick actions — sit at the top;
    // the day's focus + week + earnings follow as glanceable context.
    // Premium dashboard order: a hero "your day" card anchors the screen,
    // then the text→job composer, then a bento grid of actions with clear
    // hierarchy, then the week + earnings as secondary context.
    return StaggeredEntrance(
      children: [
        HeroTodayCard(summary: summary),
        // A job another pro handed you, above everything else: it expires, and
        // until now the only way to answer one was to open the web portal.
        const IncomingReferralsCard(),
        const _BusinessLineCard(),
        const SizedBox(height: Sp.s16),
        const _TextToJobPrompt(),
        const SizedBox(height: Sp.s20),
        const _BentoActions(),
        const SizedBox(height: Sp.s24),
        _SectionLabel(
          context.l10n.dashWeekAhead,
          child: _WeekStrip(week: summary.weekByDay),
        ),
        const SizedBox(height: Sp.s20),
        const _EarningsRow(),
      ],
    );
  }
}

/// Business-line shortcut on the home screen: the contractor's number front
/// and center with a one-tap copy, so they can hand it out without digging
/// into Settings. Renders only when the line is active (Tier 2 + provisioned);
/// otherwise it stays out of the way. Tapping the card opens full settings.
class _BusinessLineCard extends ConsumerWidget {
  const _BusinessLineCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(phoneSettingsProvider).value;
    if (settings == null || !settings.isActive || settings.number == null) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final formatted = _formatUsNumber(settings.number!);
    return Padding(
      padding: const EdgeInsets.only(top: Sp.s12),
      child: SectionCard(
        onTap: () => context.push(AppRoutes.phoneSettings.path),
        child: Row(
          children: [
            Icon(AppIcons.messages, size: 20, color: context.portal.accent),
            const SizedBox(width: Sp.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LabelText.s(
                    l10n.phoneNumber,
                    uppercase: true,
                    color: context.portal.accentStrong,
                  ),
                  const SizedBox(height: 2),
                  TitleText.s(formatted),
                  const SizedBox(height: Sp.s4),
                  BodyText.s(l10n.selfBookHint, muted: true),
                ],
              ),
            ),
            IconButton.filledTonal(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: settings.number!));
                if (context.mounted) {
                  AppSnackBar.success(context, l10n.phoneCopied);
                }
              },
              icon: const Icon(AppIcons.copy, size: 18),
              tooltip: l10n.phoneCopy,
            ),
          ],
        ),
      ),
    );
  }

  /// +14705550199 → (470) 555-0199.
  static String _formatUsNumber(String raw) {
    final d = raw.replaceAll(RegExp('[^0-9]'), '');
    if (d.length == 11 && d.startsWith('1')) {
      return '(${d.substring(1, 4)}) ${d.substring(4, 7)}-${d.substring(7)}';
    }
    if (d.length == 10) {
      return '(${d.substring(0, 3)}) ${d.substring(3, 6)}-${d.substring(6)}';
    }
    return raw;
  }
}

/// An uppercase section label stacked above its content, so the pair animates
/// together as one entrance block.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label, {required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabelText.s(label, uppercase: true),
        const SizedBox(height: Sp.s12),
        child,
      ],
    );
  }
}

/// Money-at-a-glance: invoices paid in the last 7 days + what's still
/// outstanding. The KPI card existed in the design system but was never fed.
class _EarningsRow extends ConsumerWidget {
  const _EarningsRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final invoices = ref.watch(allInvoicesProvider).value ?? const <Invoice>[];
    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    var paidWeek = 0.0;
    var outstanding = 0.0;
    for (final inv in invoices) {
      if (inv.paidAt != null && inv.paidAt!.isAfter(weekAgo)) {
        paidWeek += inv.totalCents;
      }
      if (inv.status == InvoiceStatus.sent) outstanding += inv.totalCents;
    }
    return Row(
      children: [
        Expanded(
          child: KpiTickerCard(
            label: l10n.dashPaidWeek,
            // Whole dollars: these are glanceable summaries, kept consistent
            // with the focus card ($3,270) — not exact invoice amounts.
            value: Fmt.money(paidWeek / 100),
            trailing: Icon(
              AppIcons.chevronRight,
              size: 14,
              color: context.colors.onSurface.withValues(alpha: 0.4),
            ),
            onTap: () => context.push(AppRoutes.earnings.path),
          ),
        ),
        const SizedBox(width: Sp.s12),
        Expanded(
          child: KpiTickerCard(
            label: l10n.dashOutstanding,
            value: Fmt.money(outstanding / 100),
            onTap: () => context.push(AppRoutes.earnings.path),
          ),
        ),
      ],
    );
  }
}

/// Top-of-dashboard Text→Job composer: a real input where the contractor pastes
/// a customer's message and taps "Create job" — it parses inline and opens the
/// New Job sheet pre-filled. The single headline entry point (Tier 1); when
/// locked it routes to the paywall instead of parsing.
class _TextToJobPrompt extends ConsumerStatefulWidget {
  const _TextToJobPrompt();

  @override
  ConsumerState<_TextToJobPrompt> createState() => _TextToJobPromptState();
}

class _TextToJobPromptState extends ConsumerState<_TextToJobPrompt> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  bool _parsing = false;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChange);
    _controller.addListener(_onTextChange);
  }

  void _onFocusChange() {
    final shouldExpand = _focus.hasFocus || _controller.text.isNotEmpty;
    if (shouldExpand != _expanded) setState(() => _expanded = shouldExpand);
  }

  void _onTextChange() {
    final shouldExpand = _focus.hasFocus || _controller.text.isNotEmpty;
    if (shouldExpand != _expanded) setState(() => _expanded = shouldExpand);
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final hasTier1 = ref.read(hasTier1Provider);
    if (!hasTier1) {
      unawaited(context.push('${AppRoutes.paywall.path}?intent=tier1'));
      return;
    }
    final text = _controller.text.trim();
    // Empty → just open the blank New Job form (the manual path).
    if (text.isEmpty) {
      unawaited(NewJobSheet.show(context, focusPaste: true));
      return;
    }
    if (_parsing) return;
    FocusScope.of(context).unfocus();
    setState(() => _parsing = true);
    final result = await ref.read(jobTextParserRepositoryProvider).parse(text);
    if (!mounted) return;
    setState(() => _parsing = false);
    result.fold(
      (parsed) {
        if (!parsed.hasContent) {
          AppSnackBar.show(
            context,
            context.l10n.jobParseNothing,
            isError: true,
          );
          return;
        }
        _controller.clear();
        unawaited(NewJobSheet.show(context, initialParsed: parsed));
      },
      (f) =>
          AppSnackBar.show(context, f.localized(context.l10n), isError: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasTier1 = ref.watch(hasTier1Provider);
    return Padding(
      padding: const EdgeInsets.only(top: Sp.s12),
      child: SectionCard(
        child: AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title row appears once expanded; collapsed shows just the line.
              if (_expanded) ...[
                Row(
                  children: [
                    Icon(
                      AppIcons.sparkle,
                      size: 18,
                      color: context.portal.accent,
                    ),
                    const SizedBox(width: Sp.s8),
                    Expanded(child: TitleText.s(l10n.dashTextToJobTitle)),
                    if (!hasTier1)
                      Icon(
                        AppIcons.lock,
                        size: 16,
                        color: context.colors.onSurface.withValues(alpha: 0.4),
                      ),
                  ],
                ),
                const SizedBox(height: Sp.s10),
              ],
              // The input: one line when idle, grows up to 5 as you type.
              AppTextField(
                label: l10n.dashTextToJobTitle,
                controller: _controller,
                focusNode: _focus,
                hint: l10n.jobPasteHint,
                maxLines: _expanded ? 5 : 1,
              ),
              // The CTA only appears once the field is in use, so the card
              // stays a single tidy line at rest.
              if (_expanded) ...[
                const SizedBox(height: Sp.s10),
                FilledButton.icon(
                  onPressed: _parsing ? null : _create,
                  icon: _parsing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          hasTier1 ? AppIcons.sparkle : AppIcons.lock,
                          size: 18,
                        ),
                  label: Text(
                    _parsing ? l10n.jobParsing : l10n.dashTextToJobCta,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BentoActions extends ConsumerWidget {
  const _BentoActions();

  /// The home before the server ordered it (older than 1.7.0): every tool.
  static const _legacy = [
    'send_text',
    'new_job',
    'customers',
    'snap',
    'quote',
    'invoices',
    'receipts',
    'mileage',
    'schedule',
    'add_ons',
    'prospects',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final accent = context.portal.accent;
    final opens = {
      for (final tool in ToolRights.of.keys)
        tool: ref.watch(toolOpenProvider(tool)),
    };
    bool open(String tool) => opens[tool] ?? true;

    // A locked tool leads to where it is sold: texting comes with Workforce,
    // the rest are bought once in the store or come with a plan (Jason, 7 Nov).
    void go(String tool, String path) {
      if (open(tool)) {
        unawaited(context.push(path));
      } else {
        unawaited(context.push(ToolRights.storePathOf(tool)));
      }
    }

    final actions = <BentoAction>[
      BentoAction(
        icon: AppIcons.messages,
        label: l10n.qaSendText,
        tile: 'send_text',
        subtitle: l10n.qaSendTextSub,
        color: accent,
        locked: !open('send_text'),
        onTap: () => open('send_text')
            ? unawaited(NewSmsSheet.show(context))
            : context.push('${AppRoutes.paywall.path}?intent=tier2'),
      ),
      BentoAction(
        icon: AppIcons.job,
        label: l10n.qaNewJobLong,
        tile: 'new_job',
        subtitle: l10n.qaNewJobSub,
        color: accent,
        onTap: () => NewJobSheet.show(context),
      ),
      BentoAction(
        icon: AppIcons.user,
        label: l10n.customersTitle,
        tile: 'customers',
        color: accent,
        onTap: () => context.push(AppRoutes.customers.path),
      ),
      BentoAction(
        icon: AppIcons.camera,
        label: l10n.qaSnap,
        tile: 'snap',
        color: accent,
        locked: !open('snap'),
        onTap: () => go('snap', AppRoutes.estimateNew.path),
      ),
      BentoAction(
        icon: AppIcons.quote,
        label: l10n.qaQuote,
        tile: 'quote',
        color: accent,
        onTap: () => context.push(AppRoutes.estimates.path),
      ),
      BentoAction(
        icon: AppIcons.receipt,
        label: l10n.invoicesTitle,
        tile: 'invoices',
        color: accent,
        onTap: () => context.push(AppRoutes.invoices.path),
      ),
      BentoAction(
        icon: AppIcons.attach,
        label: l10n.receiptsTitle,
        tile: 'receipts',
        color: accent,
        locked: !open('receipts'),
        onTap: () => go('receipts', AppRoutes.receipts.path),
      ),
      BentoAction(
        icon: AppIcons.mileage,
        label: l10n.qaMileageShort,
        tile: 'mileage',
        color: accent,
        locked: !open('mileage'),
        onTap: () => go('mileage', AppRoutes.mileage.path),
      ),
      BentoAction(
        icon: AppIcons.schedule,
        label: l10n.qaSchedule,
        tile: 'schedule',
        color: accent,
        onTap: () => context.push(AppRoutes.calendar.path),
      ),
      // Prospecting: find other local pros and sign them up. Its search calls
      // Google Places, so it is the tool's AI part, sold by the month.
      BentoAction(
        icon: AppIcons.search,
        label: l10n.prospectsTitle,
        tile: 'prospects',
        color: accent,
        locked: !open('prospects'),
        onTap: () => go('prospects', AppRoutes.prospects.path),
      ),
      // The How To Guide lives in the job form, under the notes.
      BentoAction(
        icon: AppIcons.sparkle,
        label: l10n.qaHowTo,
        tile: 'how_to',
        color: accent,
        locked: !open('how_to'),
        onTap: () => open('how_to')
            ? unawaited(NewJobSheet.show(context))
            : context.push(ToolRights.storePathOf('how_to')),
      ),
      // The store: plugins and Business-in-a-Box setups, one tap from home.
      BentoAction(
        icon: AppIcons.addOns,
        label: l10n.addOnsTitle,
        tile: 'add_ons',
        color: accent,
        onTap: () => context.go(AppRoutes.addOns.path),
      ),
    ];
    final byTile = {for (final a in actions) a.tile!: a};

    // The server sends the pro's home in the pro's order, only with what this
    // install can open (no snap without an estimator, no prospects without
    // Maps); an older server sends none, and the home is the one it knew.
    final config = ref.watch(entitlementsControllerProvider).config;
    List<String>? names(Object? list) =>
        list is List ? list.whereType<String>().toList() : null;
    final served = names(config['dashboard.tiles']);
    final shown = [
      for (final t in served ?? _legacy)
        if (byTile.containsKey(t)) t,
    ];
    final available = names(config['dashboard.tiles_available']) ?? shown;

    // The first two lead the grid, side by side and taller.
    final tiles = [
      for (var i = 0; i < shown.length; i++)
        byTile[shown[i]]!.copyWith(hero: i < 2),
    ];
    final hero = tiles.take(2).toList();
    final rest = tiles.skip(2).toList();

    // Only a server that keeps the pro's order can save it.
    final VoidCallback? arrange = served == null
        ? null
        : () => unawaited(
            HomeTilesSheet.show(
              context,
              shown: shown,
              available: available,
              actions: byTile,
            ),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 132,
          child: Row(
            children: [
              for (var i = 0; i < hero.length; i++) ...[
                if (i > 0) const SizedBox(width: Sp.s12),
                Expanded(
                  child: BentoActionTile(action: hero[i], onLongPress: arrange),
                ),
              ],
            ],
          ),
        ),
        if (rest.isNotEmpty) ...[
          const SizedBox(height: Sp.s12),
          // The rest in a compact 4-up grid of color-coded tiles.
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: rest.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: Sp.s10,
              mainAxisSpacing: Sp.s10,
              childAspectRatio: 0.82,
            ),
            itemBuilder: (_, i) =>
                BentoActionTile(action: rest[i], onLongPress: arrange),
          ),
        ],
        if (served != null) ...[
          const SizedBox(height: Sp.s8),
          BodyText.s(
            l10n.homeHoldHint,
            muted: true,
            align: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class _WeekStrip extends ConsumerWidget {
  const _WeekStrip({required this.week});
  final List<DayLoad> week;

  bool _isVacation(Availability a, DateTime d) {
    final key =
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    return a.vacationDays.contains(key);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Mirror the agenda: a day off (not a work day, or on vacation) reads as
    // unavailable, not just "no jobs". Tapping a day opens the agenda there.
    final availability =
        ref.watch(availabilityProvider).value ?? Availability.defaults();
    final now = DateTime.now();
    bool isToday(DateTime d) =>
        d.year == now.year && d.month == now.month && d.day == now.day;
    return SectionCard(
      padding: const EdgeInsets.symmetric(vertical: Sp.s14, horizontal: Sp.s6),
      child: Row(
        children: [
          // Expanded per day so all 7 fit edge-to-edge — no clipped Saturday.
          for (final d in week)
            Expanded(
              child: _WeekDayCell(
                day: d.day,
                count: d.count,
                today: isToday(d.day),
                isWorkDay:
                    availability.workDays.contains(d.day.weekday) &&
                    !_isVacation(availability, d.day),
                onTap: () => context.push(
                  '${AppRoutes.calendar.path}?day=${d.day.toIso8601String()}',
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _WeekDayCell extends StatelessWidget {
  const _WeekDayCell({
    required this.day,
    required this.count,
    required this.today,
    required this.isWorkDay,
    required this.onTap,
  });

  final DateTime day;
  final int count;
  final bool today;
  final bool isWorkDay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasJobs = count > 0;
    final c = context.colors;
    final accent = context.portal.accent;
    // The circle shows the day number; jobs → filled accent badge, free work
    // day → soft surface, day off → dimmed. Today always gets an accent ring.
    final (Color bg, Color fg) = switch ((hasJobs, isWorkDay)) {
      (true, _) => (accent, context.portal.onAccent),
      (false, true) => (
        c.surfaceContainerHighest,
        c.onSurface.withValues(alpha: 0.7),
      ),
      (false, false) => (
        c.surfaceContainerHighest.withValues(alpha: 0.4),
        c.onSurface.withValues(alpha: 0.35),
      ),
    };
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Rd.medium),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Sp.s4),
        child: Column(
          children: [
            LabelText.s(
              Fmt.weekday(day),
              uppercase: true,
              color: today
                  ? accent
                  : (isWorkDay ? null : c.onSurface.withValues(alpha: 0.35)),
            ),
            const SizedBox(height: Sp.s8),
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bg,
                shape: BoxShape.circle,
                border: today && !hasJobs
                    ? Border.all(color: accent, width: 2)
                    : null,
              ),
              child: Text(
                '${day.day}',
                style: context.textStyles.labelMedium?.copyWith(
                  color: fg,
                  fontWeight: today ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
            if (hasJobs) ...[
              const SizedBox(height: Sp.s4),
              Text(
                '$count',
                style: context.textStyles.labelSmall?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// First-run: a guided getting-started checklist instead of a lone empty
/// state, so a brand-new contractor sees what the app can do.
class _EmptyDashboard extends ConsumerWidget {
  const _EmptyDashboard({required this.onAddJob});
  final VoidCallback onAddJob;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final hasCustomer =
        (ref.watch(allCustomersProvider).value ?? const []).isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Above the empty state, not below it. A pro with no jobs yet is
        // exactly who gets handed one, and putting the card only on the
        // populated dashboard meant the person most likely to receive a
        // referral was the one person who could not see it — found by
        // signing in as the receiving account on a device.
        const IncomingReferralsCard(),
        Padding(
          padding: const EdgeInsets.only(top: Sp.s24),
          child: EmptyStateView(
            icon: AppIcons.job,
            title: l10n.dashEmptyTitle,
            message: l10n.dashEmptyBody,
          ),
        ),
        // Post-login nudge to set availability — shown to brand-new signed-in
        // contractors (this empty dashboard is exactly what they first see).
        const _AvailabilityPrompt(),
        const SizedBox(height: Sp.s16),
        LabelText.s(l10n.dashGetStarted, uppercase: true),
        const SizedBox(height: Sp.s8),
        _StepCard(
          done: hasCustomer,
          icon: AppIcons.user,
          label: l10n.dashStepCustomer,
          onTap: () => context.push(AppRoutes.customers.path),
        ),
        const SizedBox(height: Sp.s8),
        _StepCard(
          done: false,
          icon: AppIcons.job,
          label: l10n.dashStepJob,
          onTap: onAddJob,
        ),
        const SizedBox(height: Sp.s8),
        _StepCard(
          done: false,
          icon: AppIcons.camera,
          label: l10n.dashStepEstimate,
          onTap: () => context.push(AppRoutes.estimateNew.path),
        ),
        const SizedBox(height: Sp.s8),
        _StepCard(
          done: false,
          icon: AppIcons.schedule,
          label: l10n.availabilitySetupTitle,
          onTap: () => context.push(AppRoutes.availabilityEditor.path),
        ),
      ],
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.done,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final bool done;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            done ? AppIcons.markDone : icon,
            size: 20,
            color: done
                ? context.portal.accent
                : context.colors.onSurface.withValues(alpha: 0.6),
          ),
          const SizedBox(width: Sp.s12),
          Expanded(child: TitleText.s(label)),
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

/// A one-time nudge (client feedback): right after a contractor signs in, prompt
/// them to set their availability. Hidden when signed out or after dismissal.
class _AvailabilityPrompt extends ConsumerWidget {
  const _AvailabilityPrompt();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(isAuthenticatedProvider);
    if (!signedIn) return const SizedBox.shrink();
    // Drives visibility without abusing the auth provider for a rebuild; seeded
    // from the persisted flag and flipped on dismiss.
    if (ref.watch(_availabilityPromptDismissedProvider)) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: Sp.s16),
      child: SectionCard(
        tonal: true,
        onTap: () => context.push(AppRoutes.availabilityEditor.path),
        child: Row(
          children: [
            Icon(AppIcons.schedule, color: context.portal.accent),
            const SizedBox(width: Sp.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TitleText.s(l10n.availabilitySetupTitle),
                  const SizedBox(height: Sp.s2),
                  BodyText.s(l10n.availabilitySetupBody, muted: true),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(AppIcons.close, size: 18),
              onPressed: () => ref
                  .read(_availabilityPromptDismissedProvider.notifier)
                  .dismiss(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Whether the contractor dismissed the "set your availability" nudge. Seeded
/// from Hive; flipped locally on dismiss so the card hides without poking the
/// auth provider.
const _availabilityDismissKey = 'availability_prompt_dismissed';

class _AvailabilityPromptDismissed extends Notifier<bool> {
  @override
  bool build() => HiveService.settings.get(_availabilityDismissKey) == true;

  void dismiss() {
    state = true;
    unawaited(HiveService.settings.put(_availabilityDismissKey, true));
  }
}

final _availabilityPromptDismissedProvider =
    NotifierProvider<_AvailabilityPromptDismissed, bool>(
      _AvailabilityPromptDismissed.new,
    );
