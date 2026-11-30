import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/theme/app_colors.dart';

/// Tone of a status pill, mapped to a semantic color.
enum PillTone { neutral, success, warning, danger, accent }

/// A soft, Linear-style status chip: tinted background + colored text.
class StatusPill extends StatelessWidget {
  const StatusPill(
    this.label, {
    super.key,
    this.tone = PillTone.neutral,
    this.icon,
  });

  final String label;
  final PillTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colors(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Sp.s10, vertical: Sp.s4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(Rd.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: fg),
            const SizedBox(width: Sp.s4),
          ],
          Text(
            label,
            style: context.textStyles.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  (Color, Color) _colors(BuildContext context) {
    return switch (tone) {
      PillTone.success => (
        AppColors.success.withValues(alpha: 0.15),
        const Color(0xFF047857),
      ),
      PillTone.warning => (
        AppColors.warning.withValues(alpha: 0.15),
        const Color(0xFFB45309),
      ),
      PillTone.danger => (
        AppColors.danger.withValues(alpha: 0.15),
        const Color(0xFFB91C1C),
      ),
      PillTone.accent => (
        Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
        Theme.of(context).colorScheme.primary,
      ),
      PillTone.neutral => (
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.07),
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.78),
      ),
    };
  }
}
