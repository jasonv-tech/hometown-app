import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:hometown_workforce/core/config/app_config.dart';

/// Opens and exposes all Hive boxes. Hive holds small, frequently-read UI and
/// session state only (theme, locale, session, entitlement mirror, TTL cache).
/// Business data lives in Drift, not here (see docs/06_offline_mode Rule 2).
abstract final class HiveService {
  static Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait<void>([
      Hive.openBox<dynamic>(HiveBoxes.settings),
      Hive.openBox<dynamic>(HiveBoxes.session),
      Hive.openBox<dynamic>(HiveBoxes.entitlements),
      Hive.openBox<dynamic>(HiveBoxes.cache),
      Hive.openBox<dynamic>(HiveBoxes.featureFlags),
      Hive.openBox<dynamic>(HiveBoxes.notifiedEvents),
      Hive.openBox<dynamic>(HiveBoxes.discovery),
    ]);
  }

  static Box<dynamic> get settings => Hive.box<dynamic>(HiveBoxes.settings);
  static Box<dynamic> get session => Hive.box<dynamic>(HiveBoxes.session);
  static Box<dynamic> get entitlements =>
      Hive.box<dynamic>(HiveBoxes.entitlements);
  static Box<dynamic> get cache => Hive.box<dynamic>(HiveBoxes.cache);
  static Box<dynamic> get featureFlags =>
      Hive.box<dynamic>(HiveBoxes.featureFlags);
  static Box<dynamic> get discovery => Hive.box<dynamic>(HiveBoxes.discovery);
}
