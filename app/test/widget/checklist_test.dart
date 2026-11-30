import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/features/jobs/data/job_task.dart';
import 'package:hometown_workforce/features/jobs/presentation/widgets/checklist_editor.dart';
import 'package:hometown_workforce/features/jobs/presentation/widgets/checklist_view.dart';

import '../helpers/pump_app.dart';

/// The editor is where the punch list is built and the view is where it's
/// checked off — the two ends of Jason's feature. These cover the plain-code
/// paths (add/type/toggle/delete, group-by-room, tap-to-check) so a device
/// pass only has to confirm feel, not correctness.
void main() {
  group('ChecklistEditor', () {
    testWidgets('adding a task then typing a title emits it upward', (
      tester,
    ) async {
      var latest = <JobTask>[];
      await tester.pumpApp(
        ChecklistEditor(value: const [], onChanged: (v) => latest = v),
      );

      await tester.tap(find.text('Add task'));
      await tester.pump();
      expect(latest, hasLength(1));

      await tester.enterText(find.byType(TextField).first, 'Patch drywall');
      await tester.pump();
      expect(latest.single.title, 'Patch drywall');
    });

    testWidgets('checking the box marks the task done', (tester) async {
      var latest = <JobTask>[];
      await tester.pumpApp(
        ChecklistEditor(
          value: const [JobTask(id: 'a', title: 'Caulk tub')],
          onChanged: (v) => latest = v,
        ),
      );

      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      expect(latest.single.done, isTrue);
    });

    testWidgets('deleting a task removes it', (tester) async {
      var latest = <JobTask>[
        const JobTask(id: 'a', title: 'Only task'),
      ];
      await tester.pumpApp(
        ChecklistEditor(value: latest, onChanged: (v) => latest = v),
      );

      // With no photo, the only Icons.close in the row is the delete button.
      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();
      expect(latest, isEmpty);
    });
  });

  group('ChecklistView', () {
    testWidgets('groups tasks by room and shows progress', (tester) async {
      await tester.pumpApp(
        ChecklistView(
          tasks: const [
            JobTask(id: 'a', title: 'Patch drywall', section: 'Kitchen'),
            JobTask(id: 'b', title: 'Caulk tub', section: 'Bathroom', done: true),
          ],
          onToggle: (_) {},
        ),
      );

      expect(find.text('KITCHEN'), findsOneWidget);
      expect(find.text('BATHROOM'), findsOneWidget);
      expect(find.text('1 / 2'), findsOneWidget);
    });

    testWidgets('tapping a row toggles that task', (tester) async {
      JobTask? toggled;
      await tester.pumpApp(
        ChecklistView(
          tasks: const [JobTask(id: 'a', title: 'Caulk tub')],
          onToggle: (t) => toggled = t,
        ),
      );

      await tester.tap(find.text('Caulk tub'));
      await tester.pump();
      expect(toggled?.id, 'a');
    });
  });
}
