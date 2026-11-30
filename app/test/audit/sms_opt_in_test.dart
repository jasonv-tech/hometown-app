import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/features/verification/data/verification_repository.dart';
import 'package:hometown_workforce/features/verification/presentation/sms_opt_in_page.dart';

import '../helpers/pump_app.dart';

class _FakeVerificationRepository implements VerificationRepository {
  _FakeVerificationRepository(this._results);

  final List<Result<Unit>> _results;
  int optInCalls = 0;
  String? lastPhone;
  bool? lastConsent;

  @override
  Future<Result<Unit>> smsOptIn({
    required String phone,
    required bool consent,
  }) async {
    optInCalls++;
    lastPhone = phone;
    lastConsent = consent;
    return _results.removeAt(0);
  }

  @override
  Future<Result<Unit>> submit({
    required String businessName,
    required String serviceAreaZip,
    required int serviceRadiusMi,
    required String idFrontPath,
    required String idBackPath,
    required String selfiePath,
    required bool agreed,
    String? ein,
    List<String> portfolioPaths = const [],
  }) async => const Success(unit);

  @override
  Future<Result<String>> status() async => const Success('pending');
}

Future<void> _pumpPage(
  WidgetTester tester,
  _FakeVerificationRepository repo,
) async {
  await tester.pumpApp(
    const SmsOptInPage(),
    overrides: [verificationRepositoryProvider.overrideWithValue(repo)],
  );
}

void main() {
  const submitLabel = 'Sign up for SMS updates';
  const doneText = "You're signed up for SMS updates.";
  const errorText =
      "We couldn't save your SMS sign-up. Check your connection and try "
      'again.';

  Finder submitButton() =>
      find.widgetWithText(FilledButton, submitLabel);

  testWidgets('submit stays disabled until phone and consent are given',
      (tester) async {
    final repo = _FakeVerificationRepository([]);
    await _pumpPage(tester, repo);

    expect(tester.widget<FilledButton>(submitButton()).enabled, isFalse);

    await tester.enterText(find.byType(TextField), '(312) 555-0142');
    await tester.pump();
    expect(tester.widget<FilledButton>(submitButton()).enabled, isFalse);

    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    expect(tester.widget<FilledButton>(submitButton()).enabled, isTrue);
    expect(repo.optInCalls, 0);
  });

  testWidgets('successful submit calls the API once and shows confirmation',
      (tester) async {
    final repo = _FakeVerificationRepository([const Success(unit)]);
    await _pumpPage(tester, repo);

    await tester.enterText(find.byType(TextField), '(312) 555-0142');
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.ensureVisible(submitButton());
    await tester.tap(submitButton());
    await tester.pumpAndSettle();

    expect(repo.optInCalls, 1);
    expect(repo.lastPhone, '(312) 555-0142');
    expect(repo.lastConsent, isTrue);
    expect(find.text(doneText), findsWidgets);
    expect(submitButton(), findsNothing);
  });

  testWidgets('failed submit shows an error and keeps the form for retry',
      (tester) async {
    final repo = _FakeVerificationRepository([
      const Fail(Failure.offline()),
    ]);
    await _pumpPage(tester, repo);

    await tester.enterText(find.byType(TextField), '(312) 555-0142');
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.ensureVisible(submitButton());
    await tester.tap(submitButton());
    await tester.pumpAndSettle();

    expect(repo.optInCalls, 1);
    expect(find.text(errorText), findsOneWidget);
    expect(find.text(doneText), findsNothing);
    expect(submitButton(), findsOneWidget);
  });
}
