import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:hometown_workforce/core/config/app_version.dart';
import 'package:hometown_workforce/core/storage/first_run_guard.dart';
import 'package:hometown_workforce/core/storage/hive_service.dart';
import 'package:hometown_workforce/core/storage/secure_storage_service.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Phones are locked to portrait; tablets are not.
///
/// A contractor holding a phone one-handed on a job site does not want the
/// screen flipping mid-read. A tablet is a different device, and locking it to
/// portrait had a cost that isn't obvious: Android honours the request by
/// giving the activity a portrait config, so on a 2560x1600 Pixel Tablet the
/// app ran letterboxed in a tall window with black bars and a "double-tap to
/// move this app" overlay down each side.
///
/// 600dp on the short side is Android's own tablet breakpoint. When the view
/// size isn't readable yet we lock, since that is right for the phones that are
/// nearly all of the install base.
Future<void> _lockPortraitOnPhones() async {
  final view = WidgetsBinding.instance.platformDispatcher.views.firstOrNull;
  final size = view == null
      ? Size.zero
      : view.physicalSize / view.devicePixelRatio;
  if (size.shortestSide >= 600) return;
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
}

/// App initialization. Order mirrors medremind: bindings, error handlers,
/// system UI, orientation, then parallel storage init. RevenueCat + FCM stay
/// lazy in their services to keep cold start fast and the offline-first path
/// free of network prerequisites; Firebase + Crashlytics init here best-effort
/// (no-op when no Firebase config is bundled, e.g. dev builds).
Future<void> bootstrap(FutureOr<Widget> Function() builder) async {
  WidgetsFlutterBinding.ensureInitialized();

  // Best-effort crash reporting: init Firebase + Crashlytics; on any failure
  // (missing config) fall back to local logging without blocking the app.
  var crashlyticsReady = false;
  try {
    await Firebase.initializeApp();
    if (!kDebugMode) {
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
      crashlyticsReady = true;
    }
  } on Object catch (e) {
    Log.w('Crashlytics unavailable: $e');
  }

  FlutterError.onError = (details) {
    if (kDebugMode) {
      FlutterError.presentError(details);
    } else if (crashlyticsReady) {
      unawaited(
        FirebaseCrashlytics.instance.recordFlutterFatalError(details),
      );
    } else {
      Log.e(
        'FlutterError',
        error: details.exception,
        stackTrace: details.stack,
      );
    }
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    if (crashlyticsReady) {
      unawaited(
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true),
      );
    } else {
      Log.e('Uncaught', error: error, stackTrace: stack);
    }
    return true;
  };

  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  await Future.wait<void>([
    _lockPortraitOnPhones(),
    HiveService.init(),
    AppVersion.load(),
    // Date symbols for every shipped locale, so DateFormat works in Spanish.
    initializeDateFormatting(),
  ]);

  try {
    await reconcileFirstRunToken(HiveService.session, SecureStorageService());
  } on Object catch (e) {
    Log.w('First-run token reconciliation failed: $e');
  }

  runApp(await builder());
}
