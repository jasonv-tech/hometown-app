import 'package:flutter/material.dart';

/// Typography from docs/03_design_system.
///
/// - Geist Sans: UI default (body, labels, titles)
/// - General Sans: display / hero numbers
/// - Geist Mono: numerics (prices, timers) with tabular figures
///
/// Feature code never builds TextStyle by hand; it uses the AppText
/// primitives (app_text.dart) which read from this TextTheme.
abstract final class AppTextStyles {
  static const String fontSans = 'Geist';
  static const String fontDisplay = 'GeneralSans';
  static const String fontMono = 'GeistMono';

  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static TextTheme get textTheme => const TextTheme(
    // Display (General Sans) — hero numbers, big headlines
    displayLarge: TextStyle(
      fontFamily: fontDisplay,
      fontSize: 40,
      fontWeight: FontWeight.w700,
      letterSpacing: -1,
      height: 1.05,
    ),
    displayMedium: TextStyle(
      fontFamily: fontDisplay,
      fontSize: 32,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      height: 1.1,
    ),
    displaySmall: TextStyle(
      fontFamily: fontDisplay,
      fontSize: 26,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.4,
      height: 1.15,
    ),

    // Headlines (General Sans)
    headlineMedium: TextStyle(
      fontFamily: fontDisplay,
      fontSize: 22,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.4,
      height: 1.2,
    ),
    headlineSmall: TextStyle(
      fontFamily: fontDisplay,
      fontSize: 17,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
      height: 1.25,
    ),

    // Titles (Geist)
    titleLarge: TextStyle(
      fontFamily: fontSans,
      fontSize: 17,
      fontWeight: FontWeight.w600,
      height: 1.3,
    ),
    titleMedium: TextStyle(
      fontFamily: fontSans,
      fontSize: 15,
      fontWeight: FontWeight.w600,
      height: 1.3,
    ),
    titleSmall: TextStyle(
      fontFamily: fontSans,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.3,
    ),

    // Body (Geist). Sizes nudged up a step for comfortable reading on a phone
    // in daylight — the previous ramp tested too small for some users.
    bodyLarge: TextStyle(
      fontFamily: fontSans,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.45,
    ),
    bodyMedium: TextStyle(
      fontFamily: fontSans,
      fontSize: 15,
      fontWeight: FontWeight.w400,
      height: 1.45,
    ),
    bodySmall: TextStyle(
      fontFamily: fontSans,
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.4,
    ),

    // Labels (Geist)
    labelLarge: TextStyle(
      fontFamily: fontSans,
      fontSize: 14,
      fontWeight: FontWeight.w600,
    ),
    labelMedium: TextStyle(
      fontFamily: fontSans,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.4,
    ),
    labelSmall: TextStyle(
      fontFamily: fontSans,
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.6,
    ),
  );

  /// Monospace numeric style for prices, timers, KPIs.
  static const TextStyle mono = TextStyle(
    fontFamily: fontMono,
    fontFeatures: _tabular,
  );

  /// Display style with tabular figures, for animated KPI numbers.
  static const TextStyle displayNumeric = TextStyle(
    fontFamily: fontDisplay,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    fontFeatures: _tabular,
  );
}
