/// Builds a small normalised (0..1) series for a KPI sparkline by bucketing
/// timestamped values into the last [buckets] periods (default: 6 months) and
/// summing each bucket. Returns null when there's nothing to chart (so the card
/// hides the sparkline instead of drawing a flat line).
List<double>? monthlyTrend<T>(
  Iterable<T> items, {
  required DateTime Function(T) date,
  required double Function(T) value,
  int buckets = 6,
  DateTime? now,
}) {
  if (items.isEmpty) return null;
  final ref = now ?? _today();
  // Bucket index 0 = oldest of the window, buckets-1 = current month.
  final sums = List<double>.filled(buckets, 0);
  var any = false;
  for (final it in items) {
    final d = date(it);
    final monthsAgo =
        (ref.year - d.year) * 12 + (ref.month - d.month);
    if (monthsAgo < 0 || monthsAgo >= buckets) continue;
    sums[buckets - 1 - monthsAgo] += value(it);
    any = true;
  }
  if (!any) return null;
  final max = sums.reduce((a, b) => a > b ? a : b);
  if (max <= 0) return null;
  return [for (final s in sums) (s / max).clamp(0, 1).toDouble()];
}

DateTime _today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}
