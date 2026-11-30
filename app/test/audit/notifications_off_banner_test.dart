import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/features/notifications/presentation/notifications_off_banner.dart';

/// A contractor whose notifications are off hears nothing and is told nothing.
/// The OS only ever prompts once, so the app has to say it out loud.
void main() {
  Future<void> pump(WidgetTester tester, {required bool? granted}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationPermissionProvider.overrideWith(
            () => _FakePermission(granted),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: NotificationsOffBanner()),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('warns, and offers a way back, when notifications are off', (
    tester,
  ) async {
    await pump(tester, granted: false);

    expect(find.textContaining("won't hear"), findsOneWidget);
    expect(find.text('Turn on'), findsOneWidget);
  });

  testWidgets('stays out of the way when notifications are on', (tester) async {
    await pump(tester, granted: true);

    expect(find.text('Turn on'), findsNothing);
  });

  testWidgets('says nothing until the permission is known', (tester) async {
    await pump(tester, granted: null);

    expect(find.text('Turn on'), findsNothing);
  });
}

class _FakePermission extends NotificationPermission {
  _FakePermission(this._granted);

  final bool? _granted;

  @override
  Future<bool> build() async {
    if (_granted == null) {
      // Never completes: the "still checking" state.
      return Completer<bool>().future;
    }
    return _granted;
  }
}
