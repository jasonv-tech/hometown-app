import 'dart:convert';

/// One entry on a job's punch list: a check-off item the contractor works
/// through on site. The [id] is a stable device-generated uuid so server and
/// device reconcile by identity, not list position (which shifts when tasks are
/// reordered). [done] is only ever set by the contractor; [section] groups the
/// item by room; [photo] is a hosted URL, or a device-local path until it
/// uploads (same convention as a job's photo paths).
class JobTask {
  const JobTask({
    required this.id,
    required this.title,
    this.done = false,
    this.section,
    this.photo,
  });

  factory JobTask.fromJson(Map<String, dynamic> json) {
    final section = (json['section'] as String?)?.trim();
    return JobTask(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      done: json['done'] == true,
      section: (section == null || section.isEmpty) ? null : section,
      photo: json['photo'] as String?,
    );
  }

  final String id;
  final String title;
  final bool done;
  final String? section;
  final String? photo;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'done': done,
        'section': section,
        'photo': photo,
      };

  JobTask copyWith({
    String? id,
    String? title,
    bool? done,
    // Nullable fields use a sentinel so `copyWith(section: null)` can clear
    // them, rather than being read as "leave unchanged".
    Object? section = _unset,
    Object? photo = _unset,
  }) =>
      JobTask(
        id: id ?? this.id,
        title: title ?? this.title,
        done: done ?? this.done,
        section: section == _unset ? this.section : section as String?,
        photo: photo == _unset ? this.photo : photo as String?,
      );

  static const _unset = Object();
}

/// Decode the stored punch-list JSON into tasks. Bad or empty JSON yields an
/// empty list — a job never fails to open because its tasks column is corrupt.
List<JobTask> decodeTasks(String? json) {
  if (json == null || json.isEmpty) return const [];
  try {
    return (jsonDecode(json) as List)
        .whereType<Map<String, dynamic>>()
        .map(JobTask.fromJson)
        .toList();
  } on Object {
    return const [];
  }
}

/// Encode tasks for the Drift column. An empty list stores as null so an
/// untouched job keeps a null column (mirrors photoPathsJson).
String? encodeTasks(List<JobTask> tasks) =>
    tasks.isEmpty ? null : jsonEncode([for (final t in tasks) t.toJson()]);
