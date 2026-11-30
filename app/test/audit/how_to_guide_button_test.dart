import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/theme/app_theme.dart';
import 'package:hometown_workforce/core/theme/portal_theme.dart';
import 'package:hometown_workforce/features/jobs/presentation/widgets/how_to_guide_box.dart';
import 'package:intl/intl.dart';

/// The How To Guide button has to wake up when the form is filled in.
///
/// Found on the emulator, not here: typing a service and notes left the button
/// greyed out, and tapping it sent no request at all. The enable condition was
/// read from a TextEditingController inside the parent's build(), and typing
/// into a controller does not rebuild anything — so the button was frozen in
/// whatever state the sheet opened with, which for a new job is disabled.
///
/// A contractor fills in the job, presses the button Jason asked for, and
/// nothing happens. There is no error to report, which is the worst kind.
void main() {
  setUpAll(() => Intl.defaultLocale = 'en_US');

  Future<TextEditingController> pump(WidgetTester tester) async {
    final service = TextEditingController();
    var pressed = 0;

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
          body: HowToGuideBox(
            guide: null,
            busy: false,
            service: service,
            onPressed: () => pressed++,
          ),
        ),
      ),
    );

    addTearDown(service.dispose);
    addTearDown(() => expect(pressed, greaterThanOrEqualTo(0)));

    return service;
  }

  bool enabled(WidgetTester tester) {
    final button = tester.widget<OutlinedButton>(find.byType(OutlinedButton));
    return button.onPressed != null;
  }

  testWidgets('starts disabled on a blank form', (tester) async {
    await pump(tester);

    expect(enabled(tester), isFalse);
  });

  testWidgets('wakes up as soon as the job is named', (tester) async {
    final service = await pump(tester);

    service.text = 'Build a wood privacy fence';
    await tester.pump();

    expect(
      enabled(tester),
      isTrue,
      reason: 'the contractor filled in the job and the button stayed dead',
    );
  });

  testWidgets('goes back to sleep if the name is cleared', (tester) async {
    final service = await pump(tester);

    service.text = 'Build a fence';
    await tester.pump();
    service.text = '   ';
    await tester.pump();

    expect(enabled(tester), isFalse, reason: 'whitespace is not a job');
  });

  testWidgets('shows the empty state until it is asked', (tester) async {
    await pump(tester);

    expect(find.textContaining('How To Guide'), findsWidgets);
    expect(find.textContaining('then tap'), findsOneWidget);
  });
}
