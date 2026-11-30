import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/theme/app_theme.dart';
import 'package:hometown_workforce/core/theme/portal_theme.dart';
import 'package:hometown_workforce/core/widgets/app_form_sheet.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';

/// Jason, 11 October: "I cant reschedule jobs." Edit job refused the new time
/// and said why in a snackbar, which belongs to the page under the form, so
/// it was drawn behind it. His screenshot shows a red sliver below the sheet
/// and a Save button that seemed to do nothing, four times.
void main() {
  const reason = 'That’s outside your working hours.';

  Future<void> openFormAndSave(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(PortalTheme.contractor),
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => AppFormSheet.show<void>(
                  context,
                  title: 'Edit job',
                  child: Builder(
                    builder: (sheet) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < 12; i++)
                          const SizedBox(height: 60, child: Text('Field')),
                        FilledButton(
                          onPressed: () =>
                              AppSnackBar.show(sheet, reason, isError: true),
                          child: const Text('Save'),
                        ),
                      ],
                    ),
                  ),
                ),
                child: const Text('Edit job'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Edit job'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('on a phone the reason shows above the bottom sheet', (
    tester,
  ) async {
    await openFormAndSave(tester, const Size(411, 914));

    expect(find.text(reason).hitTestable(), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text(reason), findsNothing, reason: 'it goes away by itself');
  });

  testWidgets("on Jason's device the reason shows above the dialog", (
    tester,
  ) async {
    await openFormAndSave(tester, const Size(711, 853));

    expect(find.text(reason).hitTestable(), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('a page with no form keeps the ordinary snackbar', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(PortalTheme.contractor),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => AppSnackBar.show(context, reason, isError: true),
              child: const Text('Go'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Go'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SnackBar), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });
}
