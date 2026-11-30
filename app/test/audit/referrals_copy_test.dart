import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/config/app_links.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations_en.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations_es.dart';
import 'package:hometown_workforce/core/router/app_router.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/features/auth/presentation/sign_up_page.dart';

class _SignedOut extends IsSignedIn {
  @override
  bool build() => false;
}

class _Onboarded extends OnboardingStatus {
  @override
  bool build() => true;
}

class _ContractorSurface extends ActiveSurface {
  @override
  UserRole build() => UserRole.contractor;
}

ProviderContainer _container() {
  final container = ProviderContainer(
    overrides: [
      isSignedInProvider.overrideWith(_SignedOut.new),
      onboardingStatusProvider.overrideWith(_Onboarded.new),
      activeSurfaceProvider.overrideWith(_ContractorSurface.new),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('referrals copy promises nothing that does not exist', () {
    final en = AppLocalizationsEn();
    final es = AppLocalizationsEs();

    test('no earning promise in EN referrals or paywall perk copy', () {
      final surfaces = [
        en.referralsTitle,
        en.referralsBody,
        en.navReferrals,
        en.paywallPerkReferrals,
      ];
      for (final s in surfaces) {
        expect(s.toLowerCase(), isNot(contains('earn')), reason: s);
        expect(s.toLowerCase(), isNot(contains('reward')), reason: s);
      }
    });

    test('no earning promise in ES referrals or paywall perk copy', () {
      final surfaces = [
        es.referralsTitle,
        es.referralsBody,
        es.navReferrals,
        es.paywallPerkReferrals,
      ];
      for (final s in surfaces) {
        expect(s.toLowerCase(), isNot(contains('gana')), reason: s);
        expect(s.toLowerCase(), isNot(contains('recompensa')), reason: s);
      }
    });

    test('the page copy still invites sharing the code', () {
      expect(en.referralsBody.toLowerCase(), contains('code'));
      expect(es.referralsBody.toLowerCase(), contains('código'));
    });
  });

  group('referral link resolves in-app', () {
    test('the shared link maps to the registered /join route', () {
      final link = Uri.parse(AppLinks.referralLink('HW-TEST'));
      expect(link.queryParameters['ref'], 'HW-TEST');
      expect(link.path, startsWith('/app'));
      expect(link.path.substring('/app'.length), AppRoutes.join.path);
    });

    test('the router matches /join instead of a 404', () {
      final router = _container().read(appRouterProvider);
      final match = router.configuration.findMatch(
        Uri.parse('${AppRoutes.join.path}?ref=HW-TEST'),
      );
      expect(match.isError, isFalse);
    });

    testWidgets('a signed-out invitee opening /join lands on sign-up', (
      tester,
    ) async {
      final container = _container();
      final router = container.read(appRouterProvider);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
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
      router.go('${AppRoutes.join.path}?ref=HW-TEST');
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();

      expect(find.byType(SignUpPage), findsOneWidget);
    });
  });
}
