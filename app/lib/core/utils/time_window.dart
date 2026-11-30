import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';

/// A reusable date-window filter for any time-series list (receipts, mileage,
/// trips). Pair it with `ListControls` so logs get the same search + filter
/// header as every other list. Windows are inclusive of "now" and computed
/// against the local clock.
enum TimeWindow {
  all,
  thisWeek,
  thisMonth,
  thisYear;

  /// Whether `when` falls inside this window, relative to now.
  bool contains(DateTime when) {
    if (this == TimeWindow.all) return true;
    final now = DateTime.now();
    final start = switch (this) {
      TimeWindow.thisWeek =>
        DateTime(now.year, now.month, now.day).subtract(
          Duration(days: now.weekday % 7),
        ),
      TimeWindow.thisMonth => DateTime(now.year, now.month),
      TimeWindow.thisYear => DateTime(now.year),
      TimeWindow.all => DateTime(1970),
    };
    return !when.isBefore(start);
  }

  /// The (value, label) pairs for `ListControls`, in display order.
  static List<(TimeWindow, String)> filters(AppLocalizations l10n) => [
        (TimeWindow.all, l10n.commonAllTime),
        (TimeWindow.thisWeek, l10n.filterThisWeek),
        (TimeWindow.thisMonth, l10n.commonThisMonth),
        (TimeWindow.thisYear, l10n.filterThisYear),
      ];
}
