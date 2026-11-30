import 'package:hometown_workforce/core/db/enums.dart';

/// A material line item the AI estimator returned. When priced live (docs/13)
/// it carries the retail [store] and a [productUrl]; otherwise [priceSource]
/// is `approximate` (AI-estimated) so the UI can badge it.
class MaterialLine {
  const MaterialLine({
    required this.name,
    this.quantity,
    this.unit,
    this.unitPrice,
    this.store,
    this.productUrl,
    this.thumbnail,
    this.priceSource,
  });

  factory MaterialLine.fromJson(Map<String, dynamic> j) => MaterialLine(
    name: j['name'] as String? ?? '',
    quantity: (j['quantity'] as num?)?.toDouble(),
    unit: j['unit'] as String?,
    unitPrice: (j['unit_price'] as num?)?.toDouble(),
    store: j['store'] as String?,
    productUrl: j['product_url'] as String?,
    thumbnail: j['thumbnail'] as String?,
    priceSource: j['price_source'] as String?,
  );

  final String name;
  final double? quantity;
  final String? unit;
  final double? unitPrice;
  final String? store;
  final String? productUrl;
  final String? thumbnail;
  final String? priceSource;

  bool get isLivePriced => priceSource == 'live';

  /// Extended price for this line (qty × unit price), 0 when either is unknown.
  double get lineTotal => (quantity ?? 0) * (unitPrice ?? 0);

  /// Human store label for the price badge.
  String? get storeLabel => switch (store) {
    'homedepot' || 'home_depot' => 'Home Depot',
    'lowes' => "Lowe's",
    _ => null,
  };

  MaterialLine copyWith({double? quantity, double? unitPrice}) => MaterialLine(
    name: name,
    quantity: quantity ?? this.quantity,
    unit: unit,
    unitPrice: unitPrice ?? this.unitPrice,
    store: store,
    productUrl: productUrl,
    thumbnail: thumbnail,
    // A contractor override is no longer the live retail price.
    priceSource: (unitPrice != null && unitPrice != this.unitPrice)
        ? 'manual'
        : priceSource,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'quantity': quantity,
    'unit': unit,
    'unit_price': unitPrice,
    'store': store,
    'product_url': productUrl,
    'thumbnail': thumbnail,
    'price_source': priceSource,
  };
}

/// The AI estimator result (docs/13). When `confidence == unsure` the server
/// returns [clarifications] instead of a priced estimate.
class EstimateDraft {
  const EstimateDraft({
    required this.serviceTitle,
    required this.serviceDescription,
    required this.timeHours,
    required this.materials,
    required this.materialsTotal,
    required this.laborTotal,
    required this.markupPct,
    required this.confidence,
    this.estimateMin,
    this.estimateMax,
    this.clarifications = const [],
  });

  factory EstimateDraft.fromJson(Map<String, dynamic> j) => EstimateDraft(
    serviceTitle: j['service_title'] as String? ?? '',
    serviceDescription: j['service_description'] as String? ?? '',
    timeHours: (j['time_hours'] as num?)?.toDouble() ?? 0,
    materials: (j['materials'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(MaterialLine.fromJson)
        .toList(),
    materialsTotal: (j['materials_total'] as num?)?.toDouble() ?? 0,
    laborTotal: (j['labor_total'] as num?)?.toDouble() ?? 0,
    // Ten, not fifteen. Jason wrote ten percent twice in August; the
    // estimator was seeded at fifteen and the two were never reconciled.
    // The server always sends this field, so the fallback is only ever
    // reached by an old or broken payload — which is exactly when a
    // number the owner never asked for should not appear.
    markupPct: (j['materials_markup_pct'] as num?)?.toDouble() ?? 0.10,
    estimateMin: (j['estimate_min'] as num?)?.toDouble(),
    estimateMax: (j['estimate_max'] as num?)?.toDouble(),
    confidence: EstimateConfidence.values.firstWhere(
      (c) => c.name == j['confidence'],
      orElse: () => EstimateConfidence.medium,
    ),
    clarifications: (j['clarifications'] as List? ?? []).cast<String>(),
  );

  final String serviceTitle;
  final String serviceDescription;
  final double timeHours;
  final List<MaterialLine> materials;
  final double materialsTotal;
  final double laborTotal;
  final double markupPct;
  final double? estimateMin;
  final double? estimateMax;
  final EstimateConfidence confidence;
  final List<String> clarifications;

  bool get needsClarification =>
      confidence == EstimateConfidence.unsure && clarifications.isNotEmpty;

  List<Map<String, dynamic>> get materialsJson =>
      materials.map((m) => m.toJson()).toList();

  /// Replace the materials, recomputing [materialsTotal] from the line items
  /// when any line carries a quantity (so contractor edits flow into the
  /// price range). Falls back to the existing total when nothing is itemized.
  EstimateDraft withMaterials(List<MaterialLine> next) {
    final itemized = next.any((m) => m.quantity != null);
    final recomputed = next.fold<double>(0, (sum, m) => sum + m.lineTotal);
    return EstimateDraft(
      serviceTitle: serviceTitle,
      serviceDescription: serviceDescription,
      timeHours: timeHours,
      materials: next,
      materialsTotal: itemized ? recomputed : materialsTotal,
      laborTotal: laborTotal,
      markupPct: markupPct,
      estimateMin: estimateMin,
      estimateMax: estimateMax,
      confidence: confidence,
      clarifications: clarifications,
    );
  }
}
