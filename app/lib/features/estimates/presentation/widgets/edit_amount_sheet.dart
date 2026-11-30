import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// One number on an estimate the pro types over: the labor total in dollars,
/// or the markup on materials as a percent. Returns the new value, or null when
/// the sheet is closed or the field is not a number.
class EditAmountSheet extends StatefulWidget {
  const EditAmountSheet({
    required this.title,
    required this.label,
    required this.initial,
    required this.percent,
    super.key,
  });

  final String title;
  final String label;

  /// Dollars, or a fraction (0.15) when [percent] is set.
  final double initial;
  final bool percent;

  static Future<double?> show(
    BuildContext context, {
    required String title,
    required String label,
    required double initial,
    bool percent = false,
  }) {
    return showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      builder: (_) => EditAmountSheet(
        title: title,
        label: label,
        initial: initial,
        percent: percent,
      ),
    );
  }

  @override
  State<EditAmountSheet> createState() => _EditAmountSheetState();
}

class _EditAmountSheetState extends State<EditAmountSheet> {
  late final TextEditingController _value = TextEditingController(
    text: widget.percent
        ? (widget.initial * 100).toStringAsFixed(0)
        : widget.initial.toStringAsFixed(2),
  );

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  void _save() {
    final typed = double.tryParse(_value.text.trim().replaceAll(',', '.'));
    if (typed == null || typed < 0) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pop(widget.percent ? typed / 100 : typed);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(Sp.s20, Sp.s20, Sp.s20, Sp.s20 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabelText.s(widget.title, uppercase: true),
          const SizedBox(height: Sp.s16),
          TextField(
            controller: _value,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              labelText: widget.label,
              prefixText: widget.percent ? null : r'$',
              suffixText: widget.percent ? '%' : null,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: Sp.s20),
          FilledButton(onPressed: _save, child: Text(context.l10n.commonSave)),
        ],
      ),
    );
  }
}
