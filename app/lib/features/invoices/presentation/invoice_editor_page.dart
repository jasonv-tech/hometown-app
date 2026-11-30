import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/features/estimates/data/estimate_price.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/forms/fields/app_money_field.dart';
import 'package:hometown_workforce/core/forms/fields/app_search_picker.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/app_text_field.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/features/customers/data/customers_repository.dart';
import 'package:hometown_workforce/features/customers/presentation/new_customer_sheet.dart';
import 'package:hometown_workforce/features/estimates/data/estimates_repository.dart';
import 'package:hometown_workforce/features/invoices/data/invoices_repository.dart';
import 'package:hometown_workforce/features/invoices/domain/invoice_draft.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';

/// A full professional invoice composer: bill-to customer (existing or new),
/// line items (services + products with qty × unit price), live subtotal /
/// discount / tax / total, notes, due date, and import-from-estimate.
class InvoiceEditorPage extends ConsumerStatefulWidget {
  const InvoiceEditorPage({
    super.key,
    this.existing,
    this.jobId,
    this.customerId,
  });

  final Invoice? existing;
  final int? jobId;
  final int? customerId;

  @override
  ConsumerState<InvoiceEditorPage> createState() => _InvoiceEditorPageState();
}

class _InvoiceEditorPageState extends ConsumerState<InvoiceEditorPage> {
  late final InvoiceDraft _draft;
  final _notes = TextEditingController();
  final _discount = TextEditingController();
  final _taxRate = TextEditingController();
  bool _saving = false;

  /// Lines this screen filled in by itself, as it filled them. An estimate
  /// imported afterwards replaces the ones nobody touched: added to them, the
  /// job's own line and the estimate's both went on the bill.
  final Map<InvoiceLine, (String, double, double)> _filledIn = {};

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _draft = InvoiceDraft(
      customerId: e?.customerId ?? widget.customerId,
      jobId: e?.jobId ?? widget.jobId,
      lines: e != null ? InvoiceDraft.parseItems(e.itemsJson) : null,
      taxRate: e?.taxRate ?? 0,
      discountCents: e?.discountCents ?? 0,
      notes: e?.notes,
      dueAt: e?.dueAt,
    );
    if (_draft.lines.isEmpty) {
      _draft.lines.add(InvoiceLine(description: ''));
    }
    _notes.text = _draft.notes ?? '';
    if (_draft.discountCents > 0) {
      _discount.text = (_draft.discountCents / 100).toStringAsFixed(2);
    }
    if (_draft.taxRate > 0) {
      _taxRate.text = (_draft.taxRate * 100).toStringAsFixed(2);
    }
    // A new invoice from a job starts from that job, not a blank form.
    final jobId = widget.jobId;
    if (e == null && jobId != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(_startFromJob(jobId)),
      );
    }
  }

  /// Fill a blank invoice from the job it was opened on: the job's estimate
  /// when it has one, the job itself otherwise.
  ///
  /// Jason, 26-sep: "After auto filling the job card from a text works great.
  /// But when I try to turn that into an invoice its blank. Even when I click
  /// the import from estimate. It seems like it should auto fill all the main
  /// data." The editor was handed the job's id and never read the job.
  Future<void> _startFromJob(int jobId) async {
    final job = await ref.read(jobsRepositoryProvider).watchById(jobId).first;
    final estimates = await ref
        .read(estimatesRepositoryProvider)
        .watchAll()
        .first;
    if (!mounted || job == null) return;
    // Whatever they already typed stays theirs.
    if (_draft.lines.any(
      (l) => l.description.trim().isNotEmpty || l.unitPriceCents > 0,
    )) {
      return;
    }
    final own = estimates.where((e) => e.jobId == jobId).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final lines = own.isNotEmpty
        ? _linesFromEstimate(own.first)
        : _linesFromJob(job);
    setState(() {
      _draft.customerId ??= job.customerId;
      _draft.lines
        ..clear()
        ..addAll(lines);
      _filledIn
        ..clear()
        ..addAll({
          for (final l in lines)
            l: (l.description, l.unitPriceCents, l.quantity),
        });
    });
  }

  /// The same two lines the estimate PDF shows: the work, and the materials
  /// with their markup folded in. Nothing when the estimate has no breakdown
  /// but a price: then one line at that price.
  List<InvoiceLine> _linesFromEstimate(Estimate e) {
    final materials = e.materialsTotal * (1 + e.markupPct);
    if (e.laborTotal <= 0 && materials <= 0) {
      return [
        InvoiceLine(
          description: e.serviceTitle,
          unitPriceCents: ((e.priceMax ?? e.priceMin ?? 0) * 100)
              .roundToDouble(),
        ),
      ];
    }
    return [
      InvoiceLine(
        description: e.serviceTitle,
        unitPriceCents: (e.laborTotal * 100).roundToDouble(),
      ),
      if (materials > 0)
        InvoiceLine(
          description: context.l10n.estimatePdfMaterials,
          unitPriceCents: (materials * 100).roundToDouble(),
          kind: InvoiceLineKind.product,
        ),
    ];
  }

  /// A job with no estimate: its title at its quoted price. A range is billed
  /// at its top, the figure the app already counts the job as worth; the
  /// line stays editable for what the work actually came to.
  List<InvoiceLine> _linesFromJob(Job job) {
    final labor = job.laborTotal ?? 0;
    final materials = (job.materialsTotal ?? 0) * (1 + job.materialsMarkupPct);
    if (labor > 0) {
      return [
        InvoiceLine(
          description: job.serviceTitle,
          unitPriceCents: (labor * 100).roundToDouble(),
        ),
        if (materials > 0)
          InvoiceLine(
            description: context.l10n.estimatePdfMaterials,
            unitPriceCents: (materials * 100).roundToDouble(),
            kind: InvoiceLineKind.product,
          ),
      ];
    }
    return [
      InvoiceLine(
        description: job.serviceTitle,
        unitPriceCents: ((job.priceMax ?? job.priceMin ?? 0) * 100)
            .roundToDouble(),
      ),
    ];
  }

  @override
  void dispose() {
    _notes.dispose();
    _discount.dispose();
    _taxRate.dispose();
    super.dispose();
  }

  void _recompute() => setState(() {
    _draft.discountCents = AppMoneyField.valueOf(_discount.text) * 100;
    _draft.taxRate = (double.tryParse(_taxRate.text) ?? 0) / 100;
    _draft.notes = _notes.text.trim().isEmpty ? null : _notes.text.trim();
  });

  Future<void> _addCustomer(String query) async {
    final id = await NewCustomerSheet.show(context, initialName: query);
    if (!mounted || id == null) return;
    setState(() => _draft.customerId = id);
  }

  Future<void> _importEstimate() async {
    // Read the store, not the provider: nothing on this screen watches
    // allEstimatesProvider, so reading it here always found it still loading
    // and said there were no estimates, with estimates on the phone.
    final all = await ref.read(estimatesRepositoryProvider).watchAll().first;
    if (!mounted) return;
    // This job's estimates first, then this customer's, then the rest.
    int rank(Estimate e) => e.jobId != null && e.jobId == _draft.jobId
        ? 0
        : (e.customerId != null && e.customerId == _draft.customerId ? 1 : 2);
    final estimates = [...all]
      ..sort((a, b) {
        final byRank = rank(a).compareTo(rank(b));
        return byRank != 0 ? byRank : b.updatedAt.compareTo(a.updatedAt);
      });
    if (estimates.isEmpty) {
      AppSnackBar.show(context, context.l10n.invoiceNoEstimates);
      return;
    }
    final picked = await showModalBottomSheet<Estimate>(
      context: context,
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Rd.xl)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(Sp.s16),
              child: TitleText.m(context.l10n.invoiceImportEstimateTitle),
            ),
            for (final est in estimates)
              ListTile(
                title: Text(est.serviceTitle),
                subtitle: Text(
                  est.priceLabel ??
                      Fmt.money(est.laborTotal + est.materialsTotal),
                ),
                onTap: () => Navigator.of(context).pop(est),
              ),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      final untouched = {
        for (final e in _filledIn.entries)
          if (e.key.description == e.value.$1 &&
              e.key.unitPriceCents == e.value.$2 &&
              e.key.quantity == e.value.$3)
            e.key,
      };
      final imported = _linesFromEstimate(picked);
      _draft.lines
        ..removeWhere(
          (l) =>
              (l.description.trim().isEmpty && l.unitPriceCents == 0) ||
              untouched.contains(l),
        )
        ..addAll(imported);
      // Only what the screen filled in from the job is replaced. Imported
      // lines are the pro's choice: a second estimate (a change order) is
      // added to the first, as Import always did.
      _filledIn.clear();
      _draft.customerId ??= picked.customerId;
    });
  }

  Future<void> _save() async {
    _recompute();
    // Strip blank lines before validating/saving.
    _draft.lines.removeWhere((l) => l.description.trim().isEmpty);
    if (!_draft.isValid || _saving) {
      AppSnackBar.show(context, context.l10n.invoiceNoLines, isError: true);
      if (_draft.lines.isEmpty) {
        setState(() => _draft.lines.add(InvoiceLine(description: '')));
      }
      return;
    }
    setState(() => _saving = true);
    final repo = ref.read(invoicesRepositoryProvider);
    final args = (
      totalCents: _draft.totalCents.roundToDouble(),
      jobId: _draft.jobId,
      customerId: _draft.customerId,
      items: _draft.itemsPayload,
      taxRate: _draft.taxRate,
      discountCents: _draft.discountCents,
      notes: _draft.notes,
      dueAt: _draft.dueAt,
    );
    final result = widget.existing == null
        ? await repo.create(
            totalCents: args.totalCents,
            jobId: args.jobId,
            customerId: args.customerId,
            items: args.items,
            taxRate: args.taxRate,
            discountCents: args.discountCents,
            notes: args.notes,
            dueAt: args.dueAt,
          )
        : await repo.updateInvoice(
            widget.existing!,
            totalCents: args.totalCents,
            jobId: args.jobId,
            customerId: args.customerId,
            items: args.items,
            taxRate: args.taxRate,
            discountCents: args.discountCents,
            notes: args.notes,
            dueAt: args.dueAt,
          );
    if (!mounted) return;
    setState(() => _saving = false);
    if (!result.isSuccess) {
      AppSnackBar.show(context, context.l10n.errorGeneric, isError: true);
      return;
    }
    AppSnackBar.success(context, context.l10n.invoiceSaved);
    // A new invoice opens where it can be seen, sent and shared. Saving used
    // to drop the pro back where they started, and the invoice had to be
    // found again through Home and Invoices: Jason's contractors asked how to
    // view one, and he made the same one twice (8-oct). Back from it goes
    // where the pro came from, not back into this form.
    if (result case Success(value: final int id) when widget.existing == null) {
      context.pushReplacement('/invoice/$id');
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final customers =
        ref.watch(allCustomersProvider).value ?? const <Customer>[];
    final selected = _draft.customerId == null
        ? null
        : customers.where((c) => c.id == _draft.customerId).firstOrNull;

    return AppPageScaffold(
      title: widget.existing == null ? l10n.invoiceNew : l10n.invoiceEditTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // --- Bill to ---
          LabelText.s(l10n.invoiceBillTo, uppercase: true),
          const SizedBox(height: Sp.s6),
          AppSearchPicker<Customer>(
            label: l10n.invoicePickCustomer,
            hint: l10n.invoiceNoCustomer,
            items: customers,
            value: selected,
            labelOf: (c) => [
              c.firstName,
              c.lastName,
            ].whereType<String>().where((s) => s.isNotEmpty).join(' '),
            subtitleOf: (c) => c.phone ?? c.email ?? '',
            leadingIcon: AppIcons.user,
            onSelected: (c) => setState(() => _draft.customerId = c.id),
            onCreateNew: _addCustomer,
            createNewLabelBuilder: (q) => q.isEmpty
                ? l10n.invoiceAddCustomerNew
                : l10n.invoiceAddCustomer(q),
          ),
          const SizedBox(height: Sp.s20),

          // --- Line items ---
          Row(
            children: [
              Expanded(
                child: LabelText.s(l10n.invoiceLineItems, uppercase: true),
              ),
              TextButton.icon(
                icon: const Icon(AppIcons.quote, size: 16),
                label: Text(l10n.invoiceImportEstimate),
                onPressed: () => unawaited(_importEstimate()),
              ),
            ],
          ),
          const SizedBox(height: Sp.s6),
          for (var i = 0; i < _draft.lines.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: Sp.s10),
              child: _LineRow(
                // The line itself, not its slot: a line filled in from the
                // job replaces the blank one in the same slot, and a slot key
                // kept the blank row's empty fields on screen.
                key: ObjectKey(_draft.lines[i]),
                line: _draft.lines[i],
                onChanged: _recompute,
                onRemove: _draft.lines.length > 1
                    ? () => setState(() => _draft.lines.removeAt(i))
                    : null,
              ),
            ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(AppIcons.add, size: 16),
                  label: Text(l10n.invoiceAddService),
                  onPressed: () => setState(
                    () => _draft.lines.add(InvoiceLine(description: '')),
                  ),
                ),
              ),
              const SizedBox(width: Sp.s10),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(AppIcons.add, size: 16),
                  label: Text(l10n.invoiceAddProduct),
                  onPressed: () => setState(
                    () => _draft.lines.add(
                      InvoiceLine(
                        description: '',
                        kind: InvoiceLineKind.product,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Sp.s20),

          // --- Totals ---
          SectionCard(
            child: Column(
              children: [
                _TotalRow(
                  label: l10n.invoiceSubtotal,
                  value: _draft.subtotalCents,
                ),
                const SizedBox(height: Sp.s10),
                Row(
                  children: [
                    Expanded(
                      child: AppMoneyField(
                        label: l10n.invoiceDiscount,
                        controller: _discount,
                        onChanged: (_) => _recompute(),
                      ),
                    ),
                    const SizedBox(width: Sp.s12),
                    Expanded(
                      child: AppTextField(
                        label: l10n.invoiceTaxRate,
                        controller: _taxRate,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
                        ],
                        onChanged: (_) => _recompute(),
                      ),
                    ),
                  ],
                ),
                if (_draft.taxCents > 0) ...[
                  const SizedBox(height: Sp.s10),
                  _TotalRow(label: l10n.invoiceTax, value: _draft.taxCents),
                ],
                const Divider(height: Sp.s24),
                _TotalRow(
                  label: l10n.invoiceGrandTotal,
                  value: _draft.totalCents,
                  emphasize: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: Sp.s20),

          // --- Due date + notes ---
          _DueDateRow(
            dueAt: _draft.dueAt,
            onPick: (d) => setState(() => _draft.dueAt = d),
          ),
          const SizedBox(height: Sp.s14),
          AppTextField(
            label: l10n.invoiceNotes,
            controller: _notes,
            hint: l10n.invoiceNotesHint,
            maxLines: 3,
            onChanged: (_) => _recompute(),
          ),
          const SizedBox(height: Sp.s24),
          FilledButton(
            onPressed: _saving ? null : () => unawaited(_save()),
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.invoiceSaved.isEmpty ? '' : l10n.commonSave),
          ),
        ],
      ),
    );
  }
}

class _LineRow extends StatefulWidget {
  const _LineRow({
    required this.line,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });
  final InvoiceLine line;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  @override
  State<_LineRow> createState() => _LineRowState();
}

class _LineRowState extends State<_LineRow> {
  late final TextEditingController _desc = TextEditingController(
    text: widget.line.description,
  );
  late final TextEditingController _qty = TextEditingController(
    text: widget.line.quantity == 1 ? '' : _trimNum(widget.line.quantity),
  );
  late final TextEditingController _price = TextEditingController(
    text: widget.line.unitPriceCents > 0
        ? (widget.line.unitPriceCents / 100).toStringAsFixed(2)
        : '',
  );

  static String _trimNum(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    _desc.dispose();
    _qty.dispose();
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SectionCard(
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                widget.line.kind == InvoiceLineKind.product
                    ? AppIcons.matGeneric
                    : AppIcons.job,
                size: 16,
                color: context.portal.accent,
              ),
              const SizedBox(width: Sp.s8),
              Expanded(
                child: AppTextField(
                  label: l10n.invoiceLineDesc,
                  controller: _desc,
                  onChanged: (v) {
                    widget.line.description = v;
                    widget.onChanged();
                  },
                ),
              ),
              if (widget.onRemove != null)
                IconButton(
                  icon: const Icon(AppIcons.close, size: 18),
                  onPressed: widget.onRemove,
                ),
            ],
          ),
          const SizedBox(height: Sp.s10),
          Row(
            children: [
              SizedBox(
                width: 72,
                child: AppTextField(
                  label: l10n.invoiceLineQty,
                  controller: _qty,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
                  ],
                  onChanged: (v) {
                    widget.line.quantity = double.tryParse(v) ?? 1;
                    widget.onChanged();
                  },
                ),
              ),
              const SizedBox(width: Sp.s10),
              Expanded(
                child: AppMoneyField(
                  label: l10n.invoiceLineUnitPrice,
                  controller: _price,
                  onChanged: (v) {
                    widget.line.unitPriceCents = AppMoneyField.valueOf(v) * 100;
                    widget.onChanged();
                  },
                ),
              ),
              const SizedBox(width: Sp.s10),
              SizedBox(
                width: 84,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    LabelText.s(l10n.invoiceTotal, uppercase: true),
                    const SizedBox(height: Sp.s4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: TitleText.s(
                        Fmt.moneyCents(widget.line.totalCents / 100),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });
  final String label;
  final double value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: emphasize
              ? TitleText.m(label)
              : BodyText.m(label, muted: true),
        ),
        const SizedBox(width: Sp.s8),
        if (emphasize)
          Flexible(
            child: TitleText.m(
              Fmt.moneyCents(value / 100),
              color: context.portal.accent,
              maxLines: 1,
            ),
          )
        else
          Flexible(
            child: BodyText.m(Fmt.moneyCents(value / 100), maxLines: 1),
          ),
      ],
    );
  }
}

class _DueDateRow extends StatelessWidget {
  const _DueDateRow({required this.dueAt, required this.onPick});
  final DateTime? dueAt;
  final ValueChanged<DateTime?> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SectionCard(
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: dueAt ?? now.add(const Duration(days: 14)),
          firstDate: now.subtract(const Duration(days: 1)),
          lastDate: now.add(const Duration(days: 365)),
        );
        if (picked != null) onPick(picked);
      },
      child: Row(
        children: [
          Icon(AppIcons.schedule, size: 18, color: context.portal.accent),
          const SizedBox(width: Sp.s12),
          Expanded(child: TitleText.s(l10n.invoiceDueDate)),
          BodyText.m(
            dueAt == null ? l10n.invoiceSetDueDate : Fmt.dayMonth(dueAt!),
            muted: dueAt == null,
          ),
        ],
      ),
    );
  }
}
