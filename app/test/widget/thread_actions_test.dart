import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/theme/app_theme.dart';
import 'package:hometown_workforce/core/theme/portal_theme.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/features/messenger/presentation/thread_detail_page.dart';

/// Force Booking goes "up top by turn Ai on and off", where Jason asked for it.
/// As a third app-bar pill it overflowed a 390pt phone by ten pixels — yellow
/// stripes across the top of a real conversation — so it became a full-width
/// bar directly under the header instead. These hold that line.
void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    String title = 'Marcus Hill',
    double width = 390,
  }) async {
    tester.view.physicalSize = Size(width, 844);
    tester.view.devicePixelRatio = 1;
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
          appBar: AppBar(
            title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            actions: [
              IconButton(onPressed: () {}, icon: const Icon(AppIcons.image)),
              AiToggle(active: true, onTap: () {}),
            ],
          ),
          body: Column(children: [child]),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the header and the bar both fit a 390pt phone', (tester) async {
    await pump(tester, ForceBookButton(onTap: () {}));

    expect(
      tester.takeException(),
      isNull,
      reason: 'three actions in the app bar overflowed it by ten pixels',
    );
    expect(find.text('Turn AI Off'), findsOneWidget);
    expect(find.text('Force Booking'), findsOneWidget);
  });

  /// A button that books a job is a worse thing to guess at than one that
  /// pauses a bot, and Jason had to ask for the bot's label by name.
  testWidgets('the bar says what it does, not just what it is called', (
    tester,
  ) async {
    await pump(tester, ForceBookButton(onTap: () {}));

    expect(find.text('Build the job from this conversation'), findsOneWidget);
  });

  testWidgets('it survives a narrow phone and a long name', (tester) async {
    await pump(
      tester,
      ForceBookButton(onTap: () {}),
      title: 'Christopher Vanderbilt-Harrington',
      width: 320,
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping it fires once', (tester) async {
    var taps = 0;
    await pump(tester, ForceBookButton(onTap: () => taps++));

    await tester.tap(find.byType(ForceBookButton));
    await tester.pumpAndSettle();

    expect(taps, 1);
  });
}
