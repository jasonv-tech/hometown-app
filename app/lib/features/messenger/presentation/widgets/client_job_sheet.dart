import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/forms/fields/app_address_field.dart';
import 'package:hometown_workforce/core/forms/fields/app_datetime_field.dart';
import 'package:hometown_workforce/core/forms/fields/app_money_field.dart';
import 'package:hometown_workforce/core/utils/contact_actions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_form_sheet.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/app_text_field.dart';
import 'package:hometown_workforce/core/widgets/avatar_tile.dart';
import 'package:hometown_workforce/features/chat/data/chat_repository.dart';
import 'package:hometown_workforce/features/customers/data/customers_repository.dart';
import 'package:hometown_workforce/features/jobs/data/job_photo_sync.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';
import 'package:hometown_workforce/features/jobs/presentation/job_status_pill.dart';
import 'package:hometown_workforce/features/jobs/presentation/widgets/job_photo_image.dart';
import 'package:hometown_workforce/features/messenger/data/customer_jobs.dart';
import 'package:hometown_workforce/features/notifications/data/notification_service.dart';
import 'package:hometown_workforce/features/schedule/data/appointments_api.dart';
import 'package:image_picker/image_picker.dart';

/// The customer behind a conversation and every job on it: phone with
/// call/copy, a swipeable card per job, and an editor for the visible one
/// (price, time, address, notes). This is where the contractor fixes what the
/// assistant booked wrong, without leaving the chat.
class ClientJobSheet extends ConsumerStatefulWidget {
  const ClientJobSheet({required this.thread, super.key});

  final ChatThread thread;

  static Future<void> show(BuildContext context, ChatThread thread) =>
      AppFormSheet.show<void>(
        context,
        title: context.l10n.clientSheetTitle,
        child: ClientJobSheet(thread: thread),
      );

  @override
  ConsumerState<ClientJobSheet> createState() => _ClientJobSheetState();
}

class _ClientJobSheetState extends ConsumerState<ClientJobSheet> {
  // viewportFraction < 1 leaves the next card peeking in, so it's obvious
  // there's more than one job to swipe through.
  final _page = PageController(viewportFraction: 0.92);

  /// One draft per job, keyed by job identity rather than position: the list
  /// rebuilds whenever a job syncs or reorders, and reusing the controllers
  /// keeps whatever the contractor already typed.
  final _drafts = <String, _JobDraft>{};

  int _index = 0;
  bool _saving = false;

  @override
  void dispose() {
    for (final d in _drafts.values) {
      d.dispose();
    }
    _page.dispose();
    super.dispose();
  }

  String _keyFor(CustomerJob job, int i) {
    if (job.jobId != null) return 'job:${job.jobId}';
    final appt = job.appointmentRemoteId;
    if (appt != null) return 'appt:$appt';
    return 'idx:$i';
  }

  _JobDraft _draftFor(CustomerJob job, int i) =>
      _drafts.putIfAbsent(_keyFor(job, i), () => _JobDraft(job));

  final _picker = ImagePicker();

  Future<void> _pickPhotos(_JobDraft draft) async {
    final picked = await _picker.pickMultiImage(
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 80,
    );
    if (picked.isEmpty || !mounted) return;
    setState(() => draft.photos.addAll(picked.map((x) => x.path)));
  }

  /// Turns a conversation the assistant hasn't booked into a real job, so the
  /// contractor can price it, time it and take notes on it like any other.
  /// Returns its local id, or null when it couldn't be created.
  Future<int?> _createFromLead(CustomerJob job, _JobDraft draft) async {
    final result = await ref
        .read(jobsRepositoryProvider)
        .create(
          serviceTitle: job.serviceTitle,
          customerId: widget.thread.customerId,
          status: draft.scheduledAt == null
              ? JobStatus.pending
              : JobStatus.scheduled,
        );

    return result.fold(
      (id) async {
        // Tie it to the conversation, or the backend's lead snapshot keeps
        // showing next to it and the next save creates yet another job.
        await ref.read(appDatabaseProvider).pinThreadJob(widget.thread.id, id);
        return id;
      },
      (failure) {
        if (mounted) {
          AppSnackBar.show(
            context,
            failure.localized(context.l10n),
            isError: true,
          );
        }
        return null;
      },
    );
  }

  Future<void> _save(CustomerJob job, _JobDraft draft) async {
    if (_saving || !draft.priceRangeOk) return;

    // A lead the assistant is still working out has no job row yet: this is
    // where it becomes one, so a price or a time can be set before it books.
    final id = job.jobId ?? await _createFromLead(job, draft);
    if (id == null || !mounted) return;

    // Read the row itself: the jobs stream hasn't re-emitted yet on the turn
    // that just created it.
    final row = await ref.read(jobByIdProvider(id).future);
    if (row == null || !mounted) {
      if (mounted) {
        AppSnackBar.show(context, context.l10n.jobNotFound, isError: true);
      }
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    final scheduledAt = draft.scheduledAt;
    final address = draft.address.text.trim();
    final notes = draft.notes.text.trim();
    final title = row.serviceTitle;

    // Ask the server before writing anything down. The move used to be
    // committed locally first — row updated, reminder armed — and only then
    // pushed, with no rollback if it came back refused. So a rejected time
    // still showed on the contractor's own calendar, alongside the job that
    // was really there: two jobs at the same hour, which is exactly what
    // Jason photographed. Offline still works, because _pushReschedule queues
    // the move and reports success when the server simply cannot be reached.
    if (!await _pushReschedule(job, draft)) return;
    if (!mounted) return;

    final result = await ref
        .read(jobsRepositoryProvider)
        .update(
          row.copyWith(
            priceMin: Value(draft.priceValue(draft.priceLow)),
            priceMax: Value(draft.priceValue(draft.priceHigh)),
            notes: Value(notes.isEmpty ? null : notes),
            address: Value(address.isEmpty ? null : address),
            scheduledAt: Value(scheduledAt),
            photoPathsJson: Value(
              draft.photos.isEmpty ? null : jsonEncode(draft.photos),
            ),
          ),
        );
    if (!mounted) return;

    final failure = result.fold((_) => null, (f) => f);
    if (failure != null) {
      setState(() => _saving = false);
      AppSnackBar.show(context, failure.localized(context.l10n), isError: true);
      return;
    }

    final notifier = ref.read(notificationServiceProvider);
    if (scheduledAt != null) {
      unawaited(
        notifier.scheduleJobReminder(
          jobId: id,
          scheduledAt: scheduledAt,
          title: title,
          address: address.isEmpty ? null : address,
        ),
      );
    } else {
      unawaited(notifier.cancelJobReminder(id));
    }
    unawaited(ref.read(jobPhotoSyncProvider).push(id));

    AppSnackBar.success(context, context.l10n.jobSaved);
    Navigator.of(context).pop();
  }

  /// Mirror a time change onto the backend appointment. Without this the row
  /// moves locally while the cloud keeps booking around the old slot.
  ///
  /// Clearing the time is left local-only: there is no "unschedule" on the
  /// appointment, and cancelling it outright is not what the contractor asked
  /// for by emptying a field.
  Future<bool> _pushReschedule(CustomerJob job, _JobDraft draft) async {
    final apptId = job.appointmentRemoteId;
    final at = draft.scheduledAt;
    if (apptId == null || at == null || at == job.scheduledAt) return true;

    final result = await ref
        .read(appointmentsApiProvider)
        .reschedule(apptId, at);
    if (!mounted) return false;
    final failure = result.fold((_) => null, (f) => f);
    if (failure == null) return true;
    setState(() => _saving = false);
    AppSnackBar.show(
      context,
      failure.localizedForScheduling(context.l10n),
      isError: true,
    );
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The live row, not the copy this sheet opened with: saving a lead pins the
    // job it creates onto the thread, and a stale copy would keep showing the
    // backend's lead snapshot beside it.
    final thread =
        ref.watch(threadByIdProvider(widget.thread.id)).value ?? widget.thread;
    final jobs = ref.watch(customerJobsProvider(thread));

    final customer = thread.customerId == null
        ? null
        : ref.watch(customerByIdProvider(thread.customerId!)).value;
    final name = customer != null
        ? [customer.firstName, customer.lastName ?? ''].join(' ').trim()
        : (thread.sourceNumber ?? l10n.threadFallbackName);
    // Never sourceNumber: that is the display title, which is the customer's
    // name once the assistant learns it — Call would try to dial the name.
    final phone = customer?.phone ?? thread.customerPhone;

    // Keep the index in range if the list shrank while the sheet is open (a
    // job got completed or cancelled elsewhere).
    if (_index >= jobs.length && jobs.isNotEmpty) {
      _index = jobs.length - 1;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _page.hasClients) _page.jumpToPage(_index);
      });
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(
          name: name,
          phone: phone,
          customerId: thread.customerId,
        ),
        const SizedBox(height: Sp.s20),
        if (jobs.isEmpty)
          BodyText.m(l10n.clientSheetNoJobs, muted: true)
        else ...[
          _JobCarousel(
            jobs: jobs,
            index: _index,
            controller: _page,
            onPageChanged: (i) => setState(() => _index = i),
          ),
          const SizedBox(height: Sp.s16),
          _JobEditor(
            job: jobs[_index],
            draft: _draftFor(jobs[_index], _index),
            saving: _saving,
            onChanged: () => setState(() {}),
            onSave: _save,
            onAddPhotos: () =>
                unawaited(_pickPhotos(_draftFor(jobs[_index], _index))),
          ),
        ],
      ],
    );
  }
}

/// Editable state for one job. Held per job so swiping the carousel never
/// silently drops what was typed on the previous card.
class _JobDraft {
  _JobDraft(CustomerJob job)
    : priceLow = TextEditingController(
        text: job.priceMin?.toStringAsFixed(0) ?? '',
      ),
      priceHigh = TextEditingController(
        text: job.priceMax?.toStringAsFixed(0) ?? '',
      ),
      notes = TextEditingController(text: job.notes ?? ''),
      address = TextEditingController(text: job.address ?? ''),
      scheduledAt = job.scheduledAt,
      photos = [...job.photoPaths];

  final TextEditingController priceLow;
  final TextEditingController priceHigh;
  final TextEditingController notes;
  final TextEditingController address;
  DateTime? scheduledAt;
  final List<String> photos;

  double? priceValue(TextEditingController c) =>
      c.text.trim().isEmpty ? null : AppMoneyField.valueOf(c.text);

  bool get priceRangeOk {
    final lo = AppMoneyField.valueOf(priceLow.text);
    final hi = AppMoneyField.valueOf(priceHigh.text);
    return lo == 0 || hi == 0 || hi >= lo;
  }

  void dispose() {
    priceLow.dispose();
    priceHigh.dispose();
    notes.dispose();
    address.dispose();
  }
}

/// Who the conversation is with, plus the two things a contractor reaches for
/// mid-chat: call the number, or copy it.
class _Header extends StatelessWidget {
  const _Header({required this.name, required this.phone, this.customerId});

  final String name;
  final String? phone;
  final int? customerId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final number = phone;
    final hasPhone = number != null && number.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            AvatarTile(label: name, size: 48),
            const SizedBox(width: Sp.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TitleText.m(name),
                  if (hasPhone) ...[
                    const SizedBox(height: Sp.s2),
                    BodyText.s(Fmt.phone(number), muted: true),
                  ],
                ],
              ),
            ),
            if (customerId != null)
              TextButton(
                onPressed: () {
                  // Resolve the router before popping: afterwards this element
                  // is defunct and the lookup throws.
                  final router = GoRouter.of(context);
                  Navigator.of(context).pop();
                  unawaited(router.push('/customer/$customerId'));
                },
                child: Text(l10n.clientSheetViewCustomer),
              ),
          ],
        ),
        const SizedBox(height: Sp.s14),
        if (!hasPhone)
          BodyText.s(l10n.clientSheetNoPhone, muted: true)
        else
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => unawaited(ContactActions.call(number)),
                  icon: const Icon(AppIcons.phone, size: 18),
                  label: Text(l10n.customerCall),
                ),
              ),
              const SizedBox(width: Sp.s12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    unawaited(Clipboard.setData(ClipboardData(text: number)));
                    AppSnackBar.success(context, l10n.phoneCopied);
                  },
                  icon: const Icon(AppIcons.copy, size: 18),
                  label: Text(l10n.phoneCopy),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// The customer's jobs as swipeable cards. One job renders as a plain card —
/// no PageView, no dots, nothing to suggest there's more.
class _JobCarousel extends StatelessWidget {
  const _JobCarousel({
    required this.jobs,
    required this.index,
    required this.controller,
    required this.onPageChanged,
  });

  final List<CustomerJob> jobs;
  final int index;
  final PageController controller;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    if (jobs.length == 1) return _JobCard(job: jobs.first);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: Sp.s8),
          child: LabelText.s(
            context.l10n.threadJobsCount(index + 1, jobs.length),
            color: context.portal.accentStrong,
          ),
        ),
        // Grows with the text scale so the price/date line is never cut off.
        SizedBox(
          height: (84 * MediaQuery.textScalerOf(context).scale(1)).clamp(
            84,
            132,
          ),
          child: PageView.builder(
            controller: controller,
            physics: const BouncingScrollPhysics(),
            onPageChanged: onPageChanged,
            itemCount: jobs.length,
            itemBuilder: (_, i) => Padding(
              padding: EdgeInsets.only(right: i == jobs.length - 1 ? 0 : Sp.s8),
              child: _JobCard(job: jobs[i]),
            ),
          ),
        ),
        const SizedBox(height: Sp.s10),
        _CarouselDots(count: jobs.length, index: index),
      ],
    );
  }
}

/// One job at a glance: what it is, where it stands, what it's worth and when.
class _JobCard extends StatelessWidget {
  const _JobCard({required this.job});

  final CustomerJob job;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = job.scheduledAt;
    final summary = [
      ?job.price,
      if (at != null) Fmt.dayMonthTime(at) else l10n.clientSheetNoTime,
    ].join('  ·  ');

    return Container(
      padding: const EdgeInsets.all(Sp.s14),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(Rd.large),
        border: Border.all(
          color: context.portal.accent.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  job.serviceTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: Sp.s8),
              JobStatusPill(job.status),
            ],
          ),
          const SizedBox(height: Sp.s6),
          Text(
            summary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.bodySmall?.copyWith(
              color: context.colors.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}

/// The fields for the visible job. A job the device hasn't synced as a row has
/// nothing to write to, so it reads out greyed with an explanation instead of
/// pretending to save.
class _JobEditor extends StatelessWidget {
  const _JobEditor({
    required this.job,
    required this.draft,
    required this.saving,
    required this.onChanged,
    required this.onSave,
    required this.onAddPhotos,
  });

  final CustomerJob job;
  final _JobDraft draft;
  final bool saving;
  final VoidCallback onChanged;
  final void Function(CustomerJob job, _JobDraft draft) onSave;
  final VoidCallback onAddPhotos;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // A lead with no row yet is still editable: saving creates it. Only a job
    // that lives in the cloud and hasn't reached this phone can't be touched,
    // since writing here would fork it on the next sync.
    final editable = job.jobId != null || job.appointmentRemoteId == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IgnorePointer(
          ignoring: !editable,
          child: Opacity(
            opacity: editable ? 1 : 0.5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppMoneyField(
                        label: l10n.jobPriceLow,
                        controller: draft.priceLow,
                        onChanged: (_) => onChanged(),
                      ),
                    ),
                    const SizedBox(width: Sp.s12),
                    Expanded(
                      child: AppMoneyField(
                        label: l10n.jobPriceHigh,
                        controller: draft.priceHigh,
                        errorText: draft.priceRangeOk
                            ? null
                            : l10n.fieldPriceRange,
                        onChanged: (_) => onChanged(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Sp.s14),
                AppDateTimeField(
                  label: l10n.jobScheduledFor,
                  value: draft.scheduledAt,
                  onChanged: (v) {
                    draft.scheduledAt = v;
                    onChanged();
                  },
                ),
                const SizedBox(height: Sp.s14),
                AppAddressField(
                  label: l10n.jobAddress,
                  controller: draft.address,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: Sp.s14),
                AppTextField(
                  label: l10n.jobNotes,
                  controller: draft.notes,
                  maxLines: 3,
                ),
                const SizedBox(height: Sp.s14),
                JobPhotoPicker(
                  paths: draft.photos,
                  onAdd: onAddPhotos,
                  onRemove: (i) {
                    draft.photos.removeAt(i);
                    onChanged();
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Sp.s20),
        if (editable)
          FilledButton(
            onPressed: saving || !draft.priceRangeOk
                ? null
                : () => onSave(job, draft),
            child: Text(l10n.commonSave),
          )
        else
          const _NotSyncedNotice(),
      ],
    );
  }
}

/// Why the fields above are dead: the job lives in the cloud but has no row on
/// this phone yet, and writing one here would duplicate it on the next sync.
class _NotSyncedNotice extends StatelessWidget {
  const _NotSyncedNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Sp.s12),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHighest.withValues(
          alpha: context.isDark ? 0.4 : 0.6,
        ),
        borderRadius: BorderRadius.circular(Rd.medium),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            AppIcons.warning,
            size: 16,
            color: context.colors.onSurface.withValues(alpha: 0.5),
          ),
          const SizedBox(width: Sp.s8),
          Expanded(
            child: BodyText.s(context.l10n.clientSheetNotSynced, muted: true),
          ),
        ],
      ),
    );
  }
}

/// Page dots for the job carousel: the active dot stretches into a pill, the
/// rest stay small and dim.
class _CarouselDots extends StatelessWidget {
  const _CarouselDots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: active ? 18 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: active
                ? portal.accentStrong
                : portal.accentStrong.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}
