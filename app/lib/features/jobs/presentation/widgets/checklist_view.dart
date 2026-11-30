import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/photo_viewer.dart';
import 'package:hometown_workforce/features/jobs/data/job_task.dart';
import 'package:hometown_workforce/features/jobs/presentation/widgets/job_photo_image.dart';

/// Read-and-check view of a job's punch list on the detail screen, grouped by
/// room. The contractor ticks items off here — [onToggle] fires with the task
/// whose done state flipped, and the host persists it. A progress line ("3/8")
/// tells them at a glance how far along the job is.
class ChecklistView extends StatelessWidget {
  const ChecklistView({
    required this.tasks,
    required this.onToggle,
    super.key,
  });

  final List<JobTask> tasks;
  final ValueChanged<JobTask> onToggle;

  @override
  Widget build(BuildContext context) {
    // Preserve list order while grouping: sections appear in the order their
    // first task does, so the display matches how the contractor built it.
    final sections = <String?, List<JobTask>>{};
    for (final task in tasks) {
      sections.putIfAbsent(task.section, () => []).add(task);
    }

    final done = tasks.where((t) => t.done).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tasks.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: LabelText.s(
              '$done / ${tasks.length}',
              color: context.colors.onSurfaceVariant,
            ),
          ),
        for (final entry in sections.entries) ...[
          if (entry.key case final section?) ...[
            Padding(
              padding: const EdgeInsets.only(top: Sp.s8, bottom: Sp.s4),
              child: LabelText.s(section, uppercase: true),
            ),
          ],
          for (final task in entry.value)
            _TaskTile(task: task, onToggle: () => onToggle(task)),
        ],
      ],
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.task, required this.onToggle});

  final JobTask task;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Sp.s4),
        child: Row(
          children: [
            Checkbox(value: task.done, onChanged: (_) => onToggle()),
            Expanded(
              child: BodyText.m(
                task.title,
                color: task.done
                    ? context.colors.onSurface.withValues(alpha: 0.5)
                    : null,
              ),
            ),
            if (task.photo case final photo?) ...[
              const SizedBox(width: Sp.s8),
              JobPhotoThumb(
                path: photo,
                size: 40,
                onTap: () => PhotoViewer.show(
                  context,
                  [jobPhotoProvider(photo)],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
