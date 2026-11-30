import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/app_text_field.dart';
import 'package:hometown_workforce/features/receipts/data/receipt_ocr_service.dart';
import 'package:hometown_workforce/features/receipts/data/receipt_photo_sync.dart';
import 'package:hometown_workforce/features/receipts/data/receipts_repository.dart';
import 'package:hometown_workforce/features/receipts/domain/expense_category.dart';
import 'package:image_picker/image_picker.dart';

/// Capture a receipt: take a photo, run on-device OCR, let the contractor
/// confirm the parsed vendor + total, then save.
class CaptureReceiptPage extends ConsumerStatefulWidget {
  const CaptureReceiptPage({super.key});

  @override
  ConsumerState<CaptureReceiptPage> createState() => _CaptureReceiptPageState();
}

class _CaptureReceiptPageState extends ConsumerState<CaptureReceiptPage> {
  final _vendor = TextEditingController();
  final _total = TextEditingController();
  String? _photoPath;
  ExpenseCategory? _category;
  List<ReceiptItem> _items = const [];
  bool _scanning = false;
  bool _saving = false;

  static String _qty(double q) =>
      q == q.roundToDouble() ? q.toInt().toString() : q.toString();

  @override
  void dispose() {
    _vendor.dispose();
    _total.dispose();
    super.dispose();
  }

  Future<void> _capture([ImageSource source = ImageSource.camera]) async {
    // Keep full resolution — ML Kit's OCR reads small text (totals, cents)
    // far more reliably from the original than from a down-scaled copy.
    final picked = await ImagePicker().pickImage(source: source);
    if (picked == null) return;
    setState(() {
      _photoPath = picked.path;
      _scanning = true;
    });
    ReceiptParse parse;
    try {
      // Belt-and-suspenders: OCR + the AI round-trip each have their own
      // timeout; this outer cap guarantees the form never stays stuck.
      parse = await ref
          .read(receiptOcrServiceProvider)
          .scan(picked.path)
          .timeout(const Duration(seconds: 40));
    } on Object {
      parse = const ReceiptParse();
    }
    if (!mounted) return;
    setState(() {
      _scanning = false;
      if (parse.vendor != null) _vendor.text = parse.vendor!;
      if (parse.totalCents != null) {
        _total.text = (parse.totalCents! / 100).toStringAsFixed(2);
      }
      _items = parse.items;
      final cat = ExpenseCategory.fromKey(parse.category);
      if (cat != null) _category = cat;
      if (parse.vendor == null && parse.totalCents == null && _items.isEmpty) {
        AppSnackBar.show(
          context,
          context.l10n.receiptScanFailed,
          isError: true,
        );
      }
    });
  }

  Future<void> _save() async {
    if (_photoPath == null || _saving) return;
    setState(() => _saving = true);
    final dollars = double.tryParse(_total.text.trim());
    final result = await ref
        .read(receiptsRepositoryProvider)
        .create(
          sourcePhotoPath: _photoPath!,
          vendor: _vendor.text.trim().isEmpty ? null : _vendor.text.trim(),
          totalCents: dollars == null ? null : dollars * 100,
          category: _category?.key,
          items: _items.isEmpty ? null : [for (final it in _items) it.toJson()],
        );
    if (!mounted) return;
    result.fold(
      (_) {
        // The receipt is saved either way; this backs its photo up to the
        // account so the proof survives this phone. Retried on the next sync.
        unawaited(ref.read(receiptPhotoSyncProvider).pushAll());
        AppSnackBar.success(context, context.l10n.receiptSaved);
        Navigator.of(context).pop();
      },
      (f) {
        setState(() => _saving = false);
        AppSnackBar.show(context, f.localized(context.l10n), isError: true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.receiptCapture)),
      body: ListView(
        padding: const EdgeInsets.all(Sp.s20),
        children: [
          if (_photoPath != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(Rd.large),
              child: Image.file(
                File(_photoPath!),
                height: 220,
                fit: BoxFit.cover,
              ),
            ),
          const SizedBox(height: Sp.s14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _scanning ? null : _capture,
                  icon: const Icon(AppIcons.camera),
                  label: Text(
                    _scanning ? l10n.receiptScanning : l10n.receiptCapture,
                  ),
                ),
              ),
              const SizedBox(width: Sp.s12),
              OutlinedButton.icon(
                onPressed: _scanning
                    ? null
                    : () => _capture(ImageSource.gallery),
                icon: const Icon(AppIcons.image),
                label: Text(l10n.receiptFromGallery),
              ),
            ],
          ),
          // Clear, friendly progress while OCR + AI run.
          if (_scanning) ...[
            const SizedBox(height: Sp.s16),
            Container(
              padding: const EdgeInsets.all(Sp.s14),
              decoration: BoxDecoration(
                color: context.portal.accentSoft,
                borderRadius: BorderRadius.circular(Rd.medium),
              ),
              child: Row(
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: Sp.s12),
                  Expanded(
                    child: BodyText.m(
                      l10n.receiptReadingAi,
                      color: context.portal.accentStrong,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (_photoPath != null && !_scanning) ...[
            const SizedBox(height: Sp.s16),
            AppTextField(
              label: l10n.receiptVendor,
              controller: _vendor,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: Sp.s14),
            AppTextField(
              label: l10n.receiptTotal,
              controller: _total,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
              ],
              textCapitalization: TextCapitalization.none,
            ),
            // Line items the AI read off the receipt (name · qty × price).
            if (_items.isNotEmpty) ...[
              const SizedBox(height: Sp.s16),
              LabelText.s(l10n.receiptItems, uppercase: true),
              const SizedBox(height: Sp.s8),
              for (final it in _items)
                Padding(
                  padding: const EdgeInsets.only(bottom: Sp.s6),
                  child: Row(
                    children: [
                      Expanded(
                        child: BodyText.m(
                          it.quantity == 1
                              ? it.name
                              : '${_qty(it.quantity)} × ${it.name}',
                        ),
                      ),
                      if (it.totalCents != null)
                        BodyText.m(
                          Fmt.moneyCents(it.totalCents! / 100),
                          muted: true,
                        ),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: Sp.s16),
            LabelText.s(l10n.receiptCategory, uppercase: true),
            const SizedBox(height: Sp.s8),
            Wrap(
              spacing: Sp.s8,
              runSpacing: Sp.s8,
              children: [
                for (final c in ExpenseCategory.values)
                  ChoiceChip(
                    label: Text(c.label(l10n)),
                    selected: _category == c,
                    onSelected: (sel) =>
                        setState(() => _category = sel ? c : null),
                  ),
              ],
            ),
            const SizedBox(height: Sp.s20),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(l10n.receiptSave),
            ),
          ],
        ],
      ),
    );
  }
}
