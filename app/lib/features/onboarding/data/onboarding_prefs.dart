import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:hometown_workforce/core/config/app_config.dart';

/// Lightweight, account-independent profile prefs captured during onboarding
/// (and editable later): the contractor's default hourly rate and the trades
/// they work. Stored locally in the settings Hive box so they survive without
/// an account and feed the estimator's labor math + profile. When the user
/// signs in these can be synced up; until then they're the source of truth.
class OnboardingPrefs {
  OnboardingPrefs(this._box);
  final Box<dynamic> _box;

  static const _rateKey = 'pref_hourly_rate';
  static const _tradesKey = 'pref_trades';

  double? get hourlyRate => (_box.get(_rateKey) as num?)?.toDouble();
  set hourlyRate(double? v) => _box.put(_rateKey, v);

  List<String> get trades =>
      (_box.get(_tradesKey) as List?)?.cast<String>() ?? const [];
  set trades(List<String> v) => _box.put(_tradesKey, v);
}

final onboardingPrefsProvider = Provider<OnboardingPrefs>((ref) {
  return OnboardingPrefs(Hive.box<dynamic>(HiveBoxes.settings));
});

/// The default hourly rate to seed the estimator with (falls back to a sane
/// US default when the contractor hasn't set one).
final defaultHourlyRateProvider = Provider<double>((ref) {
  return ref.watch(onboardingPrefsProvider).hourlyRate ?? 75;
});
