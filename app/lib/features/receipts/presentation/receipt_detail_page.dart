import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/confirm_dialog.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/photo_viewer.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/features/receipts/data/receipts_repository.dart';
import 'package:hometown_workforce/features/receipts/domain/expense_category.dart';
import 'package:hometown_workforce/features/receipts/presentation/widgets/receipt_photo.dart';

/// A single receipt: the photo up top (tap to zoom), then vendor, total,
/// category, captured date, any line items, notes, and the linked job.
class ReceiptDetailPage extends ConsumerWidget {
  const ReceiptDetailPage({required this.id, super.key});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final receipt = ref.watch(receiptByIdProvider(id));
    final row = receipt.value;
    return AppPageScaffold(
      title: l10n.receiptDetailTitle,
      actions: row == null
          ? null
          : [
              IconButton(
                icon: const Icon(AppIcons.edit),
                tooltip: l10n.receiptEdit,
                onPressed: () => unawaited(_EditReceiptSheet.show(context, ref, row)),
              ),
              IconButton(
                icon: const Icon(AppIcons.delete),
                tooltip: l10n.invoiceActionDelete,
                onPressed: () => unawaited(_confirmDelete(context, ref, row)),
              ),
            ],
      body: receipt.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            EmptyStateView(icon: AppIcons.receipt, title: l10n.errorGeneric),
        data: (r) => r == null
            ? EmptyStateView(icon: AppIcons.receipt, title: l10n.errorGeneric)
            : _Body(receipt: r),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Receipt r,
  ) async {
    final l10n = context.l10n;
    final ok = await ConfirmDialog.show(
      context,
      title: l10n.receiptDeleteConfirmTitle,
      message: l10n.receiptDeleteConfirmBody,
      confirmLabel: l10n.commonDelete,
      destructive: true,
    );
    if (ok != true) return;
    await ref.read(receiptsRepositoryProvider).delete(r);
    if (context.mounted) {
      AppSnackBar.success(context, l10n.receiptDeleted);
      context.pop();
    }
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.receipt});
  final Receipt receipt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final items = _parseItems(receipt.itemsJson);
    final selected = ExpenseCategory.fromKey(receipt.category);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Photo (tap to zoom).
        GestureDetector(
          onTap: () {
            final image = receiptPhotoProvider(receipt);
            if (image != null) unawaited(PhotoViewer.show(context, [image]));
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Rd.large),
            child: ReceiptPhoto(
              receipt: receipt,
              height: 220,
              width: double.infinity,
            ),
          ),
        ),
        const SizedBox(height: Sp.s16),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TitleText.m(
                      receipt.vendor ?? l10n.receiptVendor,
                    ),
                  ),
                  if (receipt.totalCents != null)
                    DisplayText.s(
                      Fmt.moneyCents(receipt.totalCents! / 100),
                      color: context.portal.accentStrong,
                    ),
                ],
              ),
              const SizedBox(height: Sp.s12),
              _Row(
                icon: AppIcons.schedule,
                label: l10n.mileageDate,
                value: Fmt.dayMonthTime(receipt.capturedAt),
              ),
              const SizedBox(height: Sp.s12),
              // Tap a chip to set/change the expense category (syncs to cloud).
              LabelText.s(l10n.receiptCategory, uppercase: true),
              const SizedBox(height: Sp.s8),
              Wrap(
                spacing: Sp.s8,
                runSpacing: Sp.s8,
                children: [
                  for (final c in ExpenseCategory.values)
                    ChoiceChip(
                      label: Text(c.label(l10n)),
                      selected: selected == c,
                      onSelected: (sel) => unawaited(
                        ref.read(receiptsRepositoryProvider).update(
                              receipt,
                              vendor: receipt.vendor,
                              totalCents: receipt.totalCents,
                              category: sel ? c.key : null,
                              notes: receipt.notes,
                            ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (items.isNotEmpty) ...[
          const SizedBox(height: Sp.s16),
          LabelText.s(l10n.receiptItems, uppercase: true),
          const SizedBox(height: Sp.s6),
          SectionCard(
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: Sp.s16,
                      color: context.colors.onSurface.withValues(alpha: 0.08),
                    ),
                  Row(
                    children: [
                      Expanded(child: BodyText.m(items[i].$1)),
                      if (items[i].$2 != null) ...[
                        const SizedBox(width: Sp.s8),
                        Flexible(
                          child: BodyText.m(
                            Fmt.moneyCents(items[i].$2! / 100),
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
        if (receipt.notes != null && receipt.notes!.isNotEmpty) ...[
          const SizedBox(height: Sp.s16),
          LabelText.s(l10n.invoiceNotes, uppercase: true),
          const SizedBox(height: Sp.s4),
          BodyText.m(receipt.notes!),
        ],
        if (receipt.jobId != null) ...[
          const SizedBox(height: Sp.s16),
          SectionCard(
            onTap: () => unawaited(context.push('/job/${receipt.jobId}')),
            child: Row(
              children: [
                Icon(AppIcons.job, size: 20, color: context.portal.accent),
                const SizedBox(width: Sp.s12),
                Expanded(child: TitleText.s(l10n.jobsTitle)),
                Icon(AppIcons.chevronRight,
                    size: 16,
                    color: context.colors.onSurface.withValues(alpha: 0.4)),
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// Parse line items: a JSON list of {name, quantity, unit_price_cents,
  /// total_cents}. Tolerant of missing/garbled fields and shows the quantity
  /// prefix when it isn't 1. Falls back to legacy `description`/`price_cents`.
  static List<(String, double?)> _parseItems(String? json) {
    if (json == null || json.isEmpty) return const [];
    try {
      final raw = jsonDecode(json);
      if (raw is! List) return const [];
      final out = <(String, double?)>[];
      for (final e in raw) {
        if (e is! Map<String, dynamic>) continue;
        final name = (e['name'] as String?) ?? (e['description'] as String?) ?? '';
        if (name.isEmpty) continue;
        final qty = (e['quantity'] as num?)?.toDouble() ?? 1;
        final label = qty == 1
            ? name
            : '${qty == qty.roundToDouble() ? qty.toInt() : qty} × $name';
        final price = (e['total_cents'] as num?)?.toDouble() ??
            (e['price_cents'] as num?)?.toDouble() ??
            (e['unit_price_cents'] as num?)?.toDouble();
        out.add((label, price));
      }
      return out;
    } on Object {
      return const [];
    }
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: context.portal.accent),
        const SizedBox(width: Sp.s12),
        Expanded(child: BodyText.m(label, muted: true)),
        TitleText.s(value),
      ],
    );
  }
}

/// Edit a receipt's vendor, total and notes (category is edited via the chips
/// on the detail page). Preserves the existing category on save.
class _EditReceiptSheet extends ConsumerStatefulWidget {
  const _EditReceiptSheet({required this.receipt});

  final Receipt receipt;

  static Future<void> show(BuildContext context, WidgetRef ref, Receipt r) =>
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        useSafeArea: true,
        isScrollControlled: true,
        builder: (_) => _EditReceiptSheet(receipt: r),
      );

  @override
  ConsumerState<_EditReceiptSheet> createState() => _EditReceiptSheetState();
}

class _EditReceiptSheetState extends ConsumerState<_EditReceiptSheet> {
  late final _vendor = TextEditingController(text: widget.receipt.vendor ?? '');
  late final _total = TextEditingController(
    text: widget.receipt.totalCents == null
        ? ''
        : (widget.receipt.totalCents! / 100).toStringAsFixed(2),
  );
  late final _notes = TextEditingController(text: widget.receipt.notes ?? '');
  bool _saving = false;

  @override
  void dispose() {
    _vendor.dispose();
    _total.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final dollars = double.tryParse(_total.text.trim().replaceAll(',', ''));
    final result = await ref.read(receiptsRepositoryProvider).update(
          widget.receipt,
          vendor: _vendor.text.trim().isEmpty ? null : _vendor.text.trim(),
          totalCents: dollars == null ? null : (dollars * 100).roundToDouble(),
          category: widget.receipt.category,
          notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        );
    if (!mounted) return;
    if (result.isSuccess) {
      Navigator.of(context).pop();
      AppSnackBar.success(context, context.l10n.receiptSaved);
    } else {
      setState(() => _saving = false);
      AppSnackBar.show(context, context.l10n.errorGeneric, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Sp.s20,
        Sp.s4,
        Sp.s20,
        Sp.s20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TitleText.m(l10n.receiptEdit),
          const SizedBox(height: Sp.s16),
          TextField(
            controller: _vendor,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l10n.receiptVendor),
          ),
          const SizedBox(height: Sp.s12),
          TextField(
            controller: _total,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: l10n.receiptEditTotal, prefixText: r'$ '),
          ),
          const SizedBox(height: Sp.s12),
          TextField(
            controller: _notes,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l10n.receiptEditNotes),
          ),
          const SizedBox(height: Sp.s16),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.commonSave),
          ),
        ],
      ),
    );
  }
}
