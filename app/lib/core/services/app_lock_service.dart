import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/storage/hive_service.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:local_auth/local_auth.dart';

/// Why the last authentication attempt did not succeed, so the UI can
/// explain instead of silently refusing to toggle.
enum AppLockAuthOutcome {
  success,
  failed,
  canceled,
  notEnrolled,
  unsupported,
  error,
}

class AppLockLastOutcome extends Notifier<AppLockAuthOutcome?> {
  @override
  AppLockAuthOutcome? build() => null;

  AppLockAuthOutcome? get value => state;

  set value(AppLockAuthOutcome? value) => state = value;
}

final appLockLastOutcomeProvider =
    NotifierProvider<AppLockLastOutcome, AppLockAuthOutcome?>(
      AppLockLastOutcome.new,
    );

/// Whether the biometric app lock is enabled (docs/19). Persisted in Hive
/// settings; the gate below enforces it on cold start and on resume.
class AppLockEnabled extends Notifier<bool> {
  static const _key = 'app_lock_enabled';

  @override
  bool build() => HiveService.settings.get(_key) as bool? ?? false;

  Future<bool> setEnabled({
    required bool enabled,
    required String reason,
  }) async {
    if (enabled) {
      // Only allow turning it on after a successful authentication, so the
      // user can't lock themselves out on a device with no biometrics.
      final outcome = await AppLockGate.authenticateDetailed(reason);
      ref.read(appLockLastOutcomeProvider.notifier).value = outcome;
      if (outcome != AppLockAuthOutcome.success) return false;
    }
    state = enabled;
    await HiveService.settings.put(_key, enabled);
    return true;
  }
}

final appLockEnabledProvider = NotifierProvider<AppLockEnabled, bool>(
  AppLockEnabled.new,
);

/// Wraps the app and blanks + locks it when the biometric lock is enabled.
/// Locks on cold start and whenever the app returns from the background.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({required this.child, super.key});

  final Widget child;

  @visibleForTesting
  static LocalAuthentication auth = LocalAuthentication();

  static Future<bool> authenticate(String reason) async =>
      await authenticateDetailed(reason) == AppLockAuthOutcome.success;

  static Future<AppLockAuthOutcome> authenticateDetailed(String reason) async {
    try {
      final supported = await auth.isDeviceSupported();
      if (!supported) return AppLockAuthOutcome.unsupported;
      final ok = await auth.authenticate(
        localizedReason: reason,
        persistAcrossBackgrounding: true,
      );
      return ok ? AppLockAuthOutcome.success : AppLockAuthOutcome.failed;
    } on LocalAuthException catch (e) {
      return outcomeForCode(e.code);
    } on Object {
      return AppLockAuthOutcome.error;
    }
  }

  @visibleForTesting
  static AppLockAuthOutcome outcomeForCode(LocalAuthExceptionCode code) =>
      switch (code) {
        LocalAuthExceptionCode.noBiometricHardware ||
        LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable ||
        LocalAuthExceptionCode.uiUnavailable => AppLockAuthOutcome.unsupported,
        LocalAuthExceptionCode.noBiometricsEnrolled ||
        LocalAuthExceptionCode.noCredentialsSet =>
          AppLockAuthOutcome.notEnrolled,
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout ||
        LocalAuthExceptionCode.userRequestedFallback =>
          AppLockAuthOutcome.canceled,
        LocalAuthExceptionCode.authInProgress ||
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout => AppLockAuthOutcome.failed,
        _ => AppLockAuthOutcome.error,
      };

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate>
    with WidgetsBindingObserver {
  bool _locked = false;
  bool _authenticating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (ref.read(appLockEnabledProvider)) {
      _locked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_unlock()));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused &&
        ref.read(appLockEnabledProvider)) {
      setState(() => _locked = true);
    }
    if (state == AppLifecycleState.resumed && _locked) {
      unawaited(_unlock());
    }
  }

  Future<void> _unlock() async {
    if (_authenticating || !mounted) return;
    _authenticating = true;
    final outcome = await AppLockGate.authenticateDetailed(
      context.l10n.lockTitle,
    );
    _authenticating = false;
    if (!mounted) return;
    ref.read(appLockLastOutcomeProvider.notifier).value = outcome;
    if (outcome == AppLockAuthOutcome.success) {
      setState(() => _locked = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_locked) return widget.child;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.lock, size: 48, color: context.portal.accent),
            const SizedBox(height: 16),
            TitleText.m(context.l10n.lockTitle),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => unawaited(_unlock()),
              child: Text(context.l10n.lockUnlock),
            ),
          ],
        ),
      ),
    );
  }
}
