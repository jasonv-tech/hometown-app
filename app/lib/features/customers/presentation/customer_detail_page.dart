import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/features/estimates/data/estimate_price.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/maps/map_preview.dart';
import 'package:hometown_workforce/core/utils/contact_actions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/avatar_tile.dart';
import 'package:hometown_workforce/core/widgets/collapsible_section.dart';
import 'package:hometown_workforce/core/widgets/confirm_dialog.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/core/widgets/staggered_entrance.dart';
import 'package:hometown_workforce/features/customers/data/customers_repository.dart';
import 'package:hometown_workforce/features/customers/presentation/new_customer_sheet.dart';
import 'package:hometown_workforce/features/estimates/data/estimates_repository.dart';
import 'package:hometown_workforce/features/invoices/data/invoices_repository.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';
import 'package:hometown_workforce/features/jobs/presentation/job_status_pill.dart';
import 'package:hometown_workforce/features/messenger/presentation/open_texts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Full detail for a customer: contact info (tap to call), notes, linked jobs.
class CustomerDetailPage extends ConsumerWidget {
  const CustomerDetailPage({required this.id, super.key});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customer = ref.watch(customerByIdProvider(id));
    return AppPageScaffold(
      title: context.l10n.customersTitle,
      actions: [
        customer.maybeWhen(
          data: (c) => c == null
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: context.l10n.customerDelete,
                  icon: const Icon(AppIcons.delete),
                  onPressed: () => unawaited(_confirmDelete(context, ref, c)),
                ),
          orElse: () => const SizedBox.shrink(),
        ),
      ],
      body: customer.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => EmptyStateView(
          icon: AppIcons.user,
          title: context.l10n.customerNotFound,
        ),
        data: (row) => row == null
            ? EmptyStateView(
                icon: AppIcons.user,
                title: context.l10n.customerNotFound,
              )
            : _Body(customer: row),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Customer customer,
  ) async {
    final l10n = context.l10n;
    final ok = await ConfirmDialog.show(
      context,
      title: l10n.customerDeleteConfirmTitle,
      message: l10n.customerDeleteConfirmBody,
      confirmLabel: l10n.commonDelete,
      destructive: true,
    );
    if (ok != true || !context.mounted) return;

    final result = await ref.read(customersRepositoryProvider).delete(customer);
    if (!context.mounted) return;
    switch (result) {
      case Success():
        AppSnackBar.success(context, l10n.customerDeleted);
        if (context.canPop()) context.pop();
      case Fail(:final failure):
        AppSnackBar.show(context, failure.localized(l10n), isError: true);
    }
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.customer});
  final Customer customer;


  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final name = [
      customer.firstName,
      customer.lastName,
    ].whereType<String>().join(' ');
    final jobs = ref.watch(jobsByCustomerProvider(customer.id));

    return StaggeredEntrance(
      children: [
        Row(
          children: [
            AvatarTile(label: name, size: 56),
            const SizedBox(width: Sp.s14),
            Expanded(child: TitleText.l(name)),
          ],
        ),
        const SizedBox(height: Sp.s16),
        // D6: lifetime value + job counts, computed from linked jobs.
        jobs.maybeWhen(
          data: (rows) => rows.isEmpty
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(bottom: Sp.s12),
                  child: _ValueHeader(jobs: rows),
                ),
          orElse: () => const SizedBox.shrink(),
        ),
        // D7: one-tap contact bar.
        _QuickActionBar(customer: customer),
        const SizedBox(height: Sp.s12),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (customer.phone != null)
                _ContactRow(
                  icon: PhosphorIconsRegular.phone,
                  value: Fmt.phone(customer.phone!),
                  onTap: () => unawaited(ContactActions.call(customer.phone!)),
                  trailing: IconButton(
                    icon: const Icon(AppIcons.messages, size: 20),
                    tooltip: l10n.customerText,
                    // Text from the business line, in-app — not the native SMS
                    // app — so the conversation stays in one place and logged.
                    onPressed: () =>
                        unawaited(openTexts(context, ref, customer: customer)),
                  ),
                ),
              if (customer.email != null)
                _ContactRow(
                  icon: PhosphorIconsRegular.envelopeSimple,
                  value: customer.email!,
                  onTap: () => unawaited(ContactActions.email(customer.email!)),
                ),
              if (customer.address != null)
                _ContactRow(
                  icon: AppIcons.mapPin,
                  value: customer.address!,
                  onTap: () =>
                      unawaited(ContactActions.map(customer.address!)),
                ),
            ],
          ),
        ),
        if (customer.address != null && customer.address!.isNotEmpty) ...[
          const SizedBox(height: Sp.s12),
          MapPreview(address: customer.address, height: 150),
        ],
        if (customer.notes != null && customer.notes!.isNotEmpty) ...[
          const SizedBox(height: Sp.s12),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LabelText.s(l10n.customerNotes, uppercase: true),
                const SizedBox(height: Sp.s6),
                BodyText.m(customer.notes!),
              ],
            ),
          ),
        ],
        const SizedBox(height: Sp.s16),
        // C10: linked jobs in a collapsible group with a live count.
        jobs.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
          data: (rows) => rows.isEmpty
              ? Padding(
                  padding: const EdgeInsets.only(left: Sp.s2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LabelText.s(l10n.customerLinkedJobs, uppercase: true),
                      const SizedBox(height: Sp.s8),
                      BodyText.s(l10n.jobsEmpty, muted: true),
                    ],
                  ),
                )
              : CollapsibleSection(
                  title: l10n.customerLinkedJobs,
                  trailing: _CountChip(rows.length),
                  children: [for (final j in rows) _jobTile(j)],
                ),
        ),
        // Quotes + invoices for this customer, so the profile is a full history
        // (not just jobs) — one tap to any quote or bill.
        _CustomerQuotes(customerId: customer.id),
        _CustomerInvoices(customerId: customer.id),
        const SizedBox(height: Sp.s24),
        OutlinedButton.icon(
          onPressed: () => NewCustomerSheet.show(context, existing: customer),
          icon: const Icon(AppIcons.user, size: 18),
          label: Text(l10n.customerEdit),
        ),
      ],
    );
  }

  Widget _jobTile(Job job) => Padding(
    padding: const EdgeInsets.only(bottom: Sp.s8),
    child: Builder(
      builder: (context) => SectionCard(
        onTap: () => context.push('/job/${job.id}'),
        child: Row(
          children: [
            Expanded(child: TitleText.s(job.serviceTitle, maxLines: 2)),
            const SizedBox(width: Sp.s8),
            JobStatusPill(job.status),
          ],
        ),
      ),
    ),
  );
}

/// Quotes sent to this customer, collapsible. Hidden when there are none.
class _CustomerQuotes extends ConsumerWidget {
  const _CustomerQuotes({required this.customerId});
  final int customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows =
        ref.watch(estimatesByCustomerProvider(customerId)).value ?? const [];
    if (rows.isEmpty) return const SizedBox.shrink();
    return CollapsibleSection(
      title: context.l10n.estimatesTitle,
      trailing: _CountChip(rows.length),
      children: [
        for (final e in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: Sp.s8),
            child: SectionCard(
              onTap: () => context.push('/estimate/${e.id}'),
              child: Row(
                children: [
                  Icon(AppIcons.quote, size: 18, color: context.portal.accent),
                  const SizedBox(width: Sp.s12),
                  Expanded(child: TitleText.s(e.serviceTitle, maxLines: 1)),
                  const SizedBox(width: Sp.s8),
                  LabelText.s(e.priceLabel ?? '',
                      color: context.colors.onSurfaceVariant, maxLines: 1),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Invoices billed to this customer (payment history), collapsible.
class _CustomerInvoices extends ConsumerWidget {
  const _CustomerInvoices({required this.customerId});
  final int customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows =
        ref.watch(invoicesByCustomerProvider(customerId)).value ?? const [];
    if (rows.isEmpty) return const SizedBox.shrink();
    return CollapsibleSection(
      title: context.l10n.invoicesTitle,
      trailing: _CountChip(rows.length),
      children: [
        for (final i in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: Sp.s8),
            child: SectionCard(
              onTap: () => context.push('/invoice/${i.id}'),
              child: Row(
                children: [
                  Icon(AppIcons.receipt, size: 18, color: context.portal.accent),
                  const SizedBox(width: Sp.s12),
                  Expanded(
                    child: TitleText.s(Fmt.moneyCents(i.totalCents / 100),
                        maxLines: 1),
                  ),
                  const SizedBox(width: Sp.s8),
                  LabelText.s(i.status.name,
                      color: context.colors.onSurfaceVariant, maxLines: 1),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// D6: a customer's lifetime value (sum of the upper estimate across linked
/// jobs) plus completed/active counts — the at-a-glance worth of the account.
class _ValueHeader extends StatelessWidget {
  const _ValueHeader({required this.jobs});
  final List<Job> jobs;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = jobs.fold<double>(
      0,
      (sum, j) => sum + (j.priceMax ?? j.priceMin ?? 0),
    );
    final completed =
        jobs.where((j) => j.status == JobStatus.completed).length;
    final active = jobs.length - completed;
    return SectionCard(
      tonal: true,
      child: Row(
        children: [
          Expanded(
            child: _Stat(
              label: l10n.customerLifetimeValue,
              value: Fmt.money(value),
              emphasize: true,
            ),
          ),
          _StatDivider(),
          Expanded(
            child: _Stat(
              label: l10n.customerCompletedJobs,
              value: '$completed',
            ),
          ),
          _StatDivider(),
          Expanded(
            child: _Stat(label: l10n.customerActiveJobs, value: '$active'),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    this.emphasize = false,
  });
  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TitleText.m(
          value,
          color: emphasize ? context.portal.accentStrong : null,
        ),
        const SizedBox(height: Sp.s2),
        LabelText.s(label, uppercase: true),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    width: 1,
    height: 30,
    margin: const EdgeInsets.symmetric(horizontal: Sp.s10),
    color: context.colors.onSurface.withValues(alpha: 0.08),
  );
}

/// D7: a one-tap action bar — call, text, map, new job — so the contractor
/// acts on a customer without hunting through the contact card.
class _QuickActionBar extends ConsumerWidget {
  const _QuickActionBar({required this.customer});
  final Customer customer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final phone = customer.phone;
    final address = customer.address;
    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            icon: PhosphorIconsRegular.phone,
            label: l10n.customerCall,
            onTap: phone == null
                ? null
                : () => unawaited(ContactActions.call(phone)),
          ),
        ),
        const SizedBox(width: Sp.s8),
        Expanded(
          child: _ActionButton(
            icon: AppIcons.messages,
            label: l10n.customerText,
            onTap: phone == null
                ? null
                : () => unawaited(openTexts(context, ref, customer: customer)),
          ),
        ),
        const SizedBox(width: Sp.s8),
        Expanded(
          child: _ActionButton(
            icon: AppIcons.mapPin,
            label: l10n.customerMapAction,
            onTap: address == null
                ? null
                : () => unawaited(ContactActions.map(address)),
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final color =
        enabled ? context.portal.accent : context.colors.onSurface.withValues(
              alpha: 0.3,
            );
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Rd.medium),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: Sp.s12),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(Rd.medium),
          border: Border.all(color: context.colors.outline),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: Sp.s6),
            LabelText.s(label, color: color),
          ],
        ),
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip(this.count);
  final int count;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: Sp.s8, vertical: 2),
    decoration: BoxDecoration(
      color: context.portal.accentSoft,
      borderRadius: BorderRadius.circular(Rd.pill),
    ),
    child: LabelText.s('$count', color: context.portal.accentStrong),
  );
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.value,
    this.onTap,
    this.trailing,
  });
  final IconData icon;
  final String value;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: Sp.s8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: context.portal.accent),
          const SizedBox(width: Sp.s12),
          Expanded(child: BodyText.m(value)),
          ?trailing,
          if (onTap != null)
            Icon(
              AppIcons.chevronRight,
              size: 16,
              color: context.colors.onSurface.withValues(alpha: 0.4),
            ),
        ],
      ),
    ),
  );
}
