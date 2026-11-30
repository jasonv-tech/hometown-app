import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/services/review_prompt.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/features/auth/data/auth_controller.dart';
import 'package:hometown_workforce/features/auth/domain/auth_user.dart';
import 'package:hometown_workforce/features/customers/data/customers_repository.dart';
import 'package:hometown_workforce/features/estimates/data/estimates_repository.dart';
import 'package:hometown_workforce/features/invoices/data/invoice_pdf_service.dart';
import 'package:hometown_workforce/features/invoices/data/invoices_repository.dart';
import 'package:hometown_workforce/features/invoices/domain/invoice_draft.dart';
import 'package:hometown_workforce/features/invoices/domain/invoice_number.dart';
import 'package:hometown_workforce/features/invoices/presentation/invoice_status_pill.dart';
import 'package:hometown_workforce/features/jobs/data/job_task.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';
import 'package:printing/printing.dart';

/// Invoice detail: amount, status, send / mark-paid / view-PDF.
class InvoiceDetailPage extends ConsumerWidget {
  const InvoiceDetailPage({required this.id, super.key});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoice = ref.watch(invoiceByIdProvider(id));
    final row = invoice.value;
    return AppPageScaffold(
      title: context.l10n.invoicesTitle,
      actions: row != null && row.status != InvoiceStatus.paid
          ? [
              IconButton(
                icon: const Icon(AppIcons.edit),
                tooltip: context.l10n.commonEdit,
                onPressed: () => context.push('/invoice/${row.id}/edit'),
              ),
            ]
          : null,
      body: invoice.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => EmptyStateView(
          icon: AppIcons.receipt,
          title: context.l10n.invoiceNotFound,
        ),
        data: (row) => row == null
            ? EmptyStateView(
                icon: AppIcons.receipt,
                title: context.l10n.invoiceNotFound,
              )
            : _Body(invoice: row),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.invoice});
  final Invoice invoice;

  /// Build the print-quality PDF bytes for this invoice, pulling the
  /// contractor's logo (avatar) when available.
  Future<Uint8List> _buildPdf(
    AppLocalizations l10n,
    AuthUser? me,
    Customer? customer,
    Job? job,
    String? scope,
  ) async {
    final logo = await InvoicePdfService.fetchLogo(me?.avatarUrl);
    return const InvoicePdfService().build(
      l10n: l10n,
      invoice: invoice,
      business: InvoiceBusiness.fromUser(me, logoBytes: logo),
      customer: customer,
      jobTitle: job?.serviceTitle,
      scope: scope,
    );
  }

  /// What was done, as the customer may read it: the job's description, its
  /// estimate's scope, or its punch list. Never the job's notes, which are the
  /// pro's own (a gate code, a word about the customer) and would go out on a
  /// PDF the customer gets.
  static String? _scopeOf(Job? job, List<Estimate> estimates) {
    final written = [
      job?.serviceDescription,
      for (final e in estimates) e.serviceDescription,
    ].whereType<String>().map((t) => t.trim()).where((t) => t.isNotEmpty);
    if (written.isNotEmpty) return written.first;
    final tasks = decodeTasks(
      job?.tasksJson,
    ).map((t) => t.title.trim()).where((t) => t.isNotEmpty).toList();
    return tasks.isEmpty ? null : tasks.map((t) => '• $t').join('\n');
  }

  String get _pdfFilename =>
      'invoice-${invoice.id.toString().padLeft(4, '0')}.pdf';

  /// Open the system print / preview sheet (also offers "save to Files").
  Future<void> _previewPdf(
    BuildContext context,
    AuthUser? me,
    Customer? customer,
    Job? job,
    String? scope,
  ) async {
    final l10n = context.l10n;
    await Printing.layoutPdf(
      onLayout: (_) => _buildPdf(l10n, me, customer, job, scope),
      name: _pdfFilename,
    );
  }

  /// Share the PDF (email, messaging, AirDrop, etc.).
  Future<void> _sharePdf(
    BuildContext context,
    AuthUser? me,
    Customer? customer,
    Job? job,
    String? scope,
  ) async {
    final bytes = await _buildPdf(context.l10n, me, customer, job, scope);
    await Printing.sharePdf(bytes: bytes, filename: _pdfFilename);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final repo = ref.read(invoicesRepositoryProvider);
    final me = ref.watch(authProvider);
    final customer = invoice.customerId == null
        ? null
        : ref.watch(customerByIdProvider(invoice.customerId!)).value;
    final job = invoice.jobId == null
        ? null
        : ref.watch(jobByIdProvider(invoice.jobId!)).value;
    final scope = _scopeOf(
      job,
      invoice.jobId == null
          ? const <Estimate>[]
          : ref.watch(estimatesByJobProvider(invoice.jobId!)).value ??
                const <Estimate>[],
    );
    final amount = Fmt.moneyCents(invoice.totalCents / 100);
    final customerName = customer == null
        ? null
        : [customer.firstName, customer.lastName].whereType<String>().join(' ');
    final lines = InvoiceDraft.parseItems(invoice.itemsJson);
    final subtotal = lines.fold<double>(0, (s, l) => s + l.totalCents);
    final taxCents =
        (subtotal - invoice.discountCents).clamp(0, double.infinity) *
        invoice.taxRate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The invoice "paper" — reads like a document, not a settings list.
        SectionCard(
          padding: const EdgeInsets.all(Sp.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Masthead: INVOICE #0001 + status.
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LabelText.s(l10n.invoiceNumber, uppercase: true),
                        const SizedBox(height: Sp.s2),
                        TitleText.m(invoiceNumber(invoice)),
                      ],
                    ),
                  ),
                  InvoiceStatusPill(invoice.status),
                ],
              ),
              const SizedBox(height: Sp.s16),
              // From / Bill-to.
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _Party(
                      label: l10n.invoiceFrom,
                      name: me?.displayName.isNotEmpty ?? false
                          ? me!.displayName
                          : 'Hometown Workforce',
                      line: me?.phone != null
                          ? Fmt.phone(me!.phone!)
                          : me?.email,
                    ),
                  ),
                  const SizedBox(width: Sp.s12),
                  Expanded(
                    child: _Party(
                      label: l10n.invoiceBillTo,
                      name: customerName ?? l10n.invoiceNoCustomer,
                      line: customer?.phone != null
                          ? Fmt.phone(customer!.phone!)
                          : customer?.address,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Sp.s16),
              Divider(color: context.colors.onSurface.withValues(alpha: 0.08)),
              const SizedBox(height: Sp.s8),
              // Itemized lines (services + products), or a single fallback line
              // for legacy invoices that have only an amount.
              LabelText.s(l10n.invoiceLineItems, uppercase: true),
              const SizedBox(height: Sp.s8),
              if (lines.isEmpty)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: BodyText.m(
                        job?.serviceTitle ?? l10n.invoiceServiceRendered,
                      ),
                    ),
                    const SizedBox(width: Sp.s12),
                    Flexible(child: BodyText.m(amount, maxLines: 1)),
                  ],
                )
              else
                for (final line in lines) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: Sp.s8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          line.kind == InvoiceLineKind.product
                              ? AppIcons.matGeneric
                              : AppIcons.job,
                          size: 16,
                          color: context.portal.accent,
                        ),
                        const SizedBox(width: Sp.s8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              BodyText.m(line.description),
                              if (line.quantity != 1 || line.unitPriceCents > 0)
                                BodyText.s(
                                  '${_qtyLabel(line.quantity)} × '
                                  '${Fmt.moneyCents(line.unitPriceCents / 100)}',
                                  muted: true,
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: Sp.s12),
                        Flexible(
                          child: BodyText.m(
                            Fmt.moneyCents(line.totalCents / 100),
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              const SizedBox(height: Sp.s4),
              Divider(color: context.colors.onSurface.withValues(alpha: 0.08)),
              const SizedBox(height: Sp.s10),
              // Subtotal / discount / tax breakdown (only what applies).
              if (lines.isNotEmpty) ...[
                _AmountRow(
                  label: l10n.invoiceSubtotal,
                  value: subtotal,
                ),
                if (invoice.discountCents > 0)
                  _AmountRow(
                    label: l10n.invoiceDiscount,
                    value: -invoice.discountCents,
                  ),
                if (taxCents > 0)
                  _AmountRow(label: l10n.invoiceTax, value: taxCents),
                const SizedBox(height: Sp.s6),
              ],
              // Total — the headline figure.
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: LabelText.m(l10n.invoiceTotal, uppercase: true),
                  ),
                  const SizedBox(width: Sp.s8),
                  Flexible(
                    child: DisplayText.s(
                      amount,
                      color: context.portal.accentStrong,
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
              if (invoice.notes != null && invoice.notes!.isNotEmpty) ...[
                const SizedBox(height: Sp.s16),
                LabelText.s(l10n.invoiceNotes, uppercase: true),
                const SizedBox(height: Sp.s4),
                BodyText.m(invoice.notes!),
              ],
              const SizedBox(height: Sp.s16),
              // Dates footer.
              _DateRow(label: l10n.invoiceCreatedOn, date: invoice.createdAt),
              if (invoice.dueAt != null)
                _DateRow(label: l10n.invoiceDueDate, date: invoice.dueAt!),
              if (invoice.sentAt != null)
                _DateRow(label: l10n.invoiceSentOn, date: invoice.sentAt!),
              if (invoice.paidAt != null)
                _DateRow(label: l10n.invoicePaidOn, date: invoice.paidAt!),
            ],
          ),
        ),
        const SizedBox(height: Sp.s16),
        // Primary action follows the invoice state.
        if (invoice.status == InvoiceStatus.draft)
          FilledButton.icon(
            onPressed: () async {
              // Send = share the PDF with the client, then mark it sent.
              await _sharePdf(context, me, customer, job, scope);
              final r = await repo.send(invoice);
              if (context.mounted && r.isSuccess) {
                AppSnackBar.success(context, l10n.invoiceSent);
              }
            },
            icon: const Icon(AppIcons.share, size: 18),
            label: Text(l10n.invoiceSend),
          ),
        if (invoice.status == InvoiceStatus.sent)
          FilledButton.icon(
            onPressed: () async {
              final r = await repo.markPaid(invoice);
              if (context.mounted && r.isSuccess) {
                unawaited(HapticFeedback.heavyImpact());
                AppSnackBar.success(context, l10n.invoicePaid);
                unawaited(ReviewPrompt.maybeAsk());
              }
            },
            icon: const Icon(AppIcons.check, size: 18),
            label: Text(l10n.invoiceMarkPaid),
          ),
        const SizedBox(height: Sp.s10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => unawaited(
                  _previewPdf(context, me, customer, job, scope),
                ),
                icon: const Icon(AppIcons.receipt, size: 18),
                label: Text(l10n.invoiceViewPdf),
              ),
            ),
            const SizedBox(width: Sp.s12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => unawaited(
                  _sharePdf(context, me, customer, job, scope),
                ),
                icon: const Icon(AppIcons.share, size: 18),
                label: Text(l10n.commonShare),
              ),
            ),
          ],
        ),
        if (invoice.customerId != null) ...[
          const SizedBox(height: Sp.s12),
          _LinkedCustomer(customerId: invoice.customerId!),
        ],
        if (invoice.jobId != null) ...[
          const SizedBox(height: Sp.s12),
          SectionCard(
            onTap: () => unawaited(context.push('/job/${invoice.jobId}')),
            child: Row(
              children: [
                Icon(AppIcons.job, size: 20, color: context.portal.accent),
                const SizedBox(width: Sp.s12),
                Expanded(
                  child: TitleText.s(job?.serviceTitle ?? l10n.jobsTitle),
                ),
                Icon(
                  AppIcons.chevronRight,
                  size: 16,
                  color: context.colors.onSurface.withValues(alpha: 0.4),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  static String _qtyLabel(double q) =>
      q == q.roundToDouble() ? q.toInt().toString() : q.toString();
}

/// A From / Bill-to block on the invoice paper: caption, name, optional line.
class _Party extends StatelessWidget {
  const _Party({required this.label, required this.name, this.line});
  final String label;
  final String name;
  final String? line;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabelText.s(label, uppercase: true),
        const SizedBox(height: Sp.s4),
        TitleText.s(name, maxLines: 2),
        if (line != null && line!.isNotEmpty) ...[
          const SizedBox(height: Sp.s2),
          BodyText.s(line!, muted: true, maxLines: 2),
        ],
      ],
    );
  }
}

/// One line of the totals breakdown (subtotal / discount / tax). A negative
/// value renders as a discount (e.g. "-$20.00").
class _AmountRow extends StatelessWidget {
  const _AmountRow({required this.label, required this.value});
  final String label;
  final double value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Sp.s2),
    child: Row(
      children: [
        Expanded(child: BodyText.s(label, muted: true)),
        const SizedBox(width: Sp.s8),
        Flexible(
          child: BodyText.m(
            value < 0
                ? '-${Fmt.moneyCents(value.abs() / 100)}'
                : Fmt.moneyCents(value / 100),
            maxLines: 1,
          ),
        ),
      ],
    ),
  );
}

class _DateRow extends StatelessWidget {
  const _DateRow({required this.label, required this.date});
  final String label;
  final DateTime date;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Sp.s4),
    child: Row(
      children: [
        Expanded(child: BodyText.s(label, muted: true)),
        BodyText.m(Fmt.dayMonthTime(date)),
      ],
    ),
  );
}

class _LinkedCustomer extends ConsumerWidget {
  const _LinkedCustomer({required this.customerId});
  final int customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customer = ref.watch(customerByIdProvider(customerId)).value;
    if (customer == null) return const SizedBox.shrink();
    final name = [
      customer.firstName,
      customer.lastName,
    ].whereType<String>().join(' ');
    return SectionCard(
      onTap: () => unawaited(context.push('/customer/$customerId')),
      child: Row(
        children: [
          Icon(AppIcons.user, size: 20, color: context.portal.accent),
          const SizedBox(width: Sp.s12),
          Expanded(child: TitleText.s(name)),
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
