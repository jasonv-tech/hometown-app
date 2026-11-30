/// Build-time configuration, resolved from the `FLAVOR` dart-define.
///
/// Usage: `flutter run --dart-define=FLAVOR=dev`. Anything that differs
/// between dev / staging / prod lives here so the rest of the app reads a
/// single typed surface instead of scattered `String.fromEnvironment`.
library;

enum AppFlavor { dev, staging, prod }

abstract final class AppConfig {
  // Default to PROD: a build that nobody configured must talk to the real
  // backend. (With 'dev' as the default, any APK/AAB built without
  // --dart-define=FLAVOR=prod pointed at the emulator-only 10.0.2.2 host —
  // on a physical device every network call dead-ended, store builds
  // included.) Local development opts in via --dart-define=FLAVOR=dev.
  static const String _rawFlavor = String.fromEnvironment(
    'FLAVOR',
    defaultValue: 'prod',
  );

  static AppFlavor get flavor => switch (_rawFlavor) {
    'prod' => AppFlavor.prod,
    'staging' => AppFlavor.staging,
    _ => AppFlavor.dev,
  };

  static bool get isProd => flavor == AppFlavor.prod;
  static bool get isDev => flavor == AppFlavor.dev;

  /// API base URL per flavor. Android emulator reaches the host machine via
  /// 10.0.2.2; iOS simulator uses localhost. Override locally if needed with
  /// `--dart-define=API_BASE_URL=...`.
  static String get apiBaseUrl {
    const override = String.fromEnvironment('API_BASE_URL');
    if (override.isNotEmpty) return override;
    return switch (flavor) {
      AppFlavor.prod => 'https://myhomet.com',
      AppFlavor.staging => 'https://staging.wfskills.com',
      AppFlavor.dev => 'http://10.0.2.2:8000',
    };
  }

  /// RevenueCat public SDK keys, passed at build time from
  /// config/dart-defines.prod.json. A build without them (the open edition)
  /// has no store purchases, and the subscription service stays inert.
  static const String revenueCatIosKey = String.fromEnvironment(
    'REVENUECAT_IOS_KEY',
  );
  static const String revenueCatAndroidKey = String.fromEnvironment(
    'REVENUECAT_ANDROID_KEY',
  );

  /// RevenueCat entitlement identifiers (see docs/16_iap_and_subscriptions).
  static const String entitlementProductivity = 'productivity';
  static const String entitlementWorkforce = 'workforce';

  /// Base64 SHA-256 of the server's leaf certificate (DER). Pass one or more
  /// (comma-separated) via --dart-define=CERT_PINS=... to enable certificate
  /// pinning in the prod flavor. Include a backup pin for renewal. EMPTY by
  /// default → pinning is inert, so the build is never bricked by a stale or
  /// missing pin. Get the value with, e.g.:
  ///   openssl s_client -connect wfskillsapi.online:443 </dev/null | \
  ///     openssl x509 -outform der | openssl dgst -sha256 -binary | base64
  static const String _rawCertPins = String.fromEnvironment('CERT_PINS');
  static List<String> get certPins => _rawCertPins.isEmpty
      ? const []
      : _rawCertPins.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

  /// Google Sign-In server (web) client ID — the Web OAuth client of the
  /// hometown-workforce-app project (owner jasonv@wfskills.com). The app passes
  /// this as `serverClientId` so the id_token's audience matches what the
  /// backend (GOOGLE_CLIENT_ID / GOOGLE_ALLOWED_AUDIENCES) accepts. Override
  /// per-env via --dart-define if needed.
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue:
        '548228584478-qdurl81i3d8hv013i8utc3ge55f5mcf3.apps.googleusercontent.com',
  );
}

/// Hive box names. Centralized so a typo never opens the wrong box.
abstract final class HiveBoxes {
  static const String settings = 'settings_box';
  static const String session = 'session_box';
  static const String entitlements = 'entitlements_box';
  static const String cache = 'cache_box';
  static const String featureFlags = 'feature_flags_box';
  static const String notifiedEvents = 'notified_events_box';
  static const String discovery = 'discovery_box';
}

/// Local capacity limits for anonymous / free accounts
/// (see docs/05_authentication_and_tiers + Rule 4 in docs/06_offline_mode).
abstract final class LocalLimits {
  static const int maxJobs = 50;
  static const int maxPhotosPerJob = 10;
  static const int receiptRetentionDays = 30;
}
