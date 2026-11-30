import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_form_sheet.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/app_text_field.dart';
import 'package:hometown_workforce/features/mileage/data/mileage_repository.dart';
import 'package:hometown_workforce/features/mileage/domain/mileage_deduction.dart';

/// Bottom-sheet form to log or edit a manual trip: miles, purpose, date, and
/// optional notes. Shows the live IRS deduction so the value is obvious.
class NewMileageSheet extends ConsumerStatefulWidget {
  const NewMileageSheet({super.key, this.existing});

  final MileageLog? existing;

  static Future<bool?> show(BuildContext context, {MileageLog? existing}) =>
      AppFormSheet.show<bool>(
        context,
        title:
            existing == null ? context.l10n.mileageNew : context.l10n.commonEdit,
        child: NewMileageSheet(existing: existing),
      );

  @override
  ConsumerState<NewMileageSheet> createState() => _NewMileageSheetState();
}

class _NewMileageSheetState extends ConsumerState<NewMileageSheet> {
  late final TextEditingController _miles;
  late final TextEditingController _purpose;
  late final TextEditingController _notes;
  late DateTime _date;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _miles = TextEditingController(
      text: e == null ? '' : e.miles.toStringAsFixed(1),
    );
    _purpose = TextEditingController(text: e?.purpose ?? '');
    _notes = TextEditingController(text: e?.notes ?? '');
    _date = e?.startedAt ?? DateTime.now();
    _miles.addListener(() => setState(() {}));
  }

  double get _milesValue => double.tryParse(_miles.text.trim()) ?? 0;
  bool get _valid => _milesValue > 0;

  @override
  void dispose() {
    _miles.dispose();
    _purpose.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final miles = _milesValue;
    if (miles <= 0 || _saving) return;
    setState(() => _saving = true);
    final e = widget.existing;
    final result = await ref.read(mileageRepositoryProvider).save(
          miles: miles,
          startedAt: _date,
          endedAt: e?.endedAt ?? _date,
          notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
          purpose: _purpose.text.trim().isEmpty ? null : _purpose.text.trim(),
          jobId: e?.jobId,
          existingRemoteId: e?.remoteId,
        );
    if (!mounted) return;
    result.fold(
      (_) {
        AppSnackBar.show(context, context.l10n.mileageSave);
        Navigator.of(context).pop(true);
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
    final deduction = MileageDeduction.forMiles(_milesValue);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: l10n.mileageMiles,
          controller: _miles,
          autofocus: widget.existing == null,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
          ],
          textCapitalization: TextCapitalization.none,
        ),
        if (_milesValue > 0) ...[
          const SizedBox(height: Sp.s6),
          BodyText.s(
            '${l10n.mileageDeductionLabel}: ${Fmt.money(deduction)}',
            color: context.portal.accent,
          ),
        ],
        const SizedBox(height: Sp.s14),
        AppTextField(
          label: l10n.mileagePurpose,
          controller: _purpose,
          hint: l10n.mileagePurposeHint,
        ),
        const SizedBox(height: Sp.s14),
        // Trip date.
        LabelText.s(l10n.mileageDate, uppercase: true),
        const SizedBox(height: Sp.s6),
        InkWell(
          onTap: _pickDate,
          borderRadius: BorderRadius.circular(Rd.medium),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Sp.s14,
              vertical: Sp.s14,
            ),
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerHighest.withValues(
                alpha: context.isDark ? 0.4 : 0.6,
              ),
              borderRadius: BorderRadius.circular(Rd.medium),
              border: Border.all(color: context.colors.outline),
            ),
            child: Row(
              children: [
                Icon(AppIcons.schedule,
                    size: 18, color: context.portal.accent),
                const SizedBox(width: Sp.s10),
                Expanded(child: BodyText.m(Fmt.dayMonth(_date))),
              ],
            ),
          ),
        ),
        const SizedBox(height: Sp.s14),
        AppTextField(
          label: l10n.mileageNotes,
          controller: _notes,
          maxLines: 2,
        ),
        const SizedBox(height: Sp.s20),
        FilledButton(
          onPressed: _valid && !_saving ? _save : null,
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}
