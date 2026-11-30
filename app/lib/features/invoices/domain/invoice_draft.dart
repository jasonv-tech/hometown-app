import 'dart:convert';

/// A single billable line on an invoice: a service or a product, with quantity
/// and a per-unit price (in cents). The extended total is qty × unit price.
class InvoiceLine {
  InvoiceLine({
    required this.description,
    this.quantity = 1,
    this.unitPriceCents = 0,
    this.kind = InvoiceLineKind.service,
  });

  factory InvoiceLine.fromJson(Map<String, dynamic> j) => InvoiceLine(
        description: j['description'] as String? ?? '',
        quantity: (j['quantity'] as num?)?.toDouble() ?? 1,
        unitPriceCents: (j['unit_price_cents'] as num?)?.toDouble() ?? 0,
        kind: InvoiceLineKind.values.firstWhere(
          (k) => k.name == j['kind'],
          orElse: () => InvoiceLineKind.service,
        ),
      );

  String description;
  double quantity;
  double unitPriceCents;
  InvoiceLineKind kind;

  double get totalCents => quantity * unitPriceCents;

  Map<String, dynamic> toJson() => {
        'description': description,
        'quantity': quantity,
        'unit_price_cents': unitPriceCents,
        'kind': kind.name,
      };
}

enum InvoiceLineKind { service, product }

/// The editable state of an invoice while composing it: who it's for, the line
/// items, tax/discount, notes, and due date. Computes the running totals so the
/// editor and the saved invoice agree exactly.
class InvoiceDraft {
  InvoiceDraft({
    this.customerId,
    this.jobId,
    List<InvoiceLine>? lines,
    this.taxRate = 0,
    this.discountCents = 0,
    this.notes,
    this.dueAt,
  }) : lines = lines ?? [];

  int? customerId;
  int? jobId;
  final List<InvoiceLine> lines;
  double taxRate; // 0..1
  double discountCents;
  String? notes;
  DateTime? dueAt;

  double get subtotalCents =>
      lines.fold<double>(0, (s, l) => s + l.totalCents);

  double get taxCents => (subtotalCents - discountCents).clamp(0, double.infinity) * taxRate;

  double get totalCents =>
      ((subtotalCents - discountCents) + taxCents).clamp(0, double.infinity);

  bool get isValid => lines.isNotEmpty && totalCents > 0;

  String get itemsJson => jsonEncode([for (final l in lines) l.toJson()]);

  /// Items in the shape the backend create/update expects.
  List<Map<String, dynamic>> get itemsPayload =>
      [for (final l in lines) l.toJson()];

  static List<InvoiceLine> parseItems(String? json) {
    if (json == null || json.isEmpty) return [];
    try {
      final raw = jsonDecode(json);
      if (raw is! List) return [];
      return [
        for (final e in raw)
          if (e is Map<String, dynamic>) InvoiceLine.fromJson(e),
      ];
    } on Object {
      return [];
    }
  }
}
