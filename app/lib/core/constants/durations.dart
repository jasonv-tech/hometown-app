/// Motion durations. Honor `MediaQuery.disableAnimations` at call sites.
library;

abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration base = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 320);
  static const Duration ticker = Duration(milliseconds: 800);
}
