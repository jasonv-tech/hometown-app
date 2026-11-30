import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/widgets/app_form_sheet.dart';

/// "Create new job" opened as a tiny window.
///
/// Jason, 19 Aug 2026, on a large device. Reproduced on a 1280x800 tablet: a
/// bottom sheet is sized by what the keyboard leaves above it and Material
/// caps it at 640dp wide, so the form rendered as a narrow box adrift in the
/// middle with two thirds of the screen left grey — and once the keyboard
/// opened, barely one field was visible.
///
/// The first attempt at a fix swapped in a centred dialog with a 320dp
/// minimum height. On a phone turned sideways there is no 320dp to give: the
/// screen is 411dp tall and the keyboard takes most of it, and the emulator
/// showed Flutter's own "OVERFLOWED BY 138" stripe. Short screens need a full
/// page, not a smaller box. These sizes are the three real devices.
void main() {
  group('presentation follows the screen', () {
    test('a phone held upright keeps the bottom sheet', () {
      // Pixel-class phone, portrait. The overwhelming majority of sessions,
      // and the one shape that was never broken.
      expect(
        AppFormSheet.variantFor(const Size(411, 914)),
        FormSheetVariant.sheet,
      );
    });

    test('a tablet gets a centred dialog', () {
      // 2560x1600 at 320dpi — the emulator the bug was reproduced on.
      expect(
        AppFormSheet.variantFor(const Size(1280, 800)),
        FormSheetVariant.dialog,
      );
    });

    test("Jason's own device gets a dialog, with room to spare", () {
      // 1812x2176 at ~408dpi, measured off his screenshot: about 711x853dp.
      // The first version of this used a 700dp threshold, which cleared his
      // device by eleven points. A neighbouring phone at 690dp would have
      // stayed broken, so the number now matches the one the app already uses
      // to decide a screen deserves a side rail.
      expect(
        AppFormSheet.variantFor(const Size(711, 853)),
        FormSheetVariant.dialog,
      );
    });

    test('the breakpoint agrees with the one that draws the side rail', () {
      // BottomNavShell swaps the bottom bar for a rail at >= 600dp. If these
      // two ever disagree, some screen gets a rail and a bottom sheet at the
      // same time, which is the combination that reads as a narrow strip.
      expect(AppFormSheet.wideBreakpoint, 600);
      expect(
        AppFormSheet.variantFor(const Size(600, 900)),
        FormSheetVariant.dialog,
      );
      expect(
        AppFormSheet.variantFor(const Size(599, 900)),
        FormSheetVariant.sheet,
      );
    });

    test('a phone turned sideways gets a full page', () {
      // Same phone as the first test, rotated. Wide enough to qualify as a
      // dialog on width alone, which is the trap: height has to win.
      expect(
        AppFormSheet.variantFor(const Size(914, 411)),
        FormSheetVariant.fullScreen,
      );
    });

    test('a tablet turned sideways is still roomy enough for a dialog', () {
      expect(
        AppFormSheet.variantFor(const Size(800, 1280)),
        FormSheetVariant.dialog,
      );
    });

    test('height is judged before width, always', () {
      // A very wide but short window must never be handed a floating box.
      expect(
        AppFormSheet.variantFor(const Size(1600, 420)),
        FormSheetVariant.fullScreen,
      );
    });

    test('a small phone is still a sheet', () {
      expect(
        AppFormSheet.variantFor(const Size(360, 640)),
        FormSheetVariant.sheet,
      );
    });
  });

  group('it renders without overflowing', () {
    /// A form tall enough to need scrolling in every variant — the condition
    /// that produced the overflow.
    Widget tallForm() => Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        14,
        (i) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: TextField(decoration: InputDecoration(labelText: 'Field $i')),
        ),
      ),
    );

    Future<void> openAndCheck(
      WidgetTester tester,
      Size size, {
      required double keyboard,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => AppFormSheet.show<void>(
                    context,
                    title: 'New job',
                    child: tallForm(),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('New job'), findsWidgets, reason: 'size $size');
      expect(tester.takeException(), isNull, reason: 'size $size, no keyboard');

      // Now the keyboard. This is the moment the dialog overflowed: the user
      // taps the first field and the usable height collapses.
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await tester.pumpAndSettle();

      expect(
        tester.takeException(),
        isNull,
        reason: 'size $size with a ${keyboard}px keyboard',
      );
    }

    testWidgets('phone upright', (tester) async {
      await openAndCheck(tester, const Size(411, 914), keyboard: 320);
    });

    testWidgets('tablet', (tester) async {
      await openAndCheck(tester, const Size(1280, 800), keyboard: 330);
    });

    testWidgets('phone sideways — the one that overflowed', (tester) async {
      await openAndCheck(tester, const Size(914, 411), keyboard: 230);
    });
  });
}
