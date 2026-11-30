import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/services/connectivity_service.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/features/verification/data/verification_repository.dart';
import 'package:hometown_workforce/features/verification/presentation/steps/verification_draft.dart';
import 'package:hometown_workforce/features/verification/presentation/verification_wizard.dart';

import '../helpers/pump_app.dart';

class _FakeVerificationRepository implements VerificationRepository {
  _FakeVerificationRepository(this._results);

  final List<Result<Unit>> _results;
  int submitCalls = 0;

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
  }) async {
    submitCalls++;
    return _results.removeAt(0);
  }

  @override
  Future<Result<Unit>> smsOptIn({
    required String phone,
    required bool consent,
  }) async => const Success(unit);

  @override
  Future<Result<String>> status() async => const Success('pending');
}

VerificationDraft _completeDraft() => VerificationDraft()
  ..businessName = 'Acme Plumbing'
  ..serviceAreaZip = '78701'
  ..idFrontPath = '/tmp/front.jpg'
  ..idBackPath = '/tmp/back.jpg'
  ..selfiePath = '/tmp/selfie.jpg'
  ..agreedTerms = true
  ..agreed10dlc = true;

Future<void> _pumpWizard(
  WidgetTester tester,
  _FakeVerificationRepository repo,
  VerificationDraft draft,
) async {
  await tester.pumpApp(
    VerificationWizard(initialDraft: draft, initialIndex: 3),
    overrides: [
      isSignedInProvider.overrideWithValue(true),
      isOnlineProvider.overrideWithValue(true),
      verificationRepositoryProvider.overrideWithValue(repo),
    ],
  );
}

void main() {
  const submittedTitle = 'Application submitted';
  const failedBanner =
      "We couldn't submit your application. Check your connection and try "
      'again.';

  testWidgets('failed submit stays on the step with an error banner '
      'and a retry button', (tester) async {
    final repo = _FakeVerificationRepository([
      const Fail(Failure.offline()),
    ]);
    await _pumpWizard(tester, repo, _completeDraft());

    await tester.tap(find.text('Submit application'));
    await tester.pumpAndSettle();

    expect(find.text(submittedTitle), findsNothing);
    expect(find.text(failedBanner), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(repo.submitCalls, 1);
  });

  testWidgets('retry after a failure submits again and only advances '
      'on success', (tester) async {
    final repo = _FakeVerificationRepository([
      const Fail(Failure.offline()),
      const Success(unit),
    ]);
    await _pumpWizard(tester, repo, _completeDraft());

    await tester.tap(find.text('Submit application'));
    await tester.pumpAndSettle();
    expect(find.text(failedBanner), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(repo.submitCalls, 2);
    expect(find.text(submittedTitle), findsOneWidget);
    expect(find.text(failedBanner), findsNothing);
  });

  testWidgets('successful submit advances to the submitted step',
      (tester) async {
    final repo = _FakeVerificationRepository([const Success(unit)]);
    await _pumpWizard(tester, repo, _completeDraft());

    await tester.tap(find.text('Submit application'));
    await tester.pumpAndSettle();

    expect(repo.submitCalls, 1);
    expect(find.text(submittedTitle), findsOneWidget);
    expect(find.text(failedBanner), findsNothing);
  });
}
