import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/durations.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';

/// Animates the numeric portion of a pre-formatted value (e.g. `$2,115`,
/// `12.5 mi`, `8`) from zero up to its value on mount — the "count-up" KPI
/// flourish. Non-digit characters ($, commas, units, decimals) are preserved
/// exactly; only the digits tween, so currency/format never breaks. Honors
/// reduced-motion (renders the final value instantly) and re-animates only
/// when the target value changes.
class NumberTicker extends StatelessWidget {
  const NumberTicker(
    this.value, {
    required this.style,
    super.key,
    this.duration = AppDurations.ticker,
  });

  final String value;
  final TextStyle? style;
  final Duration duration;

  /// Parse the numeric magnitude embedded in the formatted string.
  double get _target {
    final digits = value.replaceAll(RegExp('[^0-9.]'), '');
    return double.tryParse(digits) ?? 0;
  }

  /// Re-render [value]'s formatting with [n] substituted for its number,
  /// matching the original's decimal-place count and grouping.
  String _format(double n) {
    final match = RegExp(r'[0-9][0-9,]*(\.[0-9]+)?').firstMatch(value);
    if (match == null) return value;
    final original = match.group(0)!;
    final decimals = original.contains('.')
        ? original.split('.')[1].length
        : 0;
    final grouped = original.contains(',');
    var rendered = n.toStringAsFixed(decimals);
    if (grouped) {
      final parts = rendered.split('.');
      parts[0] = parts[0].replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => ',',
      );
      rendered = parts.join('.');
    }
    return value.replaceRange(match.start, match.end, rendered);
  }

  @override
  Widget build(BuildContext context) {
    if (context.reduceMotion) return Text(value, style: style);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: _target),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (_, n, _) => Text(_format(n), style: style),
    );
  }
}
