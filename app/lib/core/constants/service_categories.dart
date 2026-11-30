import 'package:flutter/widgets.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// The canonical service taxonomy shared across the app: consumer discovery
/// categories, the before/after browse filter, and the `service_category` slug
/// stored on feed posts server-side. The [slug] is the stable contract with the
/// backend — never localize or rename it; only the [label] is translated.
class ServiceCategory {
  const ServiceCategory(this.slug, this.label, this.icon);

  final String slug;
  final String Function(AppLocalizations) label;
  final IconData icon;

  /// The full canonical list.
  static List<ServiceCategory> get all => serviceCategories;

  static String labelForSlug(AppLocalizations l, String? slug) {
    for (final c in serviceCategories) {
      if (c.slug == slug) return c.label(l);
    }
    return slug ?? '';
  }
}

const List<ServiceCategory> serviceCategories = [
  ServiceCategory('cleaning', _cleaning, PhosphorIconsRegular.sparkle),
  ServiceCategory('plumbing', _plumbing, PhosphorIconsRegular.wrench),
  ServiceCategory('electrical', _electrical, PhosphorIconsRegular.lightning),
  ServiceCategory('painting', _painting, PhosphorIconsRegular.paintRoller),
  ServiceCategory('landscaping', _landscaping, PhosphorIconsRegular.tree),
  ServiceCategory('handyman', _handyman, PhosphorIconsRegular.hammer),
  ServiceCategory('moving', _moving, PhosphorIconsRegular.truck),
  ServiceCategory('hvac', _hvac, PhosphorIconsRegular.thermometer),
  ServiceCategory('roofing', _roofing, PhosphorIconsRegular.house),
  ServiceCategory('flooring', _flooring, PhosphorIconsRegular.squaresFour),
  ServiceCategory(
      'appliances', _appliances, PhosphorIconsRegular.washingMachine),
  ServiceCategory('pest_control', _pestControl, PhosphorIconsRegular.bug),
];

String _cleaning(AppLocalizations l) => l.categoryCleaning;
String _plumbing(AppLocalizations l) => l.categoryPlumbing;
String _electrical(AppLocalizations l) => l.categoryElectrical;
String _painting(AppLocalizations l) => l.categoryPainting;
String _landscaping(AppLocalizations l) => l.categoryLandscaping;
String _handyman(AppLocalizations l) => l.categoryHandyman;
String _moving(AppLocalizations l) => l.categoryMoving;
String _hvac(AppLocalizations l) => l.categoryHvac;
String _roofing(AppLocalizations l) => l.categoryRoofing;
String _flooring(AppLocalizations l) => l.categoryFlooring;
String _appliances(AppLocalizations l) => l.categoryAppliances;
String _pestControl(AppLocalizations l) => l.categoryPestControl;
