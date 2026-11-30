import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/main.dart' as app;
import 'package:integration_test/integration_test.dart';

/// End-to-end smoke test: boot the real app on a device/emulator and prove it
/// starts without throwing. This catches the class of failure unit/widget tests
/// can't — a crash in bootstrap (Hive init, Drift migration, plugin setup) only
/// surfaces when the whole app actually starts on a device.
///
/// Deliberately minimal and self-bounded: it does NOT await main() (main runs
/// the app and never returns), pumps a fixed number of frames rather than
/// pumpAndSettle (the app has live poll timers/animations that never settle),
/// and asserts only "started, didn't throw" — no screen-specific taps that
/// would be flaky against session state or the native permission dialog.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the app boots on a device without crashing', (tester) async {
    // Fire-and-forget: awaiting main() would hang the test (it never returns).
    unawaited(app.main());

    // Give bootstrap + the first route a bounded window to come up. Fixed pumps,
    // never pumpAndSettle, so live timers/animations can't hang the test.
    await tester.pump();
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }

    // Nothing threw during boot + first frames, and the app mounted a real UI.
    expect(tester.takeException(), isNull);
    expect(find.byType(MaterialApp), findsWidgets);
  });
}
