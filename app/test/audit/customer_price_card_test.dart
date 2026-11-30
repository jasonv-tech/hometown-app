import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/theme/app_theme.dart';
import 'package:hometown_workforce/core/theme/portal_theme.dart';
import 'package:hometown_workforce/features/estimates/presentation/widgets/customer_price_card.dart';
import 'package:intl/intl.dart';

/// The two prices a customer chooses between.
///
/// Jason, 19 Aug 2026: "the consumer would just see a price minus materials and
/// another with materials plus the 10% pick up mark up."
///
/// Both have to be readable at once — the whole point is the comparison — and
/// on the narrowest phone the app supports, which is where the last version of
/// this layout lost ten pixels and clipped the number.
void main() {
  setUpAll(() => Intl.defaultLocale = 'en_US');

  Future<void> pump(
    WidgetTester tester, {
    double width = 390,
    double markup = 0.10,
  }) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(PortalTheme.contractor),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: CustomerPriceCard(
              laborOnlyMin: 288,
              laborOnlyMax: 368,
              withMaterialsMin: 486,
              withMaterialsMax: 621,
              markupPct: markup,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('both prices are on screen at the same time', (tester) async {
    await pump(tester);

    expect(find.textContaining('288'), findsOneWidget);
    expect(find.textContaining('486'), findsOneWidget);
  });

  testWidgets('the note says what the difference actually is', (tester) async {
    await pump(tester);

    expect(find.textContaining('10%'), findsOneWidget);
  });

  testWidgets('a different markup is stated, not assumed', (tester) async {
    await pump(tester, markup: 0.15);

    expect(find.textContaining('15%'), findsOneWidget);
    expect(find.textContaining('10%'), findsNothing);
  });

  testWidgets('nothing overflows on the narrowest phone', (tester) async {
    // 320pt is an iPhone SE 1st gen. The Force Booking bar in the app bar
    // overflowed by ten pixels at 390 and it took a test at that width to see
    // it, so this one starts narrower than anything real.
    await pump(tester, width: 320);

    expect(tester.takeException(), isNull);
  });
}
