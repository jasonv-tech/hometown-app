import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';

/// The one rule for an estimate's money, shared by the screen, the lists, the
/// PDF and the invoice made from it: the markup applies to materials only,
/// never to labor.
abstract final class EstimateMath {
  static double markup(double materials, double markupPct) =>
      materials * markupPct;

  static double total({
    required double labor,
    required double materials,
    required double markupPct,
  }) => labor + materials * (1 + markupPct);
}

extension EstimatePrice on Estimate {
  /// What the client is quoted: labor plus the marked-up materials. Null for
  /// an estimate with no breakdown, which only has a range.
  double? get quotedTotal => laborTotal + materialsTotal == 0
      ? null
      : EstimateMath.total(
          labor: laborTotal,
          materials: materialsTotal,
          markupPct: markupPct,
        );

  /// The price a list shows: the quoted total, or the range when there is no
  /// breakdown.
  String? get priceLabel {
    final total = quotedTotal;
    return total == null ? Fmt.priceRange(priceMin, priceMax) : Fmt.money(total);
  }
}
