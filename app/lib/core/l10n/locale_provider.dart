import 'dart:ui';

import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:hometown_workforce/core/config/app_config.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:hometown_workforce/features/account/data/account_repository.dart';
import 'package:hometown_workforce/features/auth/data/auth_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'locale_provider.g.dart';

/// The user's language override, persisted in Hive settings. Null follows the
/// device locale (the default). The app ships full English + Spanish.
@Riverpod(keepAlive: true)
class LocaleController extends _$LocaleController {
  static const _key = 'locale_override';

  @override
  Locale? build() {
    final box = Hive.box<dynamic>(HiveBoxes.settings);
    final raw = box.get(_key) as String?;
    return raw == null ? null : Locale(raw);
  }

  Future<void> set(Locale? locale) async {
    state = locale;
    final box = Hive.box<dynamic>(HiveBoxes.settings);
    if (locale == null) {
      await box.delete(_key);
    } else {
      await box.put(_key, locale.languageCode);
    }
    // Tell the backend so server-sent push/SMS use the same language. The UI
    // language has already switched above; this is best-effort and never
    // blocks or reverts the local change.
    await _syncToBackend(locale);
  }

  /// Push the current language to the backend once (e.g. on cold start) so
  /// existing users who picked a language before this shipped, or who follow a
  /// non-English device, still get server push/SMS in their language.
  Future<void> reconcileWithBackend() => _syncToBackend(state);

  Future<void> _syncToBackend(Locale? locale) async {
    if (!ref.read(isAuthenticatedProvider)) {
      return;
    }
    // When the override is cleared (follow-device), send the effective device
    // language so the backend still knows which language to text/notify in.
    final code =
        locale?.languageCode ?? PlatformDispatcher.instance.locale.languageCode;
    try {
      await ref.read(accountRepositoryProvider).updateProfile(language: code);
    } on Object catch (e) {
      Log.w('Locale sync to backend failed', error: e);
    }
  }
}
