import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/theme/portal_theme.dart';

/// Ergonomic accessors so feature code reads `context.l10n.X`,
/// `context.colors`, `context.portal` instead of verbose lookups.
extension BuildContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textStyles => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// The active portal accent (teal for contractor, indigo for consumer).
  PortalTheme get portal =>
      Theme.of(this).extension<PortalTheme>() ?? PortalTheme.contractor;

  MediaQueryData get media => MediaQuery.of(this);
  bool get reduceMotion => MediaQuery.of(this).disableAnimations;
}
