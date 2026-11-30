import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations_en.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/theme/app_theme.dart';
import 'package:hometown_workforce/core/theme/portal_theme.dart';
import 'package:hometown_workforce/features/subscription/presentation/paywall_page.dart';

/// The paywall must stand on its own as a store-compliant subscription screen
/// (Apple 3.1.2) and behave correctly for a brand-new, not-yet-signed-in user.
/// The store SDK stays inert in tests (no keys), so the paywall renders its
/// static-plan fallback plus the full legal footer — exactly the review path.
void main() {
  final l10n = AppLocalizationsEn();

  Future<void> pump(WidgetTester tester, {required bool signedIn}) {
    final router = GoRouter(
      initialLocation: '/paywall',
      routes: [
        GoRoute(path: '/paywall', builder: (_, _) => const PaywallPage()),
        GoRoute(
          path: '/auth/sign-in',
          builder: (_, _) => const Scaffold(body: Text('SIGN IN')),
        ),
      ],
    );
    return tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          isSignedInProvider.overrideWithValue(signedIn),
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

  // The store SDK spinner never settles in tests (no plugin), so pump bounded
  // frames instead of pumpAndSettle. The legal footer renders outside the
  // packages loader, so it's present regardless of the offering state.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('shows the store-required footer: restore, code, legal, terms', (
    tester,
  ) async {
    await pump(tester, signedIn: true);
    await settle(tester);

    expect(find.text(l10n.paywallRestore), findsOneWidget);
    expect(find.text(l10n.paywallHaveCode), findsOneWidget);
    expect(find.text(l10n.legalTerms), findsOneWidget);
    expect(find.text(l10n.legalPrivacy), findsOneWidget);
    // The full auto-renew disclosure paragraph, not just scattered facts.
    expect(find.text(l10n.paywallLegalDisclosure), findsOneWidget);
  });

  testWidgets('a not-signed-in user tapping "Have a code?" goes to sign-in', (
    tester,
  ) async {
    // Brand-new user: reached the paywall from the settings card before making
    // an account. Redeeming hits an authed endpoint, so it must route to
    // sign-in instead of firing a request that would 401.
    await pump(tester, signedIn: false);
    await settle(tester);

    await tester.tap(find.text(l10n.paywallHaveCode));
    await settle(tester);

    expect(find.text('SIGN IN'), findsOneWidget);
  });
}
