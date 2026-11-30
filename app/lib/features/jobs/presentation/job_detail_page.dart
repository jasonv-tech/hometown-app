import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/maps/map_preview.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/utils/contact_actions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_fab.dart';
import 'package:hometown_workforce/core/widgets/app_form_sheet.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/collapsible_section.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/photo_viewer.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/core/widgets/staggered_entrance.dart';
import 'package:hometown_workforce/features/customers/data/customers_repository.dart';
import 'package:hometown_workforce/features/estimates/data/estimate_price.dart';
import 'package:hometown_workforce/features/estimates/data/estimates_repository.dart';
import 'package:hometown_workforce/features/estimates/presentation/estimate_status_pill.dart';
import 'package:hometown_workforce/features/invoices/data/invoices_repository.dart';
import 'package:hometown_workforce/features/invoices/domain/invoice_number.dart';
import 'package:hometown_workforce/features/invoices/presentation/invoice_status_pill.dart';
import 'package:hometown_workforce/features/jobs/data/job_photo_sync.dart';
import 'package:hometown_workforce/features/jobs/data/job_task.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';
import 'package:hometown_workforce/features/jobs/presentation/job_status_pill.dart';
import 'package:hometown_workforce/features/jobs/presentation/new_job_sheet.dart';
import 'package:hometown_workforce/features/jobs/presentation/refer_job_sheet.dart';
import 'package:hometown_workforce/features/jobs/presentation/widgets/checklist_view.dart';
import 'package:hometown_workforce/features/jobs/presentation/widgets/job_drive_info.dart';
import 'package:hometown_workforce/features/jobs/presentation/widgets/job_photo_image.dart';
import 'package:hometown_workforce/features/jobs/presentation/widgets/showcase_card.dart';
import 'package:hometown_workforce/features/messenger/presentation/new_sms_sheet.dart';
import 'package:hometown_workforce/features/messenger/presentation/open_texts.dart';
import 'package:hometown_workforce/features/subscription/data/entitlements_controller.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Full detail for a single job: status, schedule, price, address, notes,
/// linked customer. Edit / mark done / delete from here.
class JobDetailPage extends ConsumerWidget {
  const JobDetailPage({required this.id, super.key});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final job = ref.watch(jobByIdProvider(id));
    final loaded = job.value;
    return AppPageScaffold(
      title: context.l10n.jobsTitle,
      floatingActionButton: loaded != null && ref.watch(hasTier2Provider)
          ? _TextsFab(job: loaded)
          : null,
      body: job.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            EmptyStateView(icon: AppIcons.job, title: context.l10n.jobNotFound),
        data: (row) => row == null
            ? EmptyStateView(
                icon: AppIcons.job,
                title: context.l10n.jobNotFound,
              )
            : _Body(job: row),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.job});
  final Job job;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.jobDelete),
        content: Text(l10n.jobDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: Text(l10n.jobDelete),
          ),
        ],
      ),
    );
    if ((ok ?? false) && context.mounted) {
      await ref.read(jobsRepositoryProvider).delete(job);
      if (context.mounted) context.pop();
    }
  }

  Future<void> _markDone(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final result = await ref.read(jobsRepositoryProvider).markDone(job);
    if (!context.mounted) return;
    result.fold(
      (_) {
        unawaited(HapticFeedback.mediumImpact());
        AppSnackBar.success(context, l10n.jobMarkedDone);
      },
      (f) =>
          AppSnackBar.show(context, f.localized(context.l10n), isError: true),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final price = Fmt.priceRange(job.priceMin, job.priceMax);
    return StaggeredEntrance(
      children: [
        Row(
          children: [
            Expanded(child: TitleText.l(job.serviceTitle)),
            const SizedBox(width: Sp.s8),
            JobStatusPill(job.status),
          ],
        ),
        const SizedBox(height: Sp.s16),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Row(
                icon: AppIcons.schedule,
                label: l10n.jobScheduledFor,
                value: job.scheduledAt != null
                    ? Fmt.dayMonthTime(job.scheduledAt!)
                    : l10n.jobNoSchedule,
              ),
              if (price != null)
                _Row(
                  icon: AppIcons.price,
                  label: l10n.jobPriceLow,
                  value: price,
                ),
              if (job.address != null)
                InkWell(
                  onTap: () => unawaited(ContactActions.map(job.address!)),
                  child: _Row(
                    icon: AppIcons.mapPin,
                    label: l10n.jobAddress,
                    value: job.address!,
                  ),
                ),
            ],
          ),
        ),
        if (job.address != null && job.address!.isNotEmpty) ...[
          const SizedBox(height: Sp.s12),
          JobDriveInfo(address: job.address!),
          const SizedBox(height: Sp.s12),
          MapPreview(address: job.address, height: 150, label: l10n.jobAddress),
        ],
        const SizedBox(height: Sp.s12),
        CollapsibleSection(
          title: l10n.jobNotes,
          children: [
            if (job.notes case final notes? when notes.isNotEmpty)
              SectionCard(child: BodyText.m(notes))
            else
              InkWell(
                borderRadius: BorderRadius.circular(Rd.large),
                onTap: () => NewJobSheet.show(context, existing: job),
                child: SectionCard(
                  child: Row(
                    children: [
                      Icon(
                        AppIcons.add,
                        size: 18,
                        color: context.colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: Sp.s8),
                      BodyText.m(l10n.jobNotesEmpty, muted: true),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: Sp.s12),
        CollapsibleSection(
          title: l10n.jobTasks,
          children: [
            if (decodeTasks(job.tasksJson) case final tasks
                when tasks.isNotEmpty)
              SectionCard(
                child: ChecklistView(
                  tasks: tasks,
                  onToggle: (task) => unawaited(
                    ref
                        .read(jobsRepositoryProvider)
                        .update(
                          job.copyWith(
                            tasksJson: Value(
                              encodeTasks([
                                for (final t in tasks)
                                  t.id == task.id
                                      ? t.copyWith(done: !t.done)
                                      : t,
                              ]),
                            ),
                          ),
                        ),
                  ),
                ),
              )
            else
              InkWell(
                borderRadius: BorderRadius.circular(Rd.large),
                onTap: () => NewJobSheet.show(context, existing: job),
                child: SectionCard(
                  child: Row(
                    children: [
                      Icon(
                        AppIcons.add,
                        size: 18,
                        color: context.colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: Sp.s8),
                      BodyText.m(l10n.jobTasksEmpty, muted: true),
                    ],
                  ),
                ),
              ),
          ],
        ),
        if (decodePhotoPaths(job.photoPathsJson) case final photos
            when photos.isNotEmpty) ...[
          const SizedBox(height: Sp.s12),
          CollapsibleSection(
            title: l10n.jobPhotos,
            children: [SectionCard(child: _PhotoGrid(paths: photos))],
          ),
        ],
        // Right under the photos, because that is what it is about and that is
        // where a contractor already is when they finish adding the after shot.
        ShowcaseCard(job: job),
        if (job.customerId != null) ...[
          const SizedBox(height: Sp.s12),
          _LinkedCustomer(customerId: job.customerId!, job: job),
        ],
        _RelatedRecords(jobId: job.id),
        const SizedBox(height: Sp.s24),
        // Marking work done survives a cancellation on purpose. A quiet
        // conversation auto-cancels the appointment, and Jason's jobs take
        // return visits, so the customer goes quiet while the work is still
        // very much happening. Hiding this button left him with finished jobs
        // he could not close: "All these job i actually finished but now I
        // cant mark them as finished."
        if (job.status != JobStatus.completed) ...[
          if (job.customerId != null && job.status != JobStatus.cancelled) ...[
            _OnMyWayButton(job: job),
            const SizedBox(height: Sp.s12),
          ],
          FilledButton.icon(
            onPressed: () => _markDone(context, ref),
            icon: const Icon(AppIcons.markDone, size: 18),
            label: Text(l10n.jobMarkDone),
          ),
          const SizedBox(height: Sp.s12),
          // Refer to another pro — only when linked to a server appointment
          // (referrals attach to the appointment), and never for a cancelled
          // job: there is nothing left to hand anyone.
          if (job.status != JobStatus.cancelled &&
              job.appointmentRemoteId != null &&
              job.appointmentRemoteId!.isNotEmpty) ...[
            OutlinedButton.icon(
              onPressed: () =>
                  ReferJobSheet.show(context, job.appointmentRemoteId!),
              icon: const Icon(AppIcons.share, size: 18),
              label: Text(l10n.referJobAction),
            ),
            const SizedBox(height: Sp.s12),
          ],
        ],
        _MoneyActions(job: job),
        const SizedBox(height: Sp.s12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => NewJobSheet.show(context, existing: job),
                icon: const Icon(AppIcons.user, size: 18),
                label: Text(l10n.jobEdit),
              ),
            ),
            const SizedBox(width: Sp.s12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _confirmDelete(context, ref),
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.colors.error,
                ),
                icon: const Icon(AppIcons.close, size: 18),
                label: Text(l10n.jobDelete),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PhotoGrid extends StatelessWidget {
  const _PhotoGrid({required this.paths});

  final List<String> paths;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: Sp.s8,
      runSpacing: Sp.s8,
      children: [
        for (var i = 0; i < paths.length; i++)
          JobPhotoThumb(
            path: paths[i],
            onTap: () => PhotoViewer.show(
              context,
              [for (final p in paths) jobPhotoProvider(p)],
              initialIndex: i,
            ),
          ),
      ],
    );
  }
}

class _LinkedCustomer extends ConsumerWidget {
  const _LinkedCustomer({required this.customerId, required this.job});
  final int customerId;
  final Job job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customer = ref.watch(customerByIdProvider(customerId)).value;
    if (customer == null) return const SizedBox.shrink();
    final name = [
      customer.firstName,
      customer.lastName,
    ].whereType<String>().join(' ');
    final phone = customer.phone;
    return SectionCard(
      onTap: () => context.push('/customer/$customerId'),
      child: Row(
        children: [
          Icon(AppIcons.user, size: 20, color: context.portal.accent),
          const SizedBox(width: Sp.s12),
          Expanded(child: TitleText.s(name, maxLines: 1)),
          if (phone != null && phone.isNotEmpty) ...[
            IconButton(
              tooltip: context.l10n.customerCall,
              onPressed: () => unawaited(ContactActions.call(phone)),
              icon: Icon(
                PhosphorIconsRegular.phone,
                size: 20,
                color: context.portal.accent,
              ),
            ),
            IconButton(
              tooltip: context.l10n.customerText,
              // In-app SMS from the business line, not the native texting app.
              onPressed: () => unawaited(
                openTexts(context, ref, customer: customer, job: job),
              ),
              icon: Icon(
                AppIcons.messages,
                size: 20,
                color: context.portal.accent,
              ),
            ),
          ],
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

/// Quotes and invoices tied to this job, shown inline so the job is a hub for
/// its whole money trail — tap any row to open it. Hidden when there are none,
/// so a brand-new job stays clean.
///
/// An invoice row says which invoice it is, when it was made and where it
/// stands. It read "$227.00 draft" twice on Jason's mailbox job (8-oct), the
/// same invoice made twice because nothing said the first one was right there.
class _RelatedRecords extends ConsumerWidget {
  const _RelatedRecords({required this.jobId});
  final int jobId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final estimates = _newestFirst(
      ref.watch(estimatesByJobProvider(jobId)).value ?? const <Estimate>[],
      (e) => e.createdAt,
    );
    final invoices = _newestFirst(
      ref.watch(invoicesByJobProvider(jobId)).value ?? const <Invoice>[],
      (i) => i.createdAt,
    );
    if (estimates.isEmpty && invoices.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (estimates.isNotEmpty) ...[
          const SizedBox(height: Sp.s12),
          LabelText.s(l10n.estimatesTitle, uppercase: true),
          const SizedBox(height: Sp.s6),
          for (final e in estimates)
            Padding(
              padding: const EdgeInsets.only(bottom: Sp.s6),
              child: _RelatedRow(
                icon: AppIcons.quote,
                title: e.serviceTitle,
                subtitle: Fmt.dayMonth(e.createdAt),
                amount: e.priceLabel ?? '',
                status: EstimateStatusPill(e.status),
                onTap: () => context.push('/estimate/${e.id}'),
              ),
            ),
        ],
        if (invoices.isNotEmpty) ...[
          const SizedBox(height: Sp.s12),
          LabelText.s(l10n.invoicesTitle, uppercase: true),
          const SizedBox(height: Sp.s6),
          for (final i in invoices)
            Padding(
              padding: const EdgeInsets.only(bottom: Sp.s6),
              child: _RelatedRow(
                icon: AppIcons.receipt,
                title: l10n.jobInvoiceRow(invoiceNumber(i)),
                subtitle: Fmt.dayMonth(i.createdAt),
                amount: Fmt.moneyCents(i.totalCents / 100),
                status: InvoiceStatusPill(i.status),
                onTap: () => context.push('/invoice/${i.id}'),
              ),
            ),
        ],
      ],
    );
  }
}

/// Newest first, whatever order the store hands them in.
List<T> _newestFirst<T>(List<T> rows, DateTime Function(T) at) =>
    [...rows]..sort((a, b) => at(b).compareTo(at(a)));

class _RelatedRow extends StatelessWidget {
  const _RelatedRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.status,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final String amount;
  final Widget status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 18, color: context.portal.accent),
          const SizedBox(width: Sp.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TitleText.s(title, maxLines: 1),
                const SizedBox(height: Sp.s2),
                LabelText.s(
                  subtitle,
                  color: context.colors.onSurfaceVariant,
                  maxLines: 1,
                ),
              ],
            ),
          ),
          const SizedBox(width: Sp.s8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (amount.isNotEmpty) ...[
                TitleText.s(amount, maxLines: 1),
                const SizedBox(height: Sp.s4),
              ],
              status,
            ],
          ),
          const SizedBox(width: Sp.s8),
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

/// See the quote, bill the job, see the bill, all from the job.
///
/// Jason, 8-oct: contractors asked how to see an invoice they had just made;
/// it took going back to Home and opening Invoices. "View invoice" sits under
/// "Create invoice" once there is one, as he asked. And "Create invoice" on a
/// job that already has a draft asks first: his mailbox job ended up with the
/// same $227 invoice twice, made 15 seconds apart, and two other jobs the same.
class _MoneyActions extends ConsumerWidget {
  const _MoneyActions({required this.job});
  final Job job;

  String get _newInvoicePath =>
      '/invoice/new?jobId=${job.id}'
      '${job.customerId != null ? '&customerId=${job.customerId}' : ''}';

  Future<void> _create(BuildContext context, Invoice? draft) async {
    if (draft == null) {
      unawaited(context.push(_newInvoicePath));
      return;
    }
    final l10n = context.l10n;
    final openDraft = await AppFormSheet.show<bool>(
      context,
      title: l10n.jobDraftInvoiceTitle,
      child: Builder(
        builder: (sheet) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BodyText.m(
              l10n.jobDraftInvoiceBody(Fmt.moneyCents(draft.totalCents / 100)),
              muted: true,
            ),
            const SizedBox(height: Sp.s20),
            FilledButton.icon(
              onPressed: () => Navigator.of(sheet).pop(true),
              icon: const Icon(AppIcons.receipt, size: 18),
              label: Text(l10n.jobDraftInvoiceOpen),
            ),
            const SizedBox(height: Sp.s10),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(sheet).pop(false),
              icon: const Icon(AppIcons.add, size: 18),
              label: Text(l10n.jobDraftInvoiceNew),
            ),
          ],
        ),
      ),
    );
    if (openDraft == null || !context.mounted) return;
    unawaited(
      context.push(openDraft ? '/invoice/${draft.id}' : _newInvoicePath),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final estimate = _newestFirst(
      ref.watch(estimatesByJobProvider(job.id)).value ?? const <Estimate>[],
      (e) => e.createdAt,
    ).firstOrNull;
    final invoices = _newestFirst(
      ref.watch(invoicesByJobProvider(job.id)).value ?? const <Invoice>[],
      (i) => i.createdAt,
    );
    final latest = invoices.firstOrNull;
    final draft = invoices
        .where((i) => i.status == InvoiceStatus.draft)
        .firstOrNull;
    // The same soft fill as "On my way": a step up from the outlined buttons,
    // a step down from "Mark done".
    final viewStyle = FilledButton.styleFrom(
      backgroundColor: context.portal.accentSoft,
      foregroundColor: context.portal.accentStrong,
      elevation: 0,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (estimate != null) ...[
          OutlinedButton.icon(
            onPressed: () => context.push('/estimate/${estimate.id}'),
            icon: const Icon(AppIcons.quote, size: 18),
            label: Text(l10n.jobViewEstimate),
          ),
          const SizedBox(height: Sp.s12),
        ],
        OutlinedButton.icon(
          onPressed: () => unawaited(_create(context, draft)),
          icon: const Icon(AppIcons.receipt, size: 18),
          label: Text(l10n.jobCreateInvoice),
        ),
        if (latest != null) ...[
          const SizedBox(height: Sp.s12),
          FilledButton.tonalIcon(
            onPressed: () => context.push('/invoice/${latest.id}'),
            style: viewStyle,
            icon: const Icon(AppIcons.receipt, size: 18),
            label: Text(l10n.jobViewInvoice),
          ),
        ],
      ],
    );
  }
}

/// Jason: from a job, one tap to the texts with its customer, bottom right
/// where the thumb already is.
class _TextsFab extends ConsumerWidget {
  const _TextsFab({required this.job});
  final Job job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customerId = job.customerId;
    final customer = customerId == null
        ? null
        : ref.watch(customerByIdProvider(customerId)).value;
    return AppFab(
      heroTag: 'fab_job_texts',
      icon: AppIcons.texts,
      tooltip: context.l10n.textsOpen,
      onPressed: () =>
          unawaited(openTexts(context, ref, customer: customer, job: job)),
    );
  }
}

/// One-tap "On my way" (the Uber move): opens SMS to the job's customer
/// prefilled with an ETA heads-up so the pro never types it on a ladder.
class _OnMyWayButton extends ConsumerWidget {
  const _OnMyWayButton({required this.job});
  final Job job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customer = ref.watch(customerByIdProvider(job.customerId!)).value;
    final phone = customer?.phone;
    if (phone == null || phone.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    // Secondary to "Mark done" (the primary solid CTA): an explicit accent-soft
    // fill so the two stacked buttons read as a clear hierarchy, not twins.
    final apptId = job.appointmentRemoteId;
    final canTrack = apptId != null && apptId.isNotEmpty;
    return FilledButton.tonalIcon(
      onPressed: () {
        unawaited(HapticFeedback.selectionClick());
        // Primary intent of "On my way" is to start live sharing — open the
        // tracking screen straight away (no SMS chooser hijacking the screen).
        // The pro can text the customer from there (the tracking screen exposes
        // contact actions); auto-SMS only when the job isn't trackable, so the
        // button still does something useful for non-appointment jobs.
        if (canTrack) {
          unawaited(context.push('/track/$apptId?role=pro'));
        } else {
          // Not trackable → send the ETA from the business line in-app (the pro
          // confirms in the composer) instead of leaving to the native SMS app.
          unawaited(
            NewSmsSheet.show(
              context,
              customer: customer,
              message: l10n.jobOnMyWayMessage(customer?.firstName ?? ''),
            ),
          );
        }
      },
      style: FilledButton.styleFrom(
        backgroundColor: context.portal.accentSoft,
        foregroundColor: context.portal.accentStrong,
        elevation: 0,
      ),
      icon: const Icon(AppIcons.mapPin, size: 18),
      label: Text(l10n.jobOnMyWay),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Sp.s6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: context.portal.accent),
        const SizedBox(width: Sp.s12),
        Expanded(child: BodyText.m(value)),
      ],
    ),
  );
}
