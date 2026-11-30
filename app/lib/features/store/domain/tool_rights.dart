import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/features/subscription/data/entitlements_controller.dart';
import 'package:hometown_workforce/features/subscription/domain/entitlements.dart';

/// The rights that open each tool a pro can buy on its own or hold in a plan.
///
/// Jason, 7 Nov: every tool of the plans is also sold by itself. Buying one
/// once grants its plugin; its AI by the month and the plans grant the feature
/// itself. Either opens the tool; the server still guards each AI call.
abstract final class ToolRights {
  static const Map<String, List<String>> of = {
    'send_text': ['sms.compose'],
    'snap': ['plugin.photo-estimate-ai', 'estimator.photo'],
    'receipts': ['plugin.receipt-scanner', 'receipt.parse'],
    'mileage': ['plugin.mileage-log', 'mileage.log'],
    'prospects': ['plugin.prospects', 'prospects.search'],
    'how_to': ['plugin.how-to-guides', 'job.guide'],
    'earnings': ['plugin.earnings-tracker', 'earnings.view'],
  };

  /// The store page that sells [tool], with it first: `/add-ons?plugin=…`.
  static String storePathOf(String tool) {
    final plugin = of[tool]?.first;
    return plugin == null || !plugin.startsWith('plugin.')
        ? AppRoutes.storeOver.path
        : '${AppRoutes.storeOver.path}?plugin=${plugin.substring(7)}';
  }

  /// The tools only Workforce holds among the plans.
  static const Set<String> _workforce = {'send_text', 'earnings'};

  /// Whether [tool] is open for this account. A tool nobody sells is open.
  static bool opens(Entitlements rights, String tool) {
    final keys = of[tool];
    if (keys == null) return true;
    // A plan bought in the app turns on before the server's list catches up,
    // and a server older than 1.5.0 sends no list at all.
    final plan = _workforce.contains(tool) ? rights.tier2 : rights.tier1;
    if (plan || rights.features.isEmpty) return plan;
    return keys.any(rights.has);
  }
}

/// Whether the pro may use [tool]: bought, in the AI, or in the plan.
final toolOpenProvider = Provider.family<bool, String>(
  (ref, tool) =>
      ToolRights.opens(ref.watch(entitlementsControllerProvider), tool),
);

/// Where a pro locked out of [tool]'s AI gets it: the store sells the AI of a
/// tool they bought; anyone else sees the plans.
String unlockPathFor(WidgetRef ref, String tool) {
  final plugin = ToolRights.of[tool]?.first;
  final owns = plugin != null && ref.read(hasFeatureProvider(plugin));
  return owns
      ? ToolRights.storePathOf(tool)
      : '${AppRoutes.paywall.path}?intent=tier1';
}
