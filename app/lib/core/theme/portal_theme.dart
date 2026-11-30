import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/theme/app_colors.dart';

/// Per-surface accent, delivered as a [ThemeExtension] so the same widget tree
/// renders teal for the contractor surface and indigo for the consumer surface
/// without rebuilding the entire ColorScheme.
///
/// Read it via `context.portal` (see context_extensions).
@immutable
class PortalTheme extends ThemeExtension<PortalTheme> {
  const PortalTheme({
    required this.accent,
    required this.accentStrong,
    required this.accentSoft,
    required this.onAccent,
  });

  final Color accent;
  final Color accentStrong;
  final Color accentSoft;
  final Color onAccent;

  static const PortalTheme contractor = PortalTheme(
    accent: AppColors.contractorAccent,
    accentStrong: Color(0xFF115E59),
    accentSoft: Color(0xFFCCFBF1),
    onAccent: Colors.white,
  );

  static const PortalTheme consumer = PortalTheme(
    accent: AppColors.consumerAccent,
    accentStrong: Color(0xFF4338CA),
    accentSoft: Color(0xFFE0E7FF),
    onAccent: Colors.white,
  );

  /// Dark-mode soft accent is a deep tint instead of the pale light one. Note
  /// `accentStrong` is the colour drawn ON `accentSoft` (chip icons, source
  /// tags): in light it's a deep teal on a pale tint; in dark that same deep
  /// teal on a deep tint is near-invisible, so we lift it to the bright accent
  /// blended toward white for clear contrast against the dark chip.
  PortalTheme toDark() => PortalTheme(
    accent: accent,
    accentStrong: Color.alphaBlend(
      Colors.white.withValues(alpha: 0.30),
      accent,
    ),
    accentSoft: Color.alphaBlend(
      accent.withValues(alpha: 0.22),
      AppColors.surface1Dark,
    ),
    onAccent: onAccent,
  );

  @override
  PortalTheme copyWith({
    Color? accent,
    Color? accentStrong,
    Color? accentSoft,
    Color? onAccent,
  }) => PortalTheme(
    accent: accent ?? this.accent,
    accentStrong: accentStrong ?? this.accentStrong,
    accentSoft: accentSoft ?? this.accentSoft,
    onAccent: onAccent ?? this.onAccent,
  );

  @override
  PortalTheme lerp(ThemeExtension<PortalTheme>? other, double t) {
    if (other is! PortalTheme) return this;
    return PortalTheme(
      accent: Color.lerp(accent, other.accent, t)!,
      accentStrong: Color.lerp(accentStrong, other.accentStrong, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
    );
  }
}
