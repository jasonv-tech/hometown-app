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
import 'package:purchases_flutter/purchases_flutter.dart';

/// Workforce is sold monthly or yearly from 1.4.29 (offering `plans_v2`);
/// Pro only monthly. Older offerings have no yearly package, and the paywall
/// must not offer a choice it cannot sell.
void main() {
  final l10n = AppLocalizationsEn();

  Package package(
    String id,
    String productId,
    double price,
    String priceString,
    String period, {
    String? perMonth,
  }) => Package(
    id,
    PackageType.custom,
    StoreProduct(
      productId,
      'description',
      'title',
      price,
      priceString,
      'USD',
      subscriptionPeriod: period,
      pricePerMonthString: perMonth,
    ),
    const PresentedOfferingContext('plans_v2', null, null),
  );

  final pro = package('pro_monthly', 'htw_pro_monthly', 9.99, r'$9.99', 'P1M');
  final workforceMonthly = package(
    'workforce_monthly',
    'htw_workforce_monthly',
    24.99,
    r'$24.99',
    'P1M',
  );
  final workforceYearly = package(
    'workforce_yearly',
    'htw_workforce_yearly',
    239.99,
    r'$239.99',
    'P1Y',
    perMonth: r'$20.00',
  );

  Future<void> pump(
    WidgetTester tester,
    List<Package> packages, {
    PaywallIntent intent = PaywallIntent.tier1,
  }) async {
    final router = GoRouter(
      initialLocation: '/paywall',
      routes: [
        GoRoute(
          path: '/paywall',
          builder: (_, _) => PaywallPage(intent: intent),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          isSignedInProvider.overrideWithValue(true),
          paywallPackagesProvider.overrideWith((ref) async => packages),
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
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  List<Package> all() => [pro, workforceMonthly, workforceYearly];

  testWidgets(
    'Workforce comes monthly or yearly, and yearly says what it saves',
    (
      tester,
    ) async {
      await pump(tester, all(), intent: PaywallIntent.tier2);

      expect(find.text(l10n.paywallMonthly), findsOneWidget);
      expect(find.text(l10n.paywallYearly), findsOneWidget);
      expect(find.text(l10n.paywallYearlySave(20)), findsOneWidget);
      expect(find.text(l10n.paywallYearlyPerMonth(r'$20.00')), findsOneWidget);
      // Monthly until the user picks yearly: nobody is charged $239.99 after
      // the trial without having chosen it.
      expect(
        find.text('\$24.99 · ${l10n.paywallAutoRenew}'),
        findsOneWidget,
      );

      await tester.tap(find.text(l10n.paywallYearly));
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.text('\$239.99 · ${l10n.paywallAutoRenewYearly}'),
        findsOneWidget,
      );
    },
  );

  testWidgets('Pro is only monthly; picking Workforce brings the choice', (
    tester,
  ) async {
    await pump(tester, all());

    expect(find.text('\$9.99 · ${l10n.paywallAutoRenew}'), findsOneWidget);
    expect(find.text(l10n.paywallYearly), findsNothing);

    await tester.tap(find.text(l10n.paywallTierWorkforce).first);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(l10n.paywallYearly), findsOneWidget);
    expect(
      find.text('\$24.99 · ${l10n.paywallAutoRenew}'),
      findsOneWidget,
    );
  });

  testWidgets('an offering without the yearly package offers no choice', (
    tester,
  ) async {
    await pump(tester, [pro, workforceMonthly], intent: PaywallIntent.tier2);

    expect(find.text(l10n.paywallYearly), findsNothing);
    expect(
      find.text('\$24.99 · ${l10n.paywallAutoRenew}'),
      findsOneWidget,
    );
  });
}
