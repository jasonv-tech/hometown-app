import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/photo_viewer.dart';
import 'package:hometown_workforce/features/jobs/data/job_task.dart';
import 'package:hometown_workforce/features/jobs/presentation/widgets/job_photo_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

/// Build and edit a job's punch list. Add, remove, reorder, rename, mark done,
/// give each task a room and a photo. Controlled: it renders [value] and calls
/// [onChanged] with a new list on every edit, so the host sheet owns the tasks
/// and passes them straight to the repository on save.
///
/// The contractor's own app is the only place with this editor, which is what
/// makes "only the contractor checks tasks off" true by construction.
class ChecklistEditor extends StatefulWidget {
  const ChecklistEditor({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final List<JobTask> value;
  final ValueChanged<List<JobTask>> onChanged;

  @override
  State<ChecklistEditor> createState() => _ChecklistEditorState();
}

class _ChecklistEditorState extends State<ChecklistEditor> {
  static const _uuid = Uuid();
  final _picker = ImagePicker();

  late List<JobTask> _tasks = [...widget.value];
  final _titleControllers = <String, TextEditingController>{};
  final _sectionControllers = <String, TextEditingController>{};

  @override
  void didUpdateWidget(ChecklistEditor old) {
    super.didUpdateWidget(old);
    // Adopt an externally-replaced list (e.g. the AI populating tasks) but stay
    // out of the way of in-place typing: only the set of ids changing means the
    // list was swapped from outside, never a title edit.
    final incoming = widget.value.map((t) => t.id).toSet();
    final current = _tasks.map((t) => t.id).toSet();
    if (incoming.length != current.length ||
        !incoming.containsAll(current)) {
      _tasks = [...widget.value];
      _disposeOrphanControllers();
    }
  }

  @override
  void dispose() {
    for (final c in _titleControllers.values) {
      c.dispose();
    }
    for (final c in _sectionControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _title(JobTask t) => _controllerFor(
        _titleControllers,
        t.id,
        t.title,
      );

  TextEditingController _section(JobTask t) => _controllerFor(
        _sectionControllers,
        t.id,
        t.section ?? '',
      );

  TextEditingController _controllerFor(
    Map<String, TextEditingController> cache,
    String id,
    String initial,
  ) =>
      cache.putIfAbsent(id, () => TextEditingController(text: initial));

  void _disposeOrphanControllers() {
    final live = _tasks.map((t) => t.id).toSet();
    for (final cache in [_titleControllers, _sectionControllers]) {
      cache.keys
          .where((id) => !live.contains(id))
          .toList()
          .forEach((id) => cache.remove(id)?.dispose());
    }
  }

  void _emit() => widget.onChanged([..._tasks]);

  void _replace(int index, JobTask task) {
    setState(() => _tasks[index] = task);
    _emit();
  }

  void _add() {
    // Seed a new task under the last-used room so a long list for one room
    // stays in that room without retyping it.
    final lastSection = _tasks.isEmpty ? null : _tasks.last.section;
    final task = JobTask(id: _uuid.v4(), title: '', section: lastSection);
    setState(() => _tasks.add(task));
    _emit();
  }

  void _removeAt(int index) {
    final removed = _tasks[index];
    setState(() => _tasks.removeAt(index));
    _titleControllers.remove(removed.id)?.dispose();
    _sectionControllers.remove(removed.id)?.dispose();
    _emit();
  }

  void _reorder(int oldIndex, int newIndex) {
    setState(() {
      final i = newIndex > oldIndex ? newIndex - 1 : newIndex;
      _tasks.insert(i, _tasks.removeAt(oldIndex));
    });
    _emit();
  }

  Future<void> _pickPhoto(int index) async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 80,
    );
    if (picked == null) return;
    _replace(index, _tasks[index].copyWith(photo: picked.path));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabelText.s(l10n.jobTasks, uppercase: true),
        const SizedBox(height: Sp.s6),
        if (_tasks.isEmpty)
          BodyText.s(l10n.jobTasksEmpty, muted: true)
        else
          ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            onReorder: _reorder,
            children: [
              for (var i = 0; i < _tasks.length; i++)
                _TaskRow(
                  key: ValueKey(_tasks[i].id),
                  index: i,
                  task: _tasks[i],
                  titleController: _title(_tasks[i]),
                  sectionController: _section(_tasks[i]),
                  onToggle: () => _replace(
                    i,
                    _tasks[i].copyWith(done: !_tasks[i].done),
                  ),
                  onTitle: (v) => _replace(i, _tasks[i].copyWith(title: v)),
                  onSection: (v) => _replace(
                    i,
                    _tasks[i].copyWith(section: v.trim().isEmpty ? null : v.trim()),
                  ),
                  onPickPhoto: () => unawaited(_pickPhoto(i)),
                  onRemovePhoto: () =>
                      _replace(i, _tasks[i].copyWith(photo: null)),
                  onDelete: () => _removeAt(i),
                ),
            ],
          ),
        const SizedBox(height: Sp.s8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _add,
            icon: const Icon(AppIcons.add, size: 18),
            label: Text(l10n.taskAdd),
          ),
        ),
      ],
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.index,
    required this.task,
    required this.titleController,
    required this.sectionController,
    required this.onToggle,
    required this.onTitle,
    required this.onSection,
    required this.onPickPhoto,
    required this.onRemovePhoto,
    required this.onDelete,
    super.key,
  });

  final int index;
  final JobTask task;
  final TextEditingController titleController;
  final TextEditingController sectionController;
  final VoidCallback onToggle;
  final ValueChanged<String> onTitle;
  final ValueChanged<String> onSection;
  final VoidCallback onPickPhoto;
  final VoidCallback onRemovePhoto;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Sp.s4),
      child: Row(
        children: [
          Checkbox(
            value: task.done,
            onChanged: (_) => onToggle(),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: titleController,
                  onChanged: onTitle,
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: l10n.taskTitleHint,
                  ),
                ),
                TextField(
                  controller: sectionController,
                  onChanged: onSection,
                  style: context.textStyles.bodySmall,
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: l10n.taskRoomHint,
                    prefixIcon: Icon(AppIcons.mapPin, size: 14,
                        color: context.colors.onSurfaceVariant),
                    prefixIconConstraints:
                        const BoxConstraints(minWidth: 22, minHeight: 22),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: Sp.s8),
          if (task.photo case final photo?)
            Stack(
              children: [
                JobPhotoThumb(
                  path: photo,
                  size: 40,
                  onTap: () => PhotoViewer.show(
                    context,
                    [jobPhotoProvider(photo)],
                  ),
                ),
                Positioned(
                  top: -6,
                  right: -6,
                  child: IconButton(
                    visualDensity: VisualDensity.compact,
                    iconSize: 14,
                    onPressed: onRemovePhoto,
                    icon: const Icon(Icons.close),
                  ),
                ),
              ],
            )
          else
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: onPickPhoto,
              icon: Icon(AppIcons.camera,
                  size: 18, color: context.portal.accent),
              tooltip: l10n.taskAddPhoto,
            ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onDelete,
            icon: Icon(Icons.close,
                size: 16, color: context.colors.onSurfaceVariant),
          ),
          ReorderableDragStartListener(
            index: index,
            child: Icon(Icons.drag_handle,
                size: 18, color: context.colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
