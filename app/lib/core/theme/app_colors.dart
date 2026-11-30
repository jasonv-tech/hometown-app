import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/theme/portal_theme.dart'
    show PortalTheme;

/// The full color token set from docs/03_design_system.
///
/// Dark-mode-first, zinc-based neutrals (no blue tint). Accent color is NOT
/// here: it is per-surface (teal contractor / indigo consumer) and lives in
/// [PortalTheme] so it can swap without rebuilding the whole ColorScheme.
abstract final class AppColors {
  // --- Surfaces (light) ---
  static const Color canvasLight = Color(0xFFFAFAF9);
  static const Color surface0Light = Color(0xFFFFFFFF);
  static const Color surface1Light = Color(0xFFF5F5F4);
  static const Color surface2Light = Color(0xFFE7E5E4);
  static const Color inkLight = Color(0xFF0F172A);
  static const Color inkMutedLight = Color(0xFF475569);
  static const Color inkSubtleLight = Color(0xFF94A3B8);
  static const Color borderLight = Color(0xFFE7E5E4);
  static const Color borderStrongLight = Color(0xFFD6D3D1);

  // --- Surfaces (dark) ---
  static const Color canvasDark = Color(0xFF0A0A0B);
  static const Color surface0Dark = Color(0xFF141416);
  static const Color surface1Dark = Color(0xFF1B1B1E);
  static const Color surface2Dark = Color(0xFF222226);
  static const Color inkDark = Color(0xFFFAFAFA);
  static const Color inkMutedDark = Color(0xFFA1A1AA);
  static const Color inkSubtleDark = Color(0xFF71717A);
  static const Color borderDark = Color(0xFF27272A);
  static const Color borderStrongDark = Color(0xFF3F3F46);

  // --- Accent seeds (used by PortalTheme + ColorScheme.fromSeed) ---
  static const Color contractorAccent = Color(0xFF0F766E); // deep teal
  static const Color consumerAccent = Color(0xFF4F46E5); // electric indigo

  // --- Brand: the Hometown gold of the logo and the web, with black on it ---
  static const Color brandGold = Color(0xFFE2B93B);
  static const Color onBrandGold = Color(0xFF171717);

  // --- Status ---
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // --- Category chips (stable color per home-service category) ---
  static const Map<String, Color> category = {
    'cleaning': Color(0xFF06B6D4),
    'plumbing': Color(0xFF0EA5E9),
    'electrical': Color(0xFFF59E0B),
    'hvac': Color(0xFFEF4444),
    'landscaping': Color(0xFF10B981),
    'painting': Color(0xFFA855F7),
    'carpentry': Color(0xFFEAB308),
    'roofing': Color(0xFF64748B),
    'pressure_washing': Color(0xFF0891B2),
    'pool': Color(0xFF06B6D4),
    'handyman': Color(0xFFA1A1AA),
  };

  static Color categoryColor(String key) =>
      category[key] ?? const Color(0xFFA1A1AA);
}
