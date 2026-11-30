import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/location/location_service.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/storage/hive_service.dart';
import 'package:hometown_workforce/core/theme/app_colors.dart';
import 'package:hometown_workforce/core/utils/contact_actions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/utils/markdown_strip.dart';
import 'package:hometown_workforce/core/widgets/app_fab.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/avatar_tile.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/notification_bell.dart';
import 'package:hometown_workforce/core/widgets/skeleton_loader.dart';
import 'package:hometown_workforce/features/account/presentation/avatar_menu_sheet.dart';
import 'package:hometown_workforce/features/chat/data/chat_repository.dart';
import 'package:hometown_workforce/features/customers/data/customers_repository.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';
import 'package:hometown_workforce/features/jobs/presentation/new_job_sheet.dart';
import 'package:hometown_workforce/features/messenger/presentation/new_sms_sheet.dart';
import 'package:hometown_workforce/features/messenger/presentation/widgets/messenger_job_card.dart';
import 'package:hometown_workforce/features/notifications/presentation/notifications_off_banner.dart';
import 'package:hometown_workforce/features/schedule/data/appointments_api.dart';
import 'package:hometown_workforce/features/settings/presentation/phone_settings_page.dart';
import 'package:hometown_workforce/features/subscription/data/entitlements_controller.dart';

/// K-02: the conversation inbox. Modern messaging-app layout — search with
/// highlighted matches, sortable by activity / newest / appointment date,
/// and rich rows (avatar, last-message preview, "You:" + read ticks,
/// relative time, unread badge, appointment chip).
class MessagesPage extends ConsumerStatefulWidget {
  const MessagesPage({super.key});

  @override
  ConsumerState<MessagesPage> createState() => _MessagesPageState();
}

/// The inbox filters, in the order Jason specified them:
/// All, Active Jobs, Pending Jobs, Unread, Completed, Archived, SMS, Auto.
/// Pinned is ours, kept at the end so his list reads exactly as he wrote it.
enum _Filter {
  all,
  appointments,
  noAppointment,
  unread,
  completed,
  archived,
  sms,
  ai,
  pinned;

  /// Each filter carries the order it is actually for, so picking a filter and
  /// then picking a sort isn't two steps to answer one question. The first
  /// three are Jason's explicit asks; the rest follow the same logic.
  _SortKey get defaultSort => switch (this) {
    // "Active Jobs (default to ascending by earliest start time)"
    appointments => _SortKey.nextAppointment,
    // "Pending Jobs (jobs with no set time, default to ascending by last
    // message)"
    noAppointment => _SortKey.activity,
    // Most recently finished first.
    completed => _SortKey.lastAppointment,
    // "All (in order of last active message or update)"
    all || unread || sms || ai || pinned || archived => _SortKey.activity,
  };

  /// Ascending on the two Jason called out; newest-first everywhere else.
  bool get defaultAscending =>
      this == _Filter.appointments || this == _Filter.noAppointment;
}

enum _SortKey {
  activity,
  created,
  name,
  nextAppointment,
  firstAppointment,
  lastAppointment;

  bool get naturallyAscending => switch (this) {
    activity || created || lastAppointment => false,
    name || nextAppointment || firstAppointment => true,
  };
}

class _MessagesPageState extends ConsumerState<MessagesPage> {
  static const _sortKeyPref = 'inbox_sort_key';
  static const _sortAscPref = 'inbox_sort_asc';
  static const _filterPref = 'inbox_filter';

  /// Persisted like the sort: a contractor who works out of "Needs a time"
  /// shouldn't be dropped back into "All" every time they reopen the app.
  late _Filter _filter =
      _Filter.values.asNameMap()[HiveService.settings.get(_filterPref)] ??
      _Filter.all;
  late _SortKey _sortKey =
      _SortKey.values.asNameMap()[HiveService.settings.get(_sortKeyPref)] ??
      _filter.defaultSort;
  late bool _sortAsc =
      HiveService.settings.get(_sortAscPref) as bool? ??
      _sortKey.naturallyAscending;

  /// Switching filter re-sorts to whatever that filter is FOR, and remembers
  /// the choice. An explicit pick from the sort sheet still wins afterwards.
  void _selectFilter(_Filter f) {
    setState(() {
      _filter = f;
      _sortKey = f.defaultSort;
      _sortAsc = f.defaultAscending;
    });
    unawaited(HiveService.settings.put(_filterPref, f.name));
    unawaited(HiveService.settings.put(_sortKeyPref, _sortKey.name));
    unawaited(HiveService.settings.put(_sortAscPref, _sortAsc));
  }

  final _searchCtrl = TextEditingController();
  String _query = '';
  Timer? _poll;

  String get _surface => ref.read(activeSurfaceProvider) == UserRole.contractor
      ? 'contractor'
      : 'client';

  void _refreshInbox() => unawaited(
    ref.read(chatRepositoryProvider).refreshThreads(surface: _surface),
  );

  static const _driveLocAskedPref = 'drive_location_requested';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshInbox();
      unawaited(_ensureDriveTimeLocation());
    });
    // Keep the inbox live: poll for new conversations / incoming messages while
    // the list is on screen, so a new SMS or AI reply shows up on its own.
    _poll = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) _refreshInbox();
    });
  }

  /// Drive time shows on the job cards here, so ask for location the first time
  /// a contractor opens their inbox — the section that uses it — instead of
  /// making them dig into a job and tap "See drive time".
  ///
  /// The PROMPT happens once (a denial is remembered, and re-asking would be
  /// nagging), but the origin is resolved on every visit. Those used to be the
  /// same one-shot, and that took drive time down: the provider is kept alive,
  /// so if the first read came back empty the dash was permanent. Asking again
  /// is free when we already have a fix — resolveDeviceOrigin only re-reads
  /// when there is nothing cached.
  Future<void> _ensureDriveTimeLocation() async {
    if (ref.read(activeSurfaceProvider) != UserRole.contractor) return;

    if (HiveService.settings.get(_driveLocAskedPref) != true) {
      await HiveService.settings.put(_driveLocAskedPref, true);
      final granted = await ref
          .read(locationServiceProvider)
          .ensurePermission();
      if (!granted || !mounted) return;
      ref.invalidate(deviceOriginProvider);
      return;
    }

    await resolveDeviceOrigin(ref);
  }

  /// The local Job behind a row, if any. Only real local jobs get swipe
  /// actions; pure conversations and unsynced SMS snapshots don't.
  Job? _localJobFor(ChatThread t) {
    final id = t.pinnedJobId;
    if (id == null) return null;
    return (ref.read(allJobsProvider).value ?? const <Job>[])
        .where((j) => j.id == id)
        .firstOrNull;
  }

  /// Swipe right → mark done. Reversible: no confirm dialog, an Undo snackbar
  /// instead, so closing a job out is one friction-free gesture (the pro who
  /// "always forgets" and can't reach the button).
  Future<void> _markJobDone(Job job) async {
    await ref.read(jobsRepositoryProvider).markDone(job);
    if (!mounted) return;
    AppSnackBar.success(
      context,
      context.l10n.jobMarkedDone,
      action: SnackBarAction(
        label: context.l10n.commonUndo,
        onPressed: () =>
            unawaited(ref.read(jobsRepositoryProvider).update(job)),
      ),
    );
  }

  /// Swipe left → set the next appointment (the "needs a second visit" case).
  Future<void> _rescheduleJob(Job job) async {
    final now = DateTime.now();
    final base = job.scheduledAt ?? now;

    // A job booked from an appointment belongs to a customer as much as to the
    // contractor. Moving it is a negotiation with the calendar, not a local
    // edit — see below — and it cannot go backwards. A manual job is a record
    // of the contractor's own work, so it can: logging yesterday's call-out is
    // a normal thing to do.
    final booked = job.appointmentRemoteId != null;
    final earliest = booked ? now : now.subtract(const Duration(days: 1));

    final date = await showDatePicker(
      context: context,
      initialDate: base.isBefore(earliest) ? earliest : base,
      firstDate: earliest,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(base),
    );
    if (time == null || !mounted) return;
    final when = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    if (!booked) {
      await ref
          .read(jobsRepositoryProvider)
          .update(job.copyWith(scheduledAt: Value(when)));
      if (mounted) AppSnackBar.success(context, context.l10n.jobRescheduled);
      return;
    }

    // Ask the server first and wait for the answer.
    //
    // This one action is deliberately not offline-first. Writing locally and
    // syncing later meant the swipe said "Job rescheduled" while the customer
    // stayed booked for the old time — Jason moved a job to today at 9 and the
    // card, which reads the appointment, kept showing tomorrow. Worse, nothing
    // checked the new hour, so a job could be dropped straight on top of
    // another one. A booking is not ours alone to move optimistically.
    final result = await ref
        .read(appointmentsApiProvider)
        .reschedule(job.appointmentRemoteId!, when);
    if (!mounted) return;

    await result.fold(
      (_) async {
        // Keep the local row in step so the card moves with it rather than
        // waiting for the next pull.
        await ref
            .read(jobsRepositoryProvider)
            .update(job.copyWith(scheduledAt: Value(when)));
        if (mounted) AppSnackBar.success(context, context.l10n.jobRescheduled);
      },
      (f) async {
        // The server's reason, not ours: "someone is already booked then",
        // "you do not work then". Saying "Job rescheduled" over the top of
        // either is how a contractor ends up at the wrong address.
        if (mounted) {
          AppSnackBar.show(
            context,
            f.localizedForScheduling(context.l10n),
            isError: true,
          );
        }
      },
    );
  }

  void _archiveThread(ChatThread t) {
    final archived = t.status == ThreadStatus.archived;
    unawaited(
      ref
          .read(chatRepositoryProvider)
          .setStatus(
            t.id,
            archived ? ThreadStatus.open : ThreadStatus.archived,
          ),
    );
    AppSnackBar.show(
      context,
      archived ? context.l10n.threadUnarchived : context.l10n.threadArchived,
    );
  }

  @override
  void dispose() {
    _poll?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  // A time on the books is what makes it an appointment. A thread can carry a
  // job snapshot without one (a lead the assistant is still working out), and
  // that belongs under "no appointment".
  bool _hasAppointment(ChatThread t) => t.appointmentAt != null;

  /// Whether the work behind this row is finished. Reads the local Job when
  /// there is one, and falls back to the server's snapshot status for an SMS
  /// row that has no local job.
  bool _isDone(ChatThread t) {
    final job = _localJobFor(t);
    if (job != null) return job.status == JobStatus.completed;
    return t.appointmentStatus == 'completed';
  }

  /// Earliest + latest appointment start across the thread's cached list
  /// (falling back to the single snapshot) — powers the first/last sorts.
  (DateTime?, DateTime?) _apptSpan(ChatThread t) {
    var first = t.appointmentAt;
    var last = t.appointmentAt;
    final raw = t.apptListJson;
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is! Map || item['is_closed'] == true) continue;
            final at = DateTime.tryParse(
              '${item['scheduled_at'] ?? ''}',
            )?.toLocal();
            if (at == null) continue;
            if (first == null || at.isBefore(first)) first = at;
            if (last == null || at.isAfter(last)) last = at;
          }
        }
      } on Object {
        // Keep the snapshot values.
      }
    }
    return (first, last);
  }

  /// Jobs entered by hand that no conversation covers — a customer who never
  /// texted, or none at all. Rendered as rows so the inbox is the one place
  /// every job lives. Completed jobs are included so the Done filter can find
  /// them; _apply keeps them out of every other view.
  List<ChatThread> _standaloneJobRows(
    List<ChatThread> threads,
    Map<int, String> customerNames,
  ) {
    final jobs = ref.watch(allJobsProvider).value ?? const <Job>[];
    if (jobs.isEmpty) return const [];

    final covered = threads.map((t) => t.customerId).whereType<int>().toSet();
    // A job the assistant booked carries its appointment id, and its
    // conversation is already a row — listing it again shows the same work
    // twice, the second time with no name attached to it.
    final booked = threads
        .map((t) => t.apptRemoteId)
        .whereType<String>()
        .toSet();

    return [
      for (final j in jobs)
        if (j.status != JobStatus.cancelled &&
            (j.appointmentRemoteId == null ||
                !booked.contains(j.appointmentRemoteId)) &&
            (j.customerId == null || !covered.contains(j.customerId)))
          ChatThread(
            id: _standaloneRowId(j.id),
            ownerUserId: j.ownerUserId,
            customerId: j.customerId,
            sourceType: ThreadSource.inApp,
            isAiActive: false,
            isDirect: false,
            status: ThreadStatus.open,
            unreadCount: 0,
            lastMessageMine: false,
            lastMessageAt: j.scheduledAt ?? j.updatedAt,
            pinnedJobId: j.id,
            apptCustomerName: customerNames[j.customerId],
            appointmentAt: j.scheduledAt,
            pinned: false,
            muted: false,
            surface: 'contractor',
            createdAt: j.createdAt,
            updatedAt: j.updatedAt,
          ),
    ];
  }

  List<ChatThread> _apply(List<ChatThread> rows, Map<int, String> names) {
    // Archived threads only appear under the Archived filter; every other
    // filter operates over the live (non-archived) set. Finished work is the
    // same idea: it's carried in the list so "Done" can show it, but kept out
    // of the working views, which are about what still needs doing.
    final live = rows
        .where((t) => t.status != ThreadStatus.archived && !_isDone(t))
        .toList();
    var out = switch (_filter) {
      _Filter.all => live,
      _Filter.unread => live.where((t) => t.unreadCount > 0).toList(),
      _Filter.appointments => live.where(_hasAppointment).toList(),
      _Filter.noAppointment => live.where((t) => !_hasAppointment(t)).toList(),
      _Filter.completed =>
        rows
            .where((t) => t.status != ThreadStatus.archived && _isDone(t))
            .toList(),
      _Filter.sms =>
        live.where((t) => t.sourceType == ThreadSource.sms).toList(),
      _Filter.ai => live.where((t) => t.isAiActive).toList(),
      _Filter.pinned => live.where((t) => t.pinned).toList(),
      _Filter.archived =>
        rows.where((t) => t.status == ThreadStatus.archived).toList(),
    };
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      out = out.where((t) {
        final name = (names[t.id] ?? t.sourceNumber ?? '').toLowerCase();
        // sourceNumber is the title (a name once known), so searching a phone
        // number has to look at the number itself.
        final number = (t.customerPhone ?? '').toLowerCase();
        final preview = (t.lastMessagePreview ?? '').toLowerCase();
        return name.contains(q) || number.contains(q) || preview.contains(q);
      }).toList();
    }

    final needsSpan =
        _sortKey == _SortKey.firstAppointment ||
        _sortKey == _SortKey.lastAppointment;
    final span = needsSpan
        ? {for (final t in out) t.id: _apptSpan(t)}
        : const <int, (DateTime?, DateTime?)>{};
    int ord(int c) => _sortAsc ? c : -c;
    int byDate(DateTime? x, DateTime? y) {
      if (x == null && y == null) return 0;
      if (x == null) return 1;
      if (y == null) return -1;
      return ord(x.compareTo(y));
    }

    int byActivity(ChatThread a, ChatThread b) =>
        (b.lastMessageAt ?? b.createdAt).compareTo(
          a.lastMessageAt ?? a.createdAt,
        );

    out.sort((a, b) {
      // Pinned conversations float to the top, like every messaging app.
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      final c = switch (_sortKey) {
        _SortKey.activity => ord(
          (a.lastMessageAt ?? a.createdAt).compareTo(
            b.lastMessageAt ?? b.createdAt,
          ),
        ),
        _SortKey.created => ord(a.createdAt.compareTo(b.createdAt)),
        _SortKey.name => ord(
          (names[a.id] ?? a.sourceNumber ?? '￿').toLowerCase().compareTo(
            (names[b.id] ?? b.sourceNumber ?? '￿').toLowerCase(),
          ),
        ),
        _SortKey.nextAppointment => byDate(a.appointmentAt, b.appointmentAt),
        _SortKey.firstAppointment => byDate(span[a.id]?.$1, span[b.id]?.$1),
        _SortKey.lastAppointment => byDate(span[a.id]?.$2, span[b.id]?.$2),
      };
      return c != 0 ? c : byActivity(a, b);
    });
    return out;
  }

  void _setSort(_SortKey key, bool asc) {
    setState(() {
      _sortKey = key;
      _sortAsc = asc;
    });
    unawaited(HiveService.settings.put(_sortKeyPref, key.name));
    unawaited(HiveService.settings.put(_sortAscPref, asc));
  }

  void _showSortSheet() {
    final l10n = context.l10n;
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (sheetContext) => StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            void apply(_SortKey key, bool asc) {
              _setSort(key, asc);
              setSheetState(() {});
            }

            final labels = {
              _SortKey.activity: l10n.threadSortRecent,
              _SortKey.created: l10n.threadSortCreated,
              _SortKey.name: l10n.threadSortName,
              _SortKey.nextAppointment: l10n.threadSortAppointment,
              _SortKey.firstAppointment: l10n.threadSortFirstAppt,
              _SortKey.lastAppointment: l10n.threadSortLastAppt,
            };
            return SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        Sp.s20,
                        Sp.s4,
                        Sp.s20,
                        Sp.s8,
                      ),
                      child: TitleText.m(l10n.threadSortLabel),
                    ),
                    for (final e in labels.entries)
                      ListTile(
                        leading: Icon(
                          e.key == _sortKey
                              ? AppIcons.successFill
                              : AppIcons.circle,
                          size: 22,
                          color: e.key == _sortKey
                              ? context.portal.accent
                              : context.colors.onSurface.withValues(alpha: 0.3),
                        ),
                        title: Text(e.value),
                        onTap: () => apply(e.key, e.key.naturallyAscending),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        Sp.s20,
                        Sp.s8,
                        Sp.s20,
                        Sp.s12,
                      ),
                      child: SegmentedButton<bool>(
                        segments: [
                          ButtonSegment(
                            value: true,
                            label: Text(l10n.threadSortAsc),
                            icon: const Icon(AppIcons.arrowUp, size: 16),
                          ),
                          ButtonSegment(
                            value: false,
                            label: Text(l10n.threadSortDesc),
                            icon: const Icon(AppIcons.arrowDown, size: 16),
                          ),
                        ],
                        selected: {_sortAsc},
                        onSelectionChanged: (s) => apply(_sortKey, s.first),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// The contractor compose menu: start a fresh SMS to a customer (ungated),
  /// or turn a message into a job (Tier 1, paywalled when locked).
  Future<void> _launchSelfBook(String line, String draft) async {
    final ok = await ContactActions.sms(line, body: draft);
    if (!ok && mounted) {
      AppSnackBar.show(context, context.l10n.selfBookHint);
    }
  }

  void _showComposeMenu({required bool hasTier1}) {
    final l10n = context.l10n;
    final line = ref.read(phoneSettingsProvider).value;
    final ownLine = (line?.isActive ?? false) ? line?.number : null;
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (sheetContext) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(AppIcons.edit),
                title: Text(l10n.messengerNewSms),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  unawaited(NewSmsSheet.show(context));
                },
              ),
              ListTile(
                leading: const Icon(AppIcons.sparkle),
                title: Text(l10n.qaTextToJob),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  hasTier1
                      ? unawaited(NewJobSheet.show(context))
                      : unawaited(
                          context.push(
                            '${AppRoutes.paywall.path}?intent=tier1',
                          ),
                        );
                },
              ),
              // Text your own line: the assistant recognizes the owner's
              // number and books jobs directly, no customer flow.
              if (ownLine != null)
                ListTile(
                  leading: const Icon(AppIcons.phone),
                  title: Text(l10n.messengerSelfBook),
                  subtitle: Text(l10n.selfBookHint),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    unawaited(_launchSelfBook(ownLine, l10n.selfBookDraft));
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final threads = ref.watch(allThreadsProvider);
    // Contractors get a "text → job" shortcut right here in the inbox — the
    // natural place to act on a customer's message (Tier 1).
    final isContractor =
        ref.watch(activeSurfaceProvider) == UserRole.contractor;
    final hasTier1 = ref.watch(hasTier1Provider);
    return AppPageScaffold(
      title: l10n.messengerTitle,
      actions: const [NotificationBell(), ShellAvatarButton()],
      floatingActionButton: isContractor
          ? AppFab(
              icon: AppIcons.newText,
              tooltip: l10n.messengerCompose,
              onPressed: () => _showComposeMenu(hasTier1: hasTier1),
            )
          : null,
      scrollable: false,
      padding: EdgeInsets.zero,
      body: Column(
        children: [
          const NotificationsOffBanner(),
          _SearchBar(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _query = v),
          ),
          _FilterSortRow(
            filter: _filter,
            onFilter: _selectFilter,
            onSortTap: _showSortSheet,
          ),
          Expanded(
            child: threads.when(
              loading: () => ListView(
                padding: const EdgeInsets.fromLTRB(
                  Sp.s16,
                  Sp.s8,
                  Sp.s16,
                  Sp.s24,
                ),
                children: const [
                  SkeletonCard(),
                  SizedBox(height: Sp.s10),
                  SkeletonCard(),
                  SizedBox(height: Sp.s10),
                  SkeletonCard(),
                ],
              ),
              error: (_, _) => EmptyStateView(
                icon: AppIcons.messages,
                title: l10n.errorGeneric,
              ),
              data: (threadRows) {
                final customers =
                    ref.watch(allCustomersProvider).value ?? const [];
                final customerNames = {
                  for (final c in customers)
                    c.id: [c.firstName, c.lastName ?? ''].join(' ').trim(),
                };
                // A job the contractor entered by hand has no conversation, so
                // it never reached this list — they had to remember it lived
                // somewhere else. Fold those in as rows and every job is here.
                final rows = [
                  ...threadRows,
                  ..._standaloneJobRows(threadRows, customerNames),
                ];
                // Mirrors the fallbacks _ThreadRow displays, so name sort and
                // search operate on exactly what the user sees.
                final names = {
                  for (final t in rows)
                    t.id: t.apptCustomerName?.isNotEmpty == true
                        ? t.apptCustomerName!
                        : (customerNames[t.customerId] ??
                              t.sourceNumber ??
                              (t.isAiActive
                                  ? l10n.threadAssistant
                                  : l10n.threadFallbackName)),
                };
                final filtered = _apply(rows, names);
                if (filtered.isEmpty) {
                  return _emptyState();
                }
                return RefreshIndicator(
                  onRefresh: () => ref
                      .read(chatRepositoryProvider)
                      .refreshThreads(surface: _surface),
                  child: ListView.separated(
                    // Elastic bounce + always scrollable so pull-to-refresh works
                    // even with a short list.
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: const EdgeInsets.only(top: Sp.s4, bottom: 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => Divider(
                      height: 1,
                      indent: 82,
                      color: context.colors.onSurface.withValues(alpha: 0.06),
                    ),
                    itemBuilder: (_, i) {
                      final t = filtered[i];
                      final l10n = context.l10n;
                      final job = _localJobFor(t);
                      // Job cards get swipe actions: right = mark done, left =
                      // reschedule (+ archive when it's also a conversation).
                      if (job != null) {
                        final canDone = job.status != JobStatus.completed;
                        return _JobSlidable(
                          key: ValueKey('job-${job.id}'),
                          showDone: canDone,
                          onDone: () => unawaited(_markJobDone(job)),
                          onReschedule: () => unawaited(_rescheduleJob(job)),
                          onArchive: _isStandaloneJob(t)
                              ? null
                              : () => _archiveThread(t),
                          child: _SwipeRails(
                            leading: canDone
                                ? (AppColors.success, l10n.swipeDone)
                                : null,
                            // Names the FIRST action that edge reveals, so the
                            // rail can never promise something the swipe
                            // doesn't do.
                            trailing: _isStandaloneJob(t)
                                ? (AppColors.warning, l10n.swipeReschedule)
                                : (
                                    context.colors.onSurface.withValues(
                                      alpha: 0.55,
                                    ),
                                    l10n.swipeArchive,
                                  ),
                            child: _ThreadRow(
                              thread: t,
                              query: _query.trim(),
                            ),
                          ),
                        );
                      }
                      // Pure conversations / unsynced SMS snapshots keep
                      // swipe-left = archive. They look like job cards, so the
                      // rails must NOT offer a Done they can't perform.
                      final archived = t.status == ThreadStatus.archived;
                      final isCard =
                          t.pinnedJobId != null || t.apptServiceTitle != null;
                      return Dismissible(
                        key: ValueKey('thread-${t.id}'),
                        direction: DismissDirection.endToStart,
                        background: _SwipeBackground(
                          archived: archived,
                          card: isCard,
                        ),
                        onDismissed: (_) => _archiveThread(t),
                        child: _SwipeRails(
                          trailing: (
                            context.colors.onSurface.withValues(alpha: 0.55),
                            archived ? l10n.threadUnarchive : l10n.swipeArchive,
                          ),
                          child: _ThreadRow(thread: t, query: _query.trim()),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    final l10n = context.l10n;
    if (_query.trim().isNotEmpty || _filter != _Filter.all) {
      // Filtered/searched to nothing — distinct from a truly empty inbox.
      return EmptyStateView(
        icon: AppIcons.search,
        title: _query.trim().isNotEmpty
            ? l10n.threadSearchEmpty(_query.trim())
            : l10n.threadsEmpty,
      );
    }
    if (!ref.watch(isSignedInProvider)) {
      return EmptyStateView(
        icon: AppIcons.messages,
        title: l10n.messagesAnonTitle,
        message: l10n.messagesAnonBody,
        actionLabel: l10n.authSignInCta,
        onAction: () => context.push(AppRoutes.signIn.path),
      );
    }
    return EmptyStateView(
      icon: AppIcons.messages,
      title: l10n.messengerTitle,
      message: l10n.threadsEmpty,
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.controller, required this.onChanged});
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s8, Sp.s16, Sp.s4),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          isDense: true,
          hintText: context.l10n.threadSearchHint,
          prefixIcon: const Icon(AppIcons.search, size: 20),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(AppIcons.close, size: 18),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Rd.pill),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

class _FilterSortRow extends StatelessWidget {
  const _FilterSortRow({
    required this.filter,
    required this.onFilter,
    required this.onSortTap,
  });
  final _Filter filter;
  final ValueChanged<_Filter> onFilter;
  final VoidCallback onSortTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Jason's order, verbatim from his list.
    final chips = {
      _Filter.all: l10n.threadFilterAll,
      _Filter.appointments: l10n.threadFilterAppointments,
      _Filter.noAppointment: l10n.threadFilterNoAppt,
      _Filter.unread: l10n.threadFilterUnread,
      _Filter.completed: l10n.threadFilterCompleted,
      _Filter.archived: l10n.threadFilterArchived,
      _Filter.sms: l10n.threadFilterSms,
      _Filter.ai: l10n.threadFilterAi,
      _Filter.pinned: l10n.threadFilterPinned,
    };
    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s4, Sp.s8, Sp.s8),
            child: Row(
              children: [
                for (final e in chips.entries)
                  Padding(
                    padding: const EdgeInsets.only(right: Sp.s8),
                    child: ChoiceChip(
                      label: Text(e.value),
                      selected: filter == e.key,
                      onSelected: (_) => onFilter(e.key),
                    ),
                  ),
              ],
            ),
          ),
        ),
        IconButton(
          tooltip: l10n.threadSortLabel,
          icon: const Icon(AppIcons.sort, size: 20),
          onPressed: onSortTap,
        ),
        const SizedBox(width: Sp.s4),
      ],
    );
  }
}

class _ThreadRow extends ConsumerWidget {
  const _ThreadRow({required this.thread, required this.query});
  final ChatThread thread;
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final portal = context.portal;
    final unread = thread.unreadCount > 0;

    final customer = thread.customerId == null
        ? null
        : ref.watch(customerByIdProvider(thread.customerId!)).value;
    // A nameless AI chat is the user's conversation with the assistant — call
    // it "Asistente", not the generic "Cliente" fallback (which is only for a
    // contractor's chat with an unnamed customer).
    final isAiChat = thread.isAiActive && thread.sourceNumber == null;
    final title = customer != null
        ? [customer.firstName, customer.lastName ?? ''].join(' ').trim()
        : (thread.sourceNumber ??
              (isAiChat ? l10n.threadAssistant : l10n.threadFallbackName));

    final time = thread.lastMessageAt != null
        ? Fmt.relativeShort(thread.lastMessageAt!)
        : '';

    // Preview line: "You: …" prefix + read ticks for own last message.
    // Defense in depth: an internal system event ("SYSTEM EVENT: Context sync",
    // tool context, METADATA) must NEVER surface as a preview, even if an old
    // cached row still holds one — the backend already excludes role=system,
    // this guards stale local data so the user never sees plumbing.
    final rawPreview = thread.lastMessagePreview;
    final isSystemArtifact =
        rawPreview != null &&
        RegExp(
          'system event|context sync|metadata|tool context',
          caseSensitive: false,
        ).hasMatch(rawPreview);
    final preview =
        (rawPreview == null || rawPreview.trim().isEmpty || isSystemArtifact)
        ? l10n.threadNoMessages
        : MarkdownStrip.toPlain(rawPreview);

    // When the conversation is tied to a job, show the rich card with all the
    // job data + map (Jason's #1 ask). A loose chat keeps the simple row.
    //
    // Two paths to a rich card:
    //  (a) pinnedJobId → full local Job with price/map/etc.
    //  (b) appointment snapshot columns (SMS threads) → synthetic Job built from
    //      the data cached by _upsertThread. No local Job row needed.
    if (thread.pinnedJobId != null) {
      // A standalone row was built from allJobsProvider, so read the job back
      // from there: jobByIdProvider is a separate stream that can still be
      // loading, and falling through to the plain row would point its tap and
      // menu at a conversation that doesn't exist.
      final standalone = _isStandaloneJob(thread);
      final job = standalone
          ? (ref.watch(allJobsProvider).value ?? const <Job>[])
                .where((j) => j.id == thread.pinnedJobId)
                .firstOrNull
          : ref.watch(jobByIdProvider(thread.pinnedJobId!)).value;
      if (job != null) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: Sp.s12),
          child: MessengerJobCard(
            customerName: title,
            job: job,
            preview: standalone ? (job.address ?? '') : preview,
            time: time,
            unread: unread,
            lastMessageMine: thread.lastMessageMine,
            isSms: thread.sourceType == ThreadSource.sms,
            isAiActive: thread.isAiActive,
            pinned: thread.pinned,
            onTap: () => context.push(
              standalone
                  ? '/job/${_jobIdFromRow(thread)}'
                  : '/messages/${thread.id}',
            ),
            onLongPress: standalone
                ? null
                : () => _showThreadMenu(context, ref, thread),
          ),
        );
      }
      if (standalone) {
        // The job is gone (just deleted/completed): drop the row rather than
        // fall through to the plain one, whose tap and menu assume a thread.
        return const SizedBox.shrink();
      }
    } else if (thread.apptServiceTitle != null) {
      // SMS thread carrying a job (booked or still pending) but no local Job:
      // build a synthetic one from the snapshot so MessengerJobCard renders
      // identically either way.
      final apptStatus = switch (thread.appointmentStatus) {
        'pending' => JobStatus.pending,
        'scheduled' => JobStatus.scheduled,
        'in_progress' => JobStatus.inProgress,
        'completed' => JobStatus.completed,
        'estimated' => JobStatus.estimated,
        'cancelled' => JobStatus.cancelled,
        _ =>
          thread.appointmentAt != null
              ? JobStatus.scheduled
              : JobStatus.pending,
      };
      // Multi-job: when the customer has several active appointments, show the
      // SOONEST one + a "N jobs" chip; otherwise the single snapshot.
      final multi = _multiJobSummary(thread);
      final syntheticJob =
          multi.soonest ?? _syntheticJobFromThread(thread, apptStatus);
      final cardTitle = thread.apptCustomerName?.isNotEmpty == true
          ? thread.apptCustomerName!
          : title;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: Sp.s12),
        child: MessengerJobCard(
          customerName: cardTitle,
          job: syntheticJob,
          preview: preview,
          time: time,
          unread: unread,
          lastMessageMine: thread.lastMessageMine,
          isSms: thread.sourceType == ThreadSource.sms,
          isAiActive: thread.isAiActive,
          jobCount: multi.count > 1 ? multi.count : 1,
          onTap: () => context.push('/messages/${thread.id}'),
          onLongPress: () => _showThreadMenu(context, ref, thread),
        ),
      );
    }

    // WhatsApp-scale rows: 52dp avatar, roomy padding, full-bleed ripple, the
    // name in titleMedium and the preview in bodyMedium so nothing feels tiny.
    return InkWell(
      onTap: () => context.push('/messages/${thread.id}'),
      onLongPress: () => _showThreadMenu(context, ref, thread),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Sp.s16,
          vertical: Sp.s12,
        ),
        child: Row(
          children: [
            AvatarTile(label: title, size: 52),
            const SizedBox(width: Sp.s14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _highlighted(
                          context,
                          title,
                          query,
                          maxLines: 1,
                          base: context.textStyles.titleMedium?.copyWith(
                            fontWeight: unread
                                ? FontWeight.w700
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                      if (thread.sourceType == ThreadSource.sms) ...[
                        const SizedBox(width: Sp.s6),
                        const _SmsBadge(),
                      ],
                      const SizedBox(width: Sp.s8),
                      Text(
                        time,
                        style: context.textStyles.labelMedium?.copyWith(
                          color: unread
                              ? portal.accent
                              : context.colors.onSurface.withValues(
                                  alpha: 0.5,
                                ),
                          fontWeight: unread ? FontWeight.w700 : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Sp.s4),
                  Row(
                    children: [
                      if (thread.lastMessageMine) ...[
                        Icon(
                          AppIcons.readChecks,
                          size: 16,
                          color: context.colors.onSurface.withValues(
                            alpha: 0.45,
                          ),
                        ),
                        const SizedBox(width: Sp.s4),
                      ],
                      Expanded(
                        child: _highlighted(
                          context,
                          preview,
                          query,
                          maxLines: 1,
                          base: context.textStyles.bodyMedium?.copyWith(
                            color: context.colors.onSurface.withValues(
                              alpha: unread ? 0.9 : 0.6,
                            ),
                            fontWeight: unread ? FontWeight.w600 : null,
                          ),
                        ),
                      ),
                      if (thread.muted) ...[
                        const SizedBox(width: Sp.s6),
                        Icon(
                          AppIcons.mute,
                          size: 15,
                          color: context.colors.onSurface.withValues(
                            alpha: 0.4,
                          ),
                        ),
                      ],
                      if (thread.pinned) ...[
                        const SizedBox(width: Sp.s6),
                        Icon(
                          AppIcons.pin,
                          size: 15,
                          color: context.colors.onSurface.withValues(
                            alpha: 0.4,
                          ),
                        ),
                      ],
                      if (unread) ...[
                        const SizedBox(width: Sp.s8),
                        Container(
                          constraints: const BoxConstraints(minWidth: 22),
                          height: 22,
                          padding: const EdgeInsets.symmetric(horizontal: 7),
                          decoration: BoxDecoration(
                            color: portal.accent,
                            borderRadius: BorderRadius.circular(Rd.pill),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            thread.unreadCount > 99
                                ? '99+'
                                : '${thread.unreadCount}',
                            style: context.textStyles.labelSmall?.copyWith(
                              color: portal.onAccent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (thread.appointmentAt != null) ...[
                    const SizedBox(height: Sp.s6),
                    _ApptChip(at: thread.appointmentAt!),
                  ] else if (thread.isAiActive) ...[
                    const SizedBox(height: Sp.s6),
                    _AiChip(),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Renders [text] with case-insensitive [query] matches in the accent color
  /// + bold, so search results read like every modern search UI.
  Widget _highlighted(
    BuildContext context,
    String text,
    String query, {
    TextStyle? base,
    int? maxLines,
  }) {
    final style = base ?? context.textStyles.bodyMedium;
    if (query.isEmpty) {
      return Text(
        text,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
        style: style,
      );
    }
    final lower = text.toLowerCase();
    final q = query.toLowerCase();
    final spans = <TextSpan>[];
    var i = 0;
    while (i < text.length) {
      final hit = lower.indexOf(q, i);
      if (hit < 0) {
        spans.add(TextSpan(text: text.substring(i)));
        break;
      }
      if (hit > i) spans.add(TextSpan(text: text.substring(i, hit)));
      spans.add(
        TextSpan(
          text: text.substring(hit, hit + q.length),
          style: context.textStyles.bodyMedium?.copyWith(
            color: context.portal.accent,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
      i = hit + q.length;
    }
    return Text.rich(
      TextSpan(style: style, children: spans),
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}

/// A row id below zero marks a job that has no conversation behind it, so the
/// list can render it like any other while sending taps to the job instead of a
/// chat that doesn't exist.
bool _isStandaloneJob(ChatThread t) => t.id < 0;

int _standaloneRowId(int jobId) => -jobId;

int _jobIdFromRow(ChatThread t) => -t.id;

/// Builds a lightweight synthetic [Job] from the appointment snapshot cached
/// on a [ChatThread] — used for SMS threads that have an appointment but no
/// linked local Job row. Only the fields that [MessengerJobCard] actually reads
/// are set; everything else stays at its nullable default.
Job _syntheticJobFromThread(ChatThread thread, JobStatus status) {
  double? priceMin;
  double? priceMax;
  final priceRange = thread.apptPriceRange;
  if (priceRange != null) {
    final nums = RegExp(r'\d+(?:\.\d+)?')
        .allMatches(priceRange)
        .map((m) => double.tryParse(m.group(0)!))
        .whereType<double>()
        .toList();
    if (nums.length == 1) {
      priceMin = priceMax = nums[0];
    } else if (nums.length >= 2) {
      priceMin = nums[0];
      priceMax = nums[1];
    }
  }
  final now = DateTime.now();
  return Job(
    id: 0,
    ownerUserId: '',
    status: status,
    serviceTitle: thread.apptServiceTitle!,
    materialsMarkupPct: 0.15,
    priceMin: priceMin,
    priceMax: priceMax,
    scheduledAt: thread.appointmentAt,
    createdAt: now,
    updatedAt: now,
  );
}

/// Parse the thread's cached appointment list (apptListJson) into synthetic Jobs
/// for the inbox card: returns the SOONEST active job + the active count. Empty
/// when there's no list (single appointment → caller uses the snapshot path).
({Job? soonest, int count}) _multiJobSummary(ChatThread thread) {
  final raw = thread.apptListJson;
  if (raw == null || raw.isEmpty) return (soonest: null, count: 0);
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return (soonest: null, count: 0);
    final jobs = <Job>[];
    final now = DateTime.now();
    for (final item in decoded) {
      if (item is! Map) continue;
      final a = item.cast<String, dynamic>();
      // Active only — use the backend's is_closed flag (the same one the chat
      // carousel uses) so the inbox count and the carousel never disagree.
      if (a['is_closed'] == true) continue;
      double? lo;
      double? hi;
      final pr = a['price_range'] as String?;
      if (pr != null) {
        final nums = RegExp(r'\d+(?:\.\d+)?')
            .allMatches(pr)
            .map((m) => double.tryParse(m.group(0)!))
            .whereType<double>()
            .toList();
        if (nums.length == 1) {
          lo = nums[0];
          hi = nums[0];
        } else if (nums.length >= 2) {
          lo = nums[0];
          hi = nums[1];
        }
      }
      jobs.add(
        Job(
          id: 0,
          ownerUserId: '',
          status: JobStatus.scheduled,
          serviceTitle: (a['service_type'] as String?) ?? 'Service',
          materialsMarkupPct: 0.15,
          priceMin: lo,
          priceMax: hi,
          scheduledAt: DateTime.tryParse(
            '${a['scheduled_at'] ?? ''}',
          )?.toLocal(),
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    if (jobs.isEmpty) return (soonest: null, count: 0);
    jobs.sort(
      (a, b) => (a.scheduledAt ?? DateTime(9999)).compareTo(
        b.scheduledAt ?? DateTime(9999),
      ),
    );
    return (soonest: jobs.first, count: jobs.length);
  } on Object {
    return (soonest: null, count: 0);
  }
}

class _ApptChip extends StatelessWidget {
  const _ApptChip({required this.at});
  final DateTime at;

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Sp.s8, vertical: Sp.s2),
      decoration: BoxDecoration(
        color: portal.accentSoft,
        borderRadius: BorderRadius.circular(Rd.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AppIcons.calendarCheck, size: 12, color: portal.accentStrong),
          const SizedBox(width: Sp.s4),
          Text(
            context.l10n.threadApptOn(Fmt.dayMonthTime(at)),
            style: context.textStyles.labelSmall?.copyWith(
              color: portal.accentStrong,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _AiChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(AppIcons.sparkleFill, size: 12, color: portal.accentStrong),
        const SizedBox(width: Sp.s4),
        Text(
          context.l10n.threadAiActive,
          style: context.textStyles.labelSmall?.copyWith(
            color: portal.accentStrong,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _SmsBadge extends StatelessWidget {
  const _SmsBadge();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: c.tertiaryContainer,
        borderRadius: BorderRadius.circular(Rd.small),
      ),
      child: Text(
        'SMS',
        style: context.textStyles.labelSmall?.copyWith(
          color: c.onTertiaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Swipe actions on a job card, iOS-Mail style: a short swipe reveals the
/// buttons, a full swipe fires the primary one. Right → mark done (green,
/// undoable). Left → reschedule (amber) and, on a conversation, archive (grey).
/// One consistent direction per intent so it becomes muscle memory.
class _JobSlidable extends StatelessWidget {
  const _JobSlidable({
    required this.child,
    required this.onDone,
    required this.onReschedule,
    this.onArchive,
    this.showDone = true,
    super.key,
  });

  final Widget child;
  final VoidCallback onDone;
  final VoidCallback onReschedule;
  final VoidCallback? onArchive;
  final bool showDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final radius = BorderRadius.circular(Rd.large);
    return Slidable(
      key: key,
      groupTag: 'inbox', // only one row open at a time
      startActionPane: showDone
          ? ActionPane(
              motion: const DrawerMotion(),
              extentRatio: 0.26,
              // Full swipe right marks done directly, then snaps back (the row
              // stays, now completed) — confirmDismiss returns false.
              dismissible: DismissiblePane(
                onDismissed: () {},
                closeOnCancel: true,
                confirmDismiss: () async {
                  onDone();
                  return false;
                },
              ),
              children: [
                SlidableAction(
                  onPressed: (_) => onDone(),
                  backgroundColor: AppColors.success,
                  foregroundColor: Colors.white,
                  icon: AppIcons.check,
                  label: l10n.swipeDone,
                  borderRadius: radius,
                ),
              ],
            )
          : null,
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: onArchive != null ? 0.5 : 0.26,
        children: [
          // Archive first: Jason describes the gesture as "swipe right to mark
          // as Complete and left to Archive", so the first thing a left swipe
          // reveals has to be Archive. Reschedule (his own ask from July) sits
          // behind it.
          if (onArchive != null)
            SlidableAction(
              onPressed: (_) => onArchive!(),
              backgroundColor: context.colors.onSurface.withValues(alpha: 0.55),
              foregroundColor: Colors.white,
              icon: AppIcons.archive,
              label: l10n.swipeArchive,
              borderRadius: radius,
            ),
          SlidableAction(
            onPressed: (_) => onReschedule(),
            backgroundColor: AppColors.warning,
            foregroundColor: Colors.white,
            icon: AppIcons.schedule,
            label: l10n.swipeReschedule,
            borderRadius: radius,
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Thin coloured rails down both edges of a row, naming the swipe that edge
/// performs. Swipe actions were invisible until you happened to try one, so
/// most people never found them.
///
/// Each rail is drawn only when that row really has the action behind it: an
/// SMS conversation with no local job can only be archived, and promising it a
/// "Done" it doesn't have would be worse than showing nothing.
class _SwipeRails extends StatelessWidget {
  const _SwipeRails({
    required this.child,
    this.leading,
    this.trailing,
  });

  final Widget child;

  /// (colour, label) for the left edge - the swipe-right action.
  final (Color, String)? leading;

  /// (colour, label) for the right edge - the swipe-left action.
  final (Color, String)? trailing;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (leading case (final color, final label))
            _Rail(color: color, label: label, pointsRight: true),
          Expanded(child: child),
          if (trailing case (final color, final label))
            _Rail(color: color, label: label, pointsRight: false),
        ],
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({
    required this.color,
    required this.label,
    required this.pointsRight,
  });
  final Color color;
  final String label;
  final bool pointsRight;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      color: color.withValues(alpha: 0.14),
      padding: const EdgeInsets.symmetric(vertical: Sp.s6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            pointsRight ? AppIcons.chevronRight : AppIcons.chevronLeft,
            size: 11,
            color: color,
          ),
          const SizedBox(height: 2),
          // Reads bottom-to-top on the left rail and top-to-bottom on the
          // right, so each one runs away from the card it belongs to.
          Flexible(
            child: RotatedBox(
              quarterTurns: pointsRight ? 3 : 1,
              child: FittedBox(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  style: context.textStyles.labelSmall?.copyWith(
                    color: color,
                    fontSize: 9,
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The reveal behind a thread row when swiping to archive/unarchive.
class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.archived, this.card = false});
  final bool archived;

  /// Card rows float inside gutters, so the reveal matches their rounded
  /// footprint instead of painting an edge-to-edge slab behind them.
  final bool card;

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    return Container(
      alignment: Alignment.centerRight,
      margin: card
          ? const EdgeInsets.symmetric(horizontal: Sp.s12, vertical: Sp.s6)
          : EdgeInsets.zero,
      padding: const EdgeInsets.only(right: Sp.s24),
      decoration: BoxDecoration(
        color: portal.accentSoft,
        borderRadius: card ? BorderRadius.circular(Rd.large) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            archived ? AppIcons.messages : AppIcons.markDone,
            size: 18,
            color: portal.accentStrong,
          ),
          const SizedBox(width: Sp.s8),
          LabelText.s(
            archived
                ? context.l10n.threadUnarchive
                : context.l10n.threadArchive,
            color: portal.accentStrong,
          ),
        ],
      ),
    );
  }
}

/// Long-press menu on an inbox conversation — the standard messenger actions:
/// pin, mute, mark unread, archive and delete. Pin/mute/unread are device-local;
/// delete removes the conversation locally and on the server.
Future<void> _showThreadMenu(
  BuildContext context,
  WidgetRef ref,
  ChatThread thread,
) async {
  final l10n = context.l10n;
  final repo = ref.read(chatRepositoryProvider);
  final archived = thread.status == ThreadStatus.archived;
  await showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Wrap(
        children: [
          ListTile(
            leading: const Icon(AppIcons.pin),
            title: Text(thread.pinned ? l10n.chatUnpin : l10n.chatPin),
            onTap: () {
              Navigator.of(ctx).pop();
              unawaited(repo.setPinned(thread.id, !thread.pinned));
            },
          ),
          ListTile(
            leading: const Icon(AppIcons.mute),
            title: Text(thread.muted ? l10n.chatUnmute : l10n.chatMute),
            onTap: () {
              Navigator.of(ctx).pop();
              unawaited(repo.setMuted(thread.id, !thread.muted));
            },
          ),
          ListTile(
            leading: const Icon(AppIcons.markUnread),
            title: Text(
              thread.unreadCount > 0 ? l10n.chatMarkRead : l10n.chatMarkUnread,
            ),
            onTap: () {
              Navigator.of(ctx).pop();
              if (thread.unreadCount > 0) {
                unawaited(repo.markRead(thread.id, thread.remoteId));
              } else {
                unawaited(repo.markThreadUnread(thread.id));
              }
            },
          ),
          ListTile(
            leading: const Icon(AppIcons.archive),
            title: Text(archived ? l10n.threadUnarchive : l10n.threadArchive),
            onTap: () {
              Navigator.of(ctx).pop();
              unawaited(
                repo.setStatus(
                  thread.id,
                  archived ? ThreadStatus.open : ThreadStatus.archived,
                ),
              );
            },
          ),
          ListTile(
            leading: Icon(AppIcons.trash, color: context.colors.error),
            title: Text(
              l10n.chatDelete,
              style: TextStyle(color: context.colors.error),
            ),
            onTap: () async {
              Navigator.of(ctx).pop();
              final ok = await showDialog<bool>(
                context: context,
                builder: (dctx) => AlertDialog(
                  content: Text(l10n.chatDeleteConfirm),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dctx).pop(false),
                      child: Text(l10n.actionCancel),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(dctx).pop(true),
                      child: Text(
                        l10n.chatDelete,
                        style: TextStyle(color: context.colors.error),
                      ),
                    ),
                  ],
                ),
              );
              if (ok != true || !context.mounted) return;
              await repo.deleteThread(thread.id, thread.remoteId);
              if (context.mounted) {
                AppSnackBar.show(context, l10n.chatDeleted);
              }
            },
          ),
        ],
      ),
    ),
  );
}
