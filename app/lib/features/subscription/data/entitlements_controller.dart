import 'dart:async';

import 'package:dio/dio.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/storage/hive_service.dart';
import 'package:hometown_workforce/features/subscription/data/entitlements_service.dart';
import 'package:hometown_workforce/features/subscription/domain/entitlements.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'entitlements_controller.g.dart';

/// Thrown by [EntitlementsController.redeemPromo] with a user-facing [message].
class PromoRedeemException implements Exception {
  const PromoRedeemException(this.message);
  final String message;

  @override
  String toString() => message;
}

@Riverpod(keepAlive: true)
EntitlementsService entitlementsService(Ref ref) => EntitlementsService();

/// Access = RevenueCat [store] OR backend [mirror] (either null when
/// unavailable), or null to keep the cache. A downgrade needs the mirror to
/// answer: RevenueCat reports "free" for a promo (server-granted) user, so a
/// failed read must only upgrade, never wipe a cached grant.
Entitlements? resolveEntitlements(Entitlements? store, Entitlements? mirror) =>
    switch ((store, mirror)) {
      (null, null) => null,
      (final s?, null) => (s.tier1 || s.tier2) ? s : null,
      (null, final m?) => m,
      // Only the store can prove a purchase, and only the server knows about
      // grants, the giveaway and the add-ons. Neither half answers alone.
      (final s?, final m?) => m.copyWith(
        tier1: s.tier1 || m.tier1,
        tier2: s.tier2 || m.tier2,
        isSubscriber: s.isSubscriber || m.isSubscriber,
      ),
    };

/// The current entitlements, mirrored to Hive so gating is correct on the first
/// frame (docs/06 Rule 3) before RevenueCat refreshes in the background.
@Riverpod(keepAlive: true)
class EntitlementsController extends _$EntitlementsController {
  static const _key = 'entitlements_snapshot';

  bool _listening = false;

  @override
  Entitlements build() {
    // Refresh from RevenueCat shortly after first read; the cached snapshot is
    // returned immediately so the UI never waits.
    unawaited(Future.microtask(refresh));
    final cached = HiveService.entitlements.get(_key);
    if (cached is Map) return Entitlements.fromMap(cached);
    return Entitlements.free;
  }

  /// Re-read entitlements from the store SDK and mirror them to Hive. Keeps
  /// the cached snapshot when the read fails (paid users must not lose
  /// gating on a flaky read).
  Future<void> refresh() async {
    final service = ref.read(entitlementsServiceProvider);
    await service.configure();
    _listen();
    final store = await service.fetch();
    final mirror = await _fetchMirror();
    final next = resolveEntitlements(store, mirror);
    if (next != null) await _persist(next);
  }

  /// The server's decision for this account: its capabilities, or the older
  /// subscription mirror on a server that does not have them yet. Null when
  /// signed out or unreachable.
  Future<Entitlements?> _fetchMirror() async {
    final dio = ref.read(apiClientProvider).dio;
    for (final path in [ApiEndpoints.capabilities, ApiEndpoints.subscription]) {
      try {
        final res = await dio.get<Map<String, dynamic>>(path);
        final data = (res.data?['data'] as Map?)?.cast<String, dynamic>();
        return data == null ? null : Entitlements.fromServer(data);
      } on DioException catch (e) {
        if (e.response?.statusCode != 404) return null;
      }
    }
    return null;
  }

  /// Purchase a package and persist the resulting entitlements. Returns true
  /// when an entitlement is now active, false when the user cancelled.
  /// Rethrows [PurchaseFailure] for the paywall to surface.
  Future<bool> purchase(Package package) async {
    final next = await ref.read(entitlementsServiceProvider).purchase(package);
    if (next == null) return false;
    await _persist(next);
    return next.tier1 || next.tier2;
  }

  /// Re-sync the store receipt (Restore purchases). Returns true when an
  /// active entitlement came back, false when nothing was restored.
  Future<bool> restore() async {
    final service = ref.read(entitlementsServiceProvider);
    await service.configure();
    final restored = await service.restore();
    if (restored == null) return false;
    await _persist(restored);
    return restored.tier1 || restored.tier2;
  }

  /// Redeem an influencer/promo code for free Workforce days. Returns the
  /// number of days granted, or throws a user-facing message on failure. On
  /// success it refreshes entitlements so the new tier shows immediately.
  Future<int> redeemPromo(String code) async {
    try {
      final res = await ref
          .read(apiClientProvider)
          .dio
          .post<Map<String, dynamic>>(
            ApiEndpoints.promoRedeem,
            data: {'code': code.trim()},
          );
      await refresh();
      return (res.data?['granted_days'] as num?)?.toInt() ?? 0;
    } on DioException catch (e) {
      throw PromoRedeemException(_redeemError(e));
    }
  }

  /// Pull the server's validation message out of a failed redeem response,
  /// falling back to a generic line. Kept map-safe (no dynamic calls).
  String _redeemError(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map) {
        final codeErrors = errors['code'];
        if (codeErrors is List && codeErrors.isNotEmpty) {
          return codeErrors.first.toString();
        }
      }
      final message = data['message'];
      if (message is String && message.isNotEmpty) return message;
    }
    return 'Could not redeem that code. Please try again.';
  }

  /// Align RevenueCat with the signed-in account, then refresh.
  Future<void> onSignedIn(String appUserId) async {
    final service = ref.read(entitlementsServiceProvider);
    await service.configure(appUserId: appUserId);
    await service.identify(appUserId);
    await refresh();
  }

  /// Drop entitlements on sign-out. The keepAlive provider would otherwise hold
  /// the previous account's paid tier in memory (and in the Hive mirror) for
  /// the next user of the device, so we reset state, wipe the mirror, and
  /// detach the RevenueCat user.
  Future<void> onSignedOut() async {
    state = Entitlements.free;
    await HiveService.entitlements.delete(_key);
    await ref.read(entitlementsServiceProvider).signOut();
  }

  /// Attach the live-update listener once the SDK is configured (attaching
  /// before configure was a silent no-op, so purchases/renewals never
  /// propagated live).
  void _listen() {
    if (_listening || !ref.read(entitlementsServiceProvider).isConfigured) {
      return;
    }
    _listening = true;
    ref.read(entitlementsServiceProvider).addListener((e) {
      unawaited(_persist(e));
    });
  }

  Future<void> _persist(Entitlements e) async {
    state = e;
    await HiveService.entitlements.put(_key, e.toMap());
  }
}

/// Whether the user has Tier 1 (pro tools). Drives soft + hard gating.
@riverpod
bool hasTier1(Ref ref) => ref.watch(entitlementsControllerProvider).tier1;

/// Whether the user has Tier 2 (business line).
@riverpod
bool hasTier2(Ref ref) => ref.watch(entitlementsControllerProvider).tier2;

/// Whether the server opened [feature] for this account.
@riverpod
bool hasFeature(Ref ref, String feature) =>
    ref.watch(entitlementsControllerProvider).has(feature);
