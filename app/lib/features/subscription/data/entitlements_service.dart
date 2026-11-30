import 'dart:io';

import 'package:flutter/services.dart';
import 'package:hometown_workforce/core/config/app_config.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:hometown_workforce/features/subscription/domain/entitlements.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// A store purchase failed for a reason other than user cancellation.
class PurchaseFailure implements Exception {
  const PurchaseFailure();

  @override
  String toString() => 'PurchaseFailure';
}

/// Wraps the RevenueCat SDK. Configuration is best-effort: if no API key is
/// provided for the platform (dev builds without store accounts), the service
/// stays inert and every read returns [Entitlements.free], so gating is wired
/// without blocking development.
class EntitlementsService {
  bool _configured = false;

  bool get isConfigured => _configured;

  String get _apiKey => Platform.isIOS
      ? AppConfig.revenueCatIosKey
      : AppConfig.revenueCatAndroidKey;

  /// Configure the SDK once. No-op (and leaves the service inert) when the key
  /// is missing. Pass [appUserId] to align RevenueCat's user with our account.
  Future<void> configure({String? appUserId}) async {
    if (_configured || _apiKey.isEmpty) return;
    try {
      final config = PurchasesConfiguration(_apiKey)..appUserID = appUserId;
      await Purchases.configure(config);
      _configured = true;
    } on Object catch (e, st) {
      Log.w('RevenueCat configure skipped: $e');
      Log.e('RevenueCat configure', error: e, stackTrace: st);
    }
  }

  /// Align the RevenueCat user with our backend account id (numeric), so the
  /// webhook can find the user. Called on sign-in.
  Future<void> identify(String appUserId) async {
    if (!_configured) return;
    try {
      await Purchases.logIn(appUserId);
    } on Object catch (e) {
      Log.w('RevenueCat logIn failed: $e');
    }
  }

  /// Detach the RevenueCat user on sign-out so the next session starts as an
  /// anonymous user — otherwise the SDK keeps reporting the prior account's
  /// entitlements to whoever uses the device next.
  Future<void> signOut() async {
    if (!_configured) return;
    try {
      await Purchases.logOut();
    } on Object catch (e) {
      // Already anonymous (or no network): nothing to detach.
      Log.w('RevenueCat logOut skipped: $e');
    }
  }

  /// Current entitlements, or null when the SDK is inert or the read failed —
  /// callers keep their cached snapshot instead of demoting paid users to
  /// free on a transient error.
  Future<Entitlements?> fetch() async {
    if (!_configured) return null;
    try {
      final info = await Purchases.getCustomerInfo();
      return Entitlements.fromActiveIds(info.entitlements.active.keys.toSet());
    } on Object catch (e) {
      Log.w('RevenueCat getCustomerInfo failed: $e');
      return null;
    }
  }

  /// The offering this version sells: Pro, and Workforce monthly or yearly.
  /// It is not the current offering on purpose. Versions up to 1.4.28 read
  /// the current one and would show Workforce yearly as a second "Workforce"
  /// plan with a different price.
  static const paywallOffering = 'plans_v2';

  /// Packages of [paywallOffering] (the current offering if it is missing),
  /// priced by the store in the user's currency. Empty when inert or on error.
  Future<List<Package>> packages() async {
    if (!_configured) return const [];
    try {
      final offerings = await Purchases.getOfferings();
      final offering =
          offerings.getOffering(paywallOffering) ?? offerings.current;
      return offering?.availablePackages ?? const [];
    } on Object catch (e) {
      Log.w('RevenueCat getOfferings failed: $e');
      return const [];
    }
  }

  /// Purchase a package. Returns the refreshed entitlements on success, null
  /// when the user cancelled, and throws [PurchaseFailure] on a real error so
  /// the paywall can show actionable feedback.
  Future<Entitlements?> purchase(Package package) async {
    if (!_configured) throw const PurchaseFailure();
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      return Entitlements.fromActiveIds(
        result.customerInfo.entitlements.active.keys.toSet(),
      );
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      if (code == PurchasesErrorCode.purchaseCancelledError) return null;
      Log.w('RevenueCat purchase failed: $e');
      throw const PurchaseFailure();
    }
  }

  /// Re-sync the store receipt with RevenueCat (new device / re-install).
  /// Returns the refreshed entitlements, or null when nothing was restored
  /// or the SDK is inert.
  Future<Entitlements?> restore() async {
    if (!_configured) return null;
    try {
      final info = await Purchases.restorePurchases();
      return Entitlements.fromActiveIds(info.entitlements.active.keys.toSet());
    } on Object catch (e) {
      Log.w('RevenueCat restorePurchases failed: $e');
      return null;
    }
  }

  /// Subscribe to live entitlement changes (purchase completes, renews, lapses).
  void addListener(void Function(Entitlements) onChange) {
    if (!_configured) return;
    Purchases.addCustomerInfoUpdateListener((info) {
      onChange(
        Entitlements.fromActiveIds(info.entitlements.active.keys.toSet()),
      );
    });
  }
}
