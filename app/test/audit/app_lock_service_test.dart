import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:hometown_workforce/core/config/app_config.dart';
import 'package:hometown_workforce/core/services/app_lock_service.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mocktail/mocktail.dart';

class _MockLocalAuthentication extends Mock implements LocalAuthentication {}

void main() {
  late _MockLocalAuthentication auth;

  setUp(() {
    auth = _MockLocalAuthentication();
    AppLockGate.auth = auth;
  });

  void stubSupported({required bool supported}) =>
      when(auth.isDeviceSupported).thenAnswer((_) async => supported);

  void stubAuthenticate(Future<bool> Function() answer) => when(
    () => auth.authenticate(
      localizedReason: any(named: 'localizedReason'),
      persistAcrossBackgrounding: any(named: 'persistAcrossBackgrounding'),
    ),
  ).thenAnswer((_) => answer());

  group('outcomeForCode', () {
    test('maps missing hardware and unusable UI to unsupported', () {
      for (final code in [
        LocalAuthExceptionCode.noBiometricHardware,
        LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable,
        LocalAuthExceptionCode.uiUnavailable,
      ]) {
        expect(
          AppLockGate.outcomeForCode(code),
          AppLockAuthOutcome.unsupported,
        );
      }
    });

    test('maps missing enrollment to notEnrolled', () {
      for (final code in [
        LocalAuthExceptionCode.noBiometricsEnrolled,
        LocalAuthExceptionCode.noCredentialsSet,
      ]) {
        expect(
          AppLockGate.outcomeForCode(code),
          AppLockAuthOutcome.notEnrolled,
        );
      }
    });

    test('maps user/system dismissal to canceled', () {
      for (final code in [
        LocalAuthExceptionCode.userCanceled,
        LocalAuthExceptionCode.systemCanceled,
        LocalAuthExceptionCode.timeout,
        LocalAuthExceptionCode.userRequestedFallback,
      ]) {
        expect(AppLockGate.outcomeForCode(code), AppLockAuthOutcome.canceled);
      }
    });

    test('maps lockouts and in-progress to failed', () {
      for (final code in [
        LocalAuthExceptionCode.authInProgress,
        LocalAuthExceptionCode.temporaryLockout,
        LocalAuthExceptionCode.biometricLockout,
      ]) {
        expect(AppLockGate.outcomeForCode(code), AppLockAuthOutcome.failed);
      }
    });

    test('maps device/unknown errors to error', () {
      for (final code in [
        LocalAuthExceptionCode.deviceError,
        LocalAuthExceptionCode.unknownError,
      ]) {
        expect(AppLockGate.outcomeForCode(code), AppLockAuthOutcome.error);
      }
    });
  });

  group('authenticateDetailed', () {
    test('returns unsupported when the device cannot authenticate', () async {
      stubSupported(supported: false);
      expect(
        await AppLockGate.authenticateDetailed('reason'),
        AppLockAuthOutcome.unsupported,
      );
      verifyNever(
        () => auth.authenticate(
          localizedReason: any(named: 'localizedReason'),
          persistAcrossBackgrounding: any(
            named: 'persistAcrossBackgrounding',
          ),
        ),
      );
    });

    test('returns success when authentication passes', () async {
      stubSupported(supported: true);
      stubAuthenticate(() async => true);
      expect(
        await AppLockGate.authenticateDetailed('reason'),
        AppLockAuthOutcome.success,
      );
      expect(await AppLockGate.authenticate('reason'), isTrue);
    });

    test('returns failed when authentication is rejected', () async {
      stubSupported(supported: true);
      stubAuthenticate(() async => false);
      expect(
        await AppLockGate.authenticateDetailed('reason'),
        AppLockAuthOutcome.failed,
      );
      expect(await AppLockGate.authenticate('reason'), isFalse);
    });

    test('surfaces LocalAuthException codes instead of swallowing', () async {
      stubSupported(supported: true);
      stubAuthenticate(
        () async => throw const LocalAuthException(
          code: LocalAuthExceptionCode.noBiometricsEnrolled,
        ),
      );
      expect(
        await AppLockGate.authenticateDetailed('reason'),
        AppLockAuthOutcome.notEnrolled,
      );
    });

    test('returns error for unexpected exceptions', () async {
      stubSupported(supported: true);
      stubAuthenticate(() async => throw StateError('boom'));
      expect(
        await AppLockGate.authenticateDetailed('reason'),
        AppLockAuthOutcome.error,
      );
    });
  });

  group('AppLockEnabled.setEnabled', () {
    late Directory dir;
    late ProviderContainer container;

    setUp(() async {
      dir = Directory.systemTemp.createTempSync('app_lock_test');
      Hive.init(dir.path);
      await Hive.openBox<dynamic>(HiveBoxes.settings);
      container = ProviderContainer();
      addTearDown(container.dispose);
    });

    tearDown(() async {
      await Hive.deleteFromDisk();
      dir.deleteSync(recursive: true);
    });

    test('records the failure reason and stays off when auth fails', () async {
      stubSupported(supported: true);
      stubAuthenticate(
        () async => throw const LocalAuthException(
          code: LocalAuthExceptionCode.noBiometricHardware,
        ),
      );
      final ok = await container
          .read(appLockEnabledProvider.notifier)
          .setEnabled(enabled: true, reason: 'reason');
      expect(ok, isFalse);
      expect(container.read(appLockEnabledProvider), isFalse);
      expect(
        container.read(appLockLastOutcomeProvider),
        AppLockAuthOutcome.unsupported,
      );
      expect(
        Hive.box<dynamic>(HiveBoxes.settings).get('app_lock_enabled'),
        isNull,
      );
    });

    test('enables and persists after successful auth', () async {
      stubSupported(supported: true);
      stubAuthenticate(() async => true);
      final ok = await container
          .read(appLockEnabledProvider.notifier)
          .setEnabled(enabled: true, reason: 'reason');
      expect(ok, isTrue);
      expect(container.read(appLockEnabledProvider), isTrue);
      expect(
        container.read(appLockLastOutcomeProvider),
        AppLockAuthOutcome.success,
      );
      expect(
        Hive.box<dynamic>(HiveBoxes.settings).get('app_lock_enabled'),
        isTrue,
      );
    });

    test('disables without requiring authentication', () async {
      final ok = await container
          .read(appLockEnabledProvider.notifier)
          .setEnabled(enabled: false, reason: 'reason');
      expect(ok, isTrue);
      expect(container.read(appLockEnabledProvider), isFalse);
      verifyNever(auth.isDeviceSupported);
      expect(
        Hive.box<dynamic>(HiveBoxes.settings).get('app_lock_enabled'),
        isFalse,
      );
    });
  });
}
