import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/theme/app_colors.dart';
import 'package:hometown_workforce/core/theme/app_text_styles.dart';
import 'package:hometown_workforce/core/theme/portal_theme.dart';

/// Builds the light + dark [ThemeData] for both surfaces. The only thing that
/// differs between contractor and consumer is the injected [PortalTheme]
/// accent; everything else is shared.
abstract final class AppTheme {
  static ThemeData light(PortalTheme portal) =>
      _build(Brightness.light, portal);
  static ThemeData dark(PortalTheme portal) =>
      _build(Brightness.dark, portal.toDark());

  static ThemeData _build(Brightness brightness, PortalTheme portal) {
    final isDark = brightness == Brightness.dark;

    final canvas = isDark ? AppColors.canvasDark : AppColors.canvasLight;
    final surface0 = isDark ? AppColors.surface0Dark : AppColors.surface0Light;
    final ink = isDark ? AppColors.inkDark : AppColors.inkLight;
    final inkMuted = isDark ? AppColors.inkMutedDark : AppColors.inkMutedLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;

    final scheme =
        ColorScheme.fromSeed(
          seedColor: portal.accent,
          brightness: brightness,
        ).copyWith(
          surface: surface0,
          onSurface: ink,
          primary: portal.accent,
          onPrimary: portal.onAccent,
          outline: border,
          error: AppColors.danger,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: canvas,
      textTheme: AppTextStyles.textTheme.apply(
        bodyColor: ink,
        displayColor: ink,
      ),
      extensions: [portal],
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        // Documented opt-in to the M3 2024 indicators until the default flips.
        // ignore: deprecated_member_use
        year2023: false,
      ),

      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        titleTextStyle: AppTextStyles.textTheme.headlineSmall?.copyWith(
          color: ink,
        ),
      ),

      cardTheme: CardThemeData(
        elevation: 0,
        color: surface0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Rd.large),
          side: BorderSide(color: border),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: portal.accent,
          foregroundColor: portal.onAccent,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: Sp.s20),
          textStyle: AppTextStyles.textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Rd.medium),
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          minimumSize: const Size(0, 52),
          side: BorderSide(color: border),
          textStyle: AppTextStyles.textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Rd.medium),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: portal.accent,
          textStyle: AppTextStyles.textTheme.labelLarge,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.surface1Dark : AppColors.surface1Light,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Sp.s14,
          vertical: Sp.s14,
        ),
        hintStyle: AppTextStyles.textTheme.bodyMedium?.copyWith(
          color: isDark ? AppColors.inkSubtleDark : AppColors.inkSubtleLight,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Rd.medium),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Rd.medium),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Rd.medium),
          borderSide: BorderSide(color: portal.accent, width: 1.5),
        ),
      ),

      dividerTheme: DividerThemeData(
        color: border,
        thickness: 1,
        space: 1,
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface0,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Rd.xl)),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? AppColors.surface2Dark : ink,
        contentTextStyle: AppTextStyles.textTheme.bodyMedium?.copyWith(
          color: isDark ? ink : AppColors.canvasLight,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Rd.medium),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: surface0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Rd.xl),
        ),
        titleTextStyle: AppTextStyles.textTheme.titleLarge?.copyWith(
          color: ink,
        ),
        contentTextStyle: AppTextStyles.textTheme.bodyMedium?.copyWith(
          color: inkMuted,
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        // No forced height: M3's default (80) is the minimum that fits the
        // icon + indicator pill + label once iOS scales the label up to 1.3x.
        // Forcing a shorter bar clipped the label on dense surfaces (consumer's
        // 5 tabs) at larger text sizes — the "bottom cut off" report.
        elevation: 0,
        backgroundColor: surface0,
        surfaceTintColor: Colors.transparent,
        indicatorColor: portal.accentSoft,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => AppTextStyles.textTheme.labelSmall?.copyWith(
            color: states.contains(WidgetState.selected)
                ? portal.accent
                : inkMuted,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}
