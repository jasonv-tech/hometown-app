import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/features/subscription/data/entitlements_controller.dart';
import 'package:hometown_workforce/features/subscription/domain/entitlements.dart';

/// Access is `RevenueCat OR backend mirror`, but a downgrade to free must never
/// come off a flaky read. RevenueCat reports "free" for a promo-code user who
/// never paid, so a single failed /subscription call once wiped their premium
/// and stuck them on the paywall (Jason's contractor). These pin the merge.
void main() {
  const free = Entitlements.free;
  const premium = Entitlements(tier1: true, tier2: true);

  test('mirror unreachable + RevenueCat free → keep cache, do NOT downgrade', () {
    // The bug: this used to return `free` and overwrite a promo grant.
    expect(resolveEntitlements(free, null), isNull);
  });

  test('mirror unreachable + a real purchase → still upgrades', () {
    final r = resolveEntitlements(premium, null);
    expect(r?.tier1, isTrue);
    expect(r?.tier2, isTrue);
  });

  test('either source granting access grants it (OR)', () {
    expect(resolveEntitlements(free, premium)?.tier2, isTrue);
    expect(resolveEntitlements(premium, free)?.tier1, isTrue);
  });

  test('both reachable and free → free (a real downgrade)', () {
    final r = resolveEntitlements(free, free);
    expect(r?.tier1, isFalse);
    expect(r?.tier2, isFalse);
  });

  test('both sources unknown → keep the cached snapshot', () {
    expect(resolveEntitlements(null, null), isNull);
  });

  test('RevenueCat unknown + mirror grants (promo) → use the mirror', () {
    expect(resolveEntitlements(null, premium)?.tier2, isTrue);
  });

  group('the launch giveaway is not a purchase', () {
    final granted = Entitlements(
      tier1: true,
      tier2: true,
      freeUntil: DateTime.now().add(const Duration(days: 90)),
    );

    test('unlocked by the giveaway reads as free access, not a subscription', () {
      // The store knows nothing about it, which is exactly the case the
      // Settings card used to mishandle: it saw Workforce and offered to open
      // the App Store so the user could "manage" a subscription they never
      // bought.
      final r = resolveEntitlements(free, granted)!;

      expect(r.tier2, isTrue);
      expect(r.isSubscriber, isFalse);
      expect(r.isOnFreeAccess, isTrue);
    });

    test('a real purchase during the giveaway still reads as a subscription', () {
      final store = Entitlements.fromActiveIds({'workforce'});
      final r = resolveEntitlements(store, granted)!;

      expect(r.isSubscriber, isTrue);
      expect(r.isOnFreeAccess, isFalse, reason: 'they pay; offer them management');
    });

    test('once the date passes it is no longer free access', () {
      final expired = Entitlements(
        tier1: true,
        tier2: true,
        freeUntil: DateTime.now().subtract(const Duration(days: 1)),
      );

      expect(expired.isOnFreeAccess, isFalse);
    });

    test('locked out entirely is not free access either', () {
      final noneLeft = Entitlements(
        freeUntil: DateTime.now().add(const Duration(days: 5)),
      );

      expect(noneLeft.isOnFreeAccess, isFalse);
    });

    test('the snapshot survives a round trip through the cache', () {
      // Hive holds this between launches; losing the flag here would put the
      // dead "Manage subscription" link back on the first frame.
      final r = resolveEntitlements(free, granted)!;
      final restored = Entitlements.fromMap(r.toMap());

      expect(restored.tier2, isTrue);
      expect(restored.isSubscriber, isFalse);
      expect(restored.freeUntil, isNotNull);
      expect(restored.isOnFreeAccess, isTrue);
    });
  });
}
