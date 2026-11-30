/// Spacing, radius, and icon-size tokens. Multiples of 2.
///
/// Dashboards use a dense rhythm (gap 12 mobile / 16 desktop, card padding 16).
/// Never reach for raw magic numbers in feature code; add a token here first.
library;

/// Layout breakpoints / sizing for adapting to wide screens (tablets, iPad).
abstract final class Layout {
  /// The max width a single content column should ever grow to. On phones the
  /// screen is narrower than this so it has no effect; on a tablet/iPad the
  /// content centers at this width instead of stretching edge-to-edge (which
  /// reads as a "blown-up phone app"). ~640pt is the common reading width.
  static const double maxContentWidth = 640;
}

abstract final class Sp {
  static const double s2 = 2;
  static const double s4 = 4;
  static const double s6 = 6;
  static const double s8 = 8;
  static const double s10 = 10;
  static const double s12 = 12;
  static const double s14 = 14;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;
  static const double s48 = 48;
}

abstract final class Rd {
  static const double small = 8;
  static const double medium = 12;
  static const double large = 16;
  static const double xl = 20;
  static const double pill = 999;
}

abstract final class IconSz {
  static const double chip = 16;
  static const double base = 20;
  static const double header = 24;
}

/// Minimum interactive target size for accessibility (48dp).
const double kMinTouchTarget = 48;
