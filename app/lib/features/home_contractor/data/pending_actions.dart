import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/storage/hive_service.dart';
import 'package:hometown_workforce/features/auth/data/auth_controller.dart';
import 'package:hometown_workforce/features/availability/data/availability_repository.dart';
import 'package:hometown_workforce/features/home_contractor/data/profile_completeness_repository.dart';

/// One actionable setup task surfaced on the welcome screen. Stable [id] keys
/// the per-action snooze flag in Hive.
class PendingAction {
  const PendingAction({
    required this.id,
    required this.titleKey,
    required this.bodyKey,
    required this.route,
  });

  final String id;
  // l10n keys, resolved at render time so copy stays localized.
  final String titleKey;
  final String bodyKey;
  final String route;
}

/// Snooze persistence: `snooze_<id>_until` (ISO8601) in the settings box.
class PendingActionSnooze {
  static String _key(String id) => 'snooze_${id}_until';

  /// Special key: dismissing the whole welcome screen with "Not now" quiets it
  /// for a while so it doesn't reappear on every single app open.
  static const String welcomeAll = 'welcome_all';

  static bool isSnoozed(String id) {
    final raw = HiveService.settings.get(_key(id)) as String?;
    if (raw == null) return false;
    final until = DateTime.tryParse(raw);
    return until != null && until.isAfter(DateTime.now());
  }

  /// Hide for a duration. "Remind me later" on a single card defaults to 2
  /// days: that one is a genuine "later", and the card comes back.
  static Future<void> snooze(String id, {Duration? duration}) async {
    final until = DateTime.now().add(duration ?? const Duration(days: 2));
    await HiveService.settings.put(_key(id), until.toIso8601String());
  }

  static String _fingerprintKey(String id) => 'snooze_${id}_fingerprint';

  /// What the pending set looked like when it was dismissed.
  static String fingerprintOf(Iterable<String> actionIds) {
    final ids = actionIds.toList()..sort();
    return ids.join(',');
  }

  /// Dismiss until the situation actually changes.
  ///
  /// "Not now" used to buy 24 hours, so the welcome screen came back on the
  /// next day's first launch however many times it had been dismissed —
  /// "multiple people have asked me about it". A dismissal now sticks until
  /// the set of outstanding tasks is different from the one that was
  /// dismissed, which is the only moment there is something new to say.
  static Future<void> dismissUntilChanged(
    String id,
    Iterable<String> actionIds,
  ) async {
    await HiveService.settings
        .put(_fingerprintKey(id), fingerprintOf(actionIds));
    await HiveService.settings.delete(_key(id));
  }

  static bool isDismissedFor(String id, Iterable<String> actionIds) {
    final stored = HiveService.settings.get(_fingerprintKey(id)) as String?;
    return stored != null && stored == fingerprintOf(actionIds);
  }

  /// Every key this class owns, so sign-out can clear them and the next
  /// account on the phone does not inherit a stranger's dismissals.
  static List<String> keysFor(Iterable<String> ids) => [
        for (final id in ids) ...[_key(id), _fingerprintKey(id)],
      ];
}

/// The list of pending setup actions for the signed-in contractor, with
/// snoozed ones filtered out. Aggregates the three existing sources
/// (verification, profile completeness, availability) into one typed list so
/// the welcome screen — and any future surface — reads from a single place.
final pendingActionsProvider = Provider.autoDispose<List<PendingAction>>((ref) {
  final user = ref.watch(authProvider);
  if (user == null) return const [];

  // Wait for the real state before deciding anything. Treating still-loading
  // data as "nothing set" used to pop the welcome screen on cold start (e.g.
  // returning from background) for tasks the contractor had already finished.
  final completenessAsync = ref.watch(profileCompletenessProvider);
  final configuredAsync = ref.watch(availabilityConfiguredProvider);
  if (completenessAsync.isLoading || configuredAsync.isLoading) {
    return const [];
  }

  final actions = <PendingAction>[];

  // 1) Verification — a contractor who isn't approved can't take public work.
  if (user.isContractor && !user.isVerifiedPro) {
    actions.add(const PendingAction(
      id: 'verification',
      titleKey: 'pendingVerificationTitle',
      bodyKey: 'pendingVerificationBody',
      route: '/verification',
    ));
  }

  // 2) Profile completeness — blocking gaps stop public jobs / payouts.
  final hasBlockingGaps =
      completenessAsync.value?.missing.any((m) => m.isBlocking) ?? false;
  if (hasBlockingGaps) {
    actions.add(const PendingAction(
      id: 'profile',
      titleKey: 'pendingProfileTitle',
      bodyKey: 'pendingProfileBody',
      route: '/account/edit',
    ));
  }

  // 3) Availability — only until the contractor has actually set it, so a
  // configured pro is never asked to do it again.
  final availabilitySet = configuredAsync.value ?? false;
  if (!availabilitySet) {
    actions.add(const PendingAction(
      id: 'availability',
      titleKey: 'pendingAvailabilityTitle',
      bodyKey: 'pendingAvailabilityBody',
      route: '/settings/availability',
    ));
  }

  // Drop snoozed actions.
  return actions.where((a) => !PendingActionSnooze.isSnoozed(a.id)).toList();
});
