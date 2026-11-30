import 'package:intl/intl.dart';

/// Shared display formatting. Formatters are constructed against
/// [Intl.defaultLocale] (kept in sync with the app locale by the root
/// widget), so money and dates localize instead of pinning en_US.
abstract final class Fmt {
  static String? _builtFor;

  /// Whether to render times in 24-hour form. Set from the device's own time
  /// preference (MediaQuery.alwaysUse24HourFormatOf) by the root widget, so
  /// Fmt.time matches the phone's 12h/24h style.
  static bool _use24Hour = false;
  static bool get use24Hour => _use24Hour;
  static set use24Hour(bool v) {
    if (v == _use24Hour) return;
    _use24Hour = v;
    _builtFor = null; // force rebuild of the time formatter
  }

  static late NumberFormat _money;
  static late NumberFormat _moneyCents;
  static late DateFormat _dayMonth;
  static late DateFormat _dayMonthTime;
  static late DateFormat _weekday;
  static late DateFormat _weekdayFull;
  static late DateFormat _monthYear;
  static late DateFormat _time;
  static late DateFormat _dayNum;

  static void _ensure() {
    final locale = Intl.defaultLocale ?? Intl.getCurrentLocale();
    if (_builtFor == locale) return;
    // Money is ALWAYS USD in US format ($1,250) regardless of UI language:
    // the product operates in the US. Following the device locale produced
    // euros on a Spanish phone and trailing symbols ("3.270 $"). Dates and
    // digits elsewhere still localize.
    _money = NumberFormat.currency(
      symbol: r'$',
      decimalDigits: 0,
      locale: 'en_US',
    );
    _moneyCents = NumberFormat.currency(
      symbol: r'$',
      decimalDigits: 2,
      locale: 'en_US',
    );
    _dayMonth = DateFormat.MMMd(locale);
    // Time portion is 12h AM/PM (en_US convention) regardless of UI language;
    // the date portion still localizes.
    _dayMonthTime = _use24Hour
        ? DateFormat.MMMd(locale).add_Hm()
        : DateFormat.MMMd(locale).addPattern(DateFormat.jm('en_US').pattern);
    _weekday = DateFormat.E(locale);
    _weekdayFull = DateFormat.EEEE(locale);
    _monthYear = DateFormat.yMMMM(locale);
    // Force 12h AM/PM via en_US: DateFormat.jm('es') still yields 24h because
    // the Spanish locale's convention is 24h. The product is US-facing, so the
    // time style is fixed to 12h regardless of UI language.
    _time = _use24Hour ? DateFormat.Hm(locale) : DateFormat.jm('en_US');
    _dayNum = DateFormat.d(locale);
    _builtFor = locale;
  }

  /// `Monday`.
  static String weekdayFull(DateTime d) {
    _ensure();
    return _weekdayFull.format(d);
  }

  /// `June 2026` — calendar header.
  static String monthYear(DateTime d) {
    _ensure();
    return _monthYear.format(d);
  }

  /// `11:00 AM` — time only.
  static String time(DateTime d) {
    _ensure();
    return _time.format(d);
  }

  /// `8:00 AM` from a wall-clock hour/minute (no date). Used by the availability
  /// editor so its display matches the app's time style (not the unreliable
  /// MediaQuery 24h flag).
  static String hourMinute(int hour, int minute) {
    _ensure();
    return _time.format(DateTime(2000, 1, 1, hour, minute));
  }

  /// "08:00" -> "8:00 AM". Falls back to the raw value if it can't parse.
  static String clock(String hhmm) {
    final parts = hhmm.split(':');
    final h = int.tryParse(parts.first);
    final m = parts.length > 1 ? int.tryParse(parts[1]) : 0;
    if (h == null) return hhmm;
    return hourMinute(h, m ?? 0);
  }

  /// `9` — day-of-month number for the week strip.
  static String dayNumber(DateTime d) {
    _ensure();
    return _dayNum.format(d);
  }

  /// A chat day-separator label: [today] / [yesterday] for the obvious cases,
  /// else a localized date (`Jun 9` this year, `Jun 9, 2025` otherwise). The
  /// Today/Yesterday words are passed in so this stays l10n-free.
  static String dayLabel(
    DateTime d, {
    required String today,
    required String yesterday,
    DateTime? now,
  }) {
    _ensure();
    final ref = now ?? DateTime.now();
    final day = DateTime(d.year, d.month, d.day);
    final ref0 = DateTime(ref.year, ref.month, ref.day);
    final diff = ref0.difference(day).inDays;
    if (diff == 0) return today;
    if (diff == 1) return yesterday;
    if (d.year == ref.year) return _dayMonth.format(d);
    return DateFormat.yMMMd(_builtFor).format(d);
  }

  /// `\$620`. Whole dollars for KPIs and list rows.
  static String money(num value) {
    _ensure();
    return _money.format(value);
  }

  /// `\$612.50`. Cents shown, for receipts and invoices.
  static String moneyCents(num value) {
    _ensure();
    return _moneyCents.format(value);
  }

  /// A price band like `\$360 – \$420`, or a single value if both match / one
  /// is missing. Returns null when there is no price at all.
  static String? priceRange(double? min, double? max) {
    if (min == null && max == null) return null;
    if (min != null && max != null && min != max) {
      return '${money(min)} – ${money(max)}';
    }
    return money(max ?? min!);
  }

  /// `Jul 9`.
  static String dayMonth(DateTime d) {
    _ensure();
    return _dayMonth.format(d);
  }

  /// A short relative day word for upcoming dates: [today] / [tomorrow] for the
  /// obvious cases, a weekday (`Tue`) within the next week, else a date
  /// (`Jul 9`). The Today/Tomorrow words are passed in so this stays l10n-free.
  static String relativeDay(
    DateTime d, {
    required String today,
    required String tomorrow,
    DateTime? now,
  }) {
    _ensure();
    final ref = now ?? DateTime.now();
    final day = DateTime(d.year, d.month, d.day);
    final ref0 = DateTime(ref.year, ref.month, ref.day);
    final diff = day.difference(ref0).inDays;
    if (diff == 0) return today;
    if (diff == 1) return tomorrow;
    if (diff > 1 && diff < 7) return _weekday.format(d);
    return _dayMonth.format(d);
  }

  /// `Jul 9, 11:00 AM`.
  static String dayMonthTime(DateTime d) {
    _ensure();
    return _dayMonthTime.format(d);
  }

  /// `Wed`.
  static String weekday(DateTime d) {
    _ensure();
    return _weekday.format(d);
  }

  /// Messaging-style compact timestamp: `now`, `5m`, `3h`, `Tue`, `Jul 9`.
  /// Pass [now] in tests; defaults to wall clock.
  static String relativeShort(DateTime d, {DateTime? now}) {
    _ensure();
    final ref = now ?? DateTime.now();
    final diff = ref.difference(d);
    if (diff.inMinutes < 1) {
      // Localized "just now" without a BuildContext — this is called from list
      // rows where l10n isn't threaded through. Spanish phones must not show
      // English "now".
      return (_builtFor ?? 'en').startsWith('es') ? 'ahora' : 'now';
    }
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24 && ref.day == d.day) return '${diff.inHours}h';
    if (diff.inDays < 7) return _weekday.format(d);
    return _dayMonth.format(d);
  }

  /// `+12285550107` → `(228) 555-0107`. Numbers arrive from the backend in
  /// E.164, which is right for dialling and unreadable on screen.
  ///
  /// US/Canada only: anything else keeps its own shape rather than being forced
  /// into a format it doesn't have.
  static String phone(String raw) {
    var local = raw.replaceAll(RegExp(r'\D'), '');
    // A US number is ten digits after the 1 and never starts with 1 itself,
    // so every leading 1 past ten digits is the country code, once or, from
    // the profile screen that added one on each save, several times.
    while (local.length > 10 && local.startsWith('1')) {
      local = local.substring(1);
    }
    if (local.length != 10) return raw;

    return '(${local.substring(0, 3)}) '
        '${local.substring(3, 6)}-${local.substring(6)}';
  }

  /// `8.3 mi` / `12 mi` — a driving distance from meters. Under 10 miles shows
  /// one decimal (the difference between 3 and 4 miles matters to a driver);
  /// beyond that a whole number is enough. Miles because the product is US.
  static String driveDistanceMiles(int meters) {
    final miles = meters / 1609.344;
    if (miles < 10) return '${miles.toStringAsFixed(1)} mi';
    return '${miles.round()} mi';
  }

  /// `12 min` / `1 hr 5 min` — a driving duration from seconds, rounded to the
  /// nearest minute. An exact hour drops the trailing `0 min` (`1 hr`).
  static String driveMinutes(int seconds) {
    final totalMinutes = (seconds / 60).round();
    if (totalMinutes < 60) return '$totalMinutes min';
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (minutes == 0) return '$hours hr';
    return '$hours hr $minutes min';
  }
}
