import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:intl/intl.dart';

/// Groups digits with thousands separators as the user types: 1234.5 → 1,234.5.
/// Keeps a single optional decimal point with up to two fraction digits.
class _MoneyFormatter extends TextInputFormatter {
  final _grouping = NumberFormat('#,##0.##', 'en_US');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = newValue.text.replaceAll(',', '');
    if (text.isEmpty) return newValue.copyWith(text: '');
    // allow only digits + one dot
    text = text.replaceAll(RegExp('[^0-9.]'), '');
    final firstDot = text.indexOf('.');
    if (firstDot != -1) {
      final intPart = text.substring(0, firstDot);
      var frac = text.substring(firstDot + 1).replaceAll('.', '');
      if (frac.length > 2) frac = frac.substring(0, 2);
      final intNum = int.tryParse(intPart) ?? 0;
      final grouped = _grouping.format(intNum);
      final out = '$grouped.$frac';
      return TextEditingValue(
        text: out,
        selection: TextSelection.collapsed(offset: out.length),
      );
    }
    final n = int.tryParse(text) ?? 0;
    final out = _grouping.format(n);
    return TextEditingValue(
      text: out,
      selection: TextSelection.collapsed(offset: out.length),
    );
  }
}

/// A currency input: leading $ adornment, numeric keypad, live thousands
/// grouping. Read [valueOf] for the numeric amount to store.
class AppMoneyField extends StatelessWidget {
  const AppMoneyField({
    required this.label,
    required this.controller,
    super.key,
    this.hint,
    this.errorText,
    this.onChanged,
    this.textInputAction,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  /// Parse the field's grouped text back to a double (0 when empty/invalid).
  static double valueOf(String text) =>
      double.tryParse(text.replaceAll(',', '')) ?? 0;

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabelText.s(label, uppercase: true),
        const SizedBox(height: Sp.s6),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: textInputAction,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          inputFormatters: [_MoneyFormatter()],
          decoration: InputDecoration(
            hintText: hint ?? '0',
            prefixText: r'$ ',
            prefixStyle: context.textStyles.bodyMedium?.copyWith(
              color: context.colors.onSurface,
              fontWeight: FontWeight.w600,
            ),
            filled: true,
            fillColor: context.colors.surfaceContainerHighest.withValues(
              alpha: context.isDark ? 0.4 : 0.6,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: Sp.s14,
              vertical: Sp.s14,
            ),
            border: _border(context.colors.outline),
            enabledBorder: _border(
              hasError ? context.colors.error : context.colors.outline,
            ),
            focusedBorder: _border(
              hasError ? context.colors.error : portal.accent,
              width: 2,
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: Sp.s4),
          BodyText.s(errorText!, color: context.colors.error),
        ],
      ],
    );
  }

  OutlineInputBorder _border(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(Rd.medium),
        borderSide: BorderSide(color: color, width: width),
      );
}
