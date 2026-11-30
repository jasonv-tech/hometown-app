import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';

/// The canonical expense categories a contractor tags receipts with. Stored by
/// stable `key` (English slug) so it's locale-independent; the label is
/// localized for display. Keeps reporting/exports consistent across languages.
enum ExpenseCategory {
  materials('materials'),
  tools('tools'),
  fuel('fuel'),
  equipmentRental('equipment_rental'),
  subcontractor('subcontractor'),
  permits('permits'),
  office('office'),
  meals('meals'),
  other('other');

  const ExpenseCategory(this.key);

  /// Stable, locale-independent storage value.
  final String key;

  static ExpenseCategory? fromKey(String? key) {
    if (key == null) return null;
    for (final c in values) {
      if (c.key == key) return c;
    }
    return null;
  }

  String label(AppLocalizations l10n) => switch (this) {
        ExpenseCategory.materials => l10n.expenseMaterials,
        ExpenseCategory.tools => l10n.expenseTools,
        ExpenseCategory.fuel => l10n.expenseFuel,
        ExpenseCategory.equipmentRental => l10n.expenseEquipmentRental,
        ExpenseCategory.subcontractor => l10n.expenseSubcontractor,
        ExpenseCategory.permits => l10n.expensePermits,
        ExpenseCategory.office => l10n.expenseOffice,
        ExpenseCategory.meals => l10n.expenseMeals,
        ExpenseCategory.other => l10n.expenseOther,
      };
}
