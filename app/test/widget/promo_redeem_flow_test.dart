import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations_en.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/theme/app_theme.dart';
import 'package:hometown_workforce/core/theme/portal_theme.dart';
import 'package:hometown_workforce/features/subscription/presentation/widgets/promo_redeem.dart';

/// The shared redeem flow guards on sign-in before hitting the authed endpoint.
/// The not-signed-in → sign-in path is covered by paywall_compliance_test; here
/// we prove the signed-in path opens the code sheet.
void main() {
  final l10n = AppLocalizationsEn();

  Future<void> pump(WidgetTester tester, {required bool signedIn}) {
    return tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[isSignedInProvider.overrideWithValue(signedIn)],
        child: MaterialApp(
          theme: AppTheme.light(PortalTheme.contractor),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Consumer(
            builder: (context, ref, _) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => showPromoRedeemFlow(context, ref),
                  child: const Text('redeem'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('a signed-in user gets the code entry sheet', (tester) async {
    await pump(tester, signedIn: true);
    await tester.tap(find.text('redeem'));
    await tester.pumpAndSettle();

    // The bottom sheet with the code field is up (not a sign-in redirect).
    expect(find.text(l10n.promoRedeemTitle), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });
}
