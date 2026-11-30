import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';

/// Typed text primitives. Feature code uses these instead of reaching for
/// `Text` + `TextStyle.copyWith`, so the type ramp stays consistent.
///
/// `DisplayText` / `TitleText` / `BodyText` / `LabelText`, each with size
/// variants and a `muted` flag for secondary tone.
enum _Size { l, m, s }

class DisplayText extends StatelessWidget {
  const DisplayText.l(
    this.data, {
    super.key,
    this.color,
    this.align,
    this.maxLines,
  }) : _size = _Size.l;
  const DisplayText.m(
    this.data, {
    super.key,
    this.color,
    this.align,
    this.maxLines,
  }) : _size = _Size.m;
  const DisplayText.s(
    this.data, {
    super.key,
    this.color,
    this.align,
    this.maxLines,
  }) : _size = _Size.s;

  final String data;
  final Color? color;
  final TextAlign? align;
  final int? maxLines;
  final _Size _size;

  @override
  Widget build(BuildContext context) {
    final t = context.textStyles;
    final style = switch (_size) {
      _Size.l => t.displayLarge,
      _Size.m => t.displayMedium,
      _Size.s => t.displaySmall,
    };
    return Text(
      data,
      style: style?.copyWith(color: color),
      textAlign: align,
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : null,
    );
  }
}

class TitleText extends StatelessWidget {
  const TitleText.l(
    this.data, {
    super.key,
    this.color,
    this.align,
    this.maxLines,
  }) : _size = _Size.l;
  const TitleText.m(
    this.data, {
    super.key,
    this.color,
    this.align,
    this.maxLines,
  }) : _size = _Size.m;
  const TitleText.s(
    this.data, {
    super.key,
    this.color,
    this.align,
    this.maxLines,
  }) : _size = _Size.s;

  final String data;
  final Color? color;
  final TextAlign? align;
  final int? maxLines;
  final _Size _size;

  @override
  Widget build(BuildContext context) {
    final t = context.textStyles;
    final style = switch (_size) {
      _Size.l => t.headlineSmall,
      _Size.m => t.titleLarge,
      _Size.s => t.titleMedium,
    };
    return Text(
      data,
      style: style?.copyWith(color: color),
      textAlign: align,
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : null,
    );
  }
}

class BodyText extends StatelessWidget {
  const BodyText.m(
    this.data, {
    super.key,
    this.color,
    this.align,
    this.maxLines,
    this.muted = false,
  }) : _size = _Size.m;
  const BodyText.s(
    this.data, {
    super.key,
    this.color,
    this.align,
    this.maxLines,
    this.muted = false,
  }) : _size = _Size.s;

  final String data;
  final Color? color;
  final TextAlign? align;
  final int? maxLines;
  final bool muted;
  final _Size _size;

  @override
  Widget build(BuildContext context) {
    final t = context.textStyles;
    final base = _size == _Size.m ? t.bodyMedium : t.bodySmall;
    final resolved =
        color ??
        (muted
            // Secondary text at 0.78 (was 0.6): still clearly subordinate to
            // primary text but high enough contrast to read in daylight.
            ? context.colors.onSurface.withValues(alpha: 0.78)
            : context.colors.onSurface);
    return Text(
      data,
      style: base?.copyWith(color: resolved),
      textAlign: align,
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : null,
    );
  }
}

class LabelText extends StatelessWidget {
  const LabelText.m(
    this.data, {
    super.key,
    this.color,
    this.align,
    this.uppercase = false,
    this.maxLines,
  }) : _size = _Size.m;
  const LabelText.s(
    this.data, {
    super.key,
    this.color,
    this.align,
    this.uppercase = false,
    this.maxLines,
  }) : _size = _Size.s;

  final String data;
  final Color? color;
  final TextAlign? align;
  final bool uppercase;
  final int? maxLines;
  final _Size _size;

  @override
  Widget build(BuildContext context) {
    final t = context.textStyles;
    final style = _size == _Size.m ? t.labelMedium : t.labelSmall;
    return Text(
      uppercase ? data.toUpperCase() : data,
      style: style?.copyWith(
        // 0.72 (was 0.55): section labels / metadata stay quiet but legible.
        color: color ?? context.colors.onSurface.withValues(alpha: 0.72),
      ),
      textAlign: align,
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : null,
    );
  }
}
