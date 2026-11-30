import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/theme/app_text_styles.dart';
import 'package:intl/intl.dart';

/// Formats a price or price range consistently with tabular figures:
/// `$120`, `$120 to $180`, `$120+`, or "Free".
class PriceRangeText extends StatelessWidget {
  const PriceRangeText({
    required this.min,
    super.key,
    this.max,
    this.style,
    this.color,
  });

  final double? min;
  final double? max;
  final TextStyle? style;
  final Color? color;

  static final NumberFormat _fmt = NumberFormat.currency(
    locale: 'en_US',
    symbol: r'$',
    decimalDigits: 0,
  );

  String get _text {
    if (min == null && max == null) return 'Free';
    if (min != null && max != null && min != max) {
      return '${_fmt.format(min)} to ${_fmt.format(max)}';
    }
    if (min != null && max == null) return '${_fmt.format(min)}+';
    return _fmt.format(min ?? max);
  }

  @override
  Widget build(BuildContext context) {
    final base =
        style ??
        AppTextStyles.displayNumeric.copyWith(
          fontSize: 18,
          color: color ?? Theme.of(context).colorScheme.onSurface,
        );
    return Text(_text, style: base);
  }
}
