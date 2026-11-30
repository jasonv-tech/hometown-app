import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/theme/app_theme.dart';
import 'package:hometown_workforce/core/theme/portal_theme.dart';
import 'package:hometown_workforce/features/ai_estimator/data/estimator_repository.dart';
import 'package:hometown_workforce/features/ai_estimator/domain/estimate_draft.dart';
import 'package:hometown_workforce/features/ai_estimator/presentation/new_estimate_page.dart';
import 'package:hometown_workforce/features/onboarding/data/onboarding_prefs.dart';
import 'package:hometown_workforce/features/subscription/data/entitlements_controller.dart';

/// Jason kept getting "you don't have access" dead-ends. When the estimator
/// returns 403 (the client thinks it's premium but the server disagrees), the
/// screen must send the user to the paywall, not throw a red error at them.
class _ForbiddenEstimator implements EstimatorRepository {
  @override
  Future<Result<EstimateDraft>> analyze({
    required List<String> photoPaths,
    String? note,
    int? customerId,
    double? hourlyRate,
  }) async =>
      const Fail(Failure.forbidden(message: 'subscription_required'));

  @override
  Future<Result<EstimateDraft>> analyzeText({
    required String description,
    int? customerId,
    double? hourlyRate,
  }) async =>
      const Fail(Failure.forbidden(message: 'subscription_required'));
}

void main() {
  Future<void> pump(WidgetTester tester) {
    final router = GoRouter(
      initialLocation: '/estimate/new',
      routes: [
        GoRoute(
          path: '/estimate/new',
          builder: (_, _) => const NewEstimatePage(),
        ),
        GoRoute(
          path: '/paywall',
          builder: (_, _) => const Scaffold(body: Text('PAYWALL')),
        ),
      ],
    );
    return tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          // Client-side gate passes (signed in + premium) so the estimator
          // form shows; the server is the one that says no.
          isSignedInProvider.overrideWithValue(true),
          hasTier1Provider.overrideWithValue(true),
          defaultHourlyRateProvider.overrideWithValue(60),
          estimatorRepositoryProvider.overrideWithValue(_ForbiddenEstimator()),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(PortalTheme.contractor),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
  }

  testWidgets('a 403 from the estimator routes to the paywall, not an error', (
    tester,
  ) async {
    await pump(tester);
    await tester.pumpAndSettle();

    // Describe tab → type a job → Get estimate.
    await tester.tap(find.text('Describe'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Add a 220 line');
    await tester.tap(find.text('Get estimate'));
    await tester.pumpAndSettle();

    // Landed on the paywall, no red "no access" toast.
    expect(find.text('PAYWALL'), findsOneWidget);
  });
}
