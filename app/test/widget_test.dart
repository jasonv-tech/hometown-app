import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/features/onboarding/presentation/widgets/role_card.dart';

import 'helpers/pump_app.dart';

void main() {
  group('design system', () {
    testWidgets('EmptyStateView renders its copy and fires its CTA', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpApp(
        EmptyStateView(
          icon: AppIcons.job,
          title: 'No jobs yet',
          message: 'Create one to get started.',
          actionLabel: 'New job',
          onAction: () => tapped = true,
        ),
      );

      expect(find.text('No jobs yet'), findsOneWidget);
      expect(find.text('Create one to get started.'), findsOneWidget);

      await tester.tap(find.text('New job'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('RoleCard reports selection on tap', (tester) async {
      var selected = false;
      await tester.pumpApp(
        RoleCard(
          icon: AppIcons.job,
          title: 'I work in home services',
          subtitle: 'Plumbing, cleaning, lawn care, and more',
          selected: false,
          onTap: () => selected = true,
        ),
      );

      expect(find.text('I work in home services'), findsOneWidget);
      await tester.tap(find.byType(InkWell));
      await tester.pump();
      expect(selected, isTrue);
    });
  });
}
