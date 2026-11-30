import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/features/jobs/data/job_text_parser_repository.dart';

/// A pasted list arrives from the parser as a tasks array; ParsedJob has to
/// carry it into the form. A message with only a punch list (no service title)
/// still counts as content worth pre-filling.
void main() {
  test('tasks parse with their rooms', () {
    final parsed = ParsedJob.fromJson(const {
      'service_title': 'Turnover clean',
      'tasks': [
        {'section': 'Kitchen', 'title': 'Patch drywall'},
        {'section': null, 'title': 'Sweep garage'},
      ],
      'confidence': 0.9,
    });

    expect(parsed.tasks, hasLength(2));
    expect(parsed.tasks.first.title, 'Patch drywall');
    expect(parsed.tasks.first.section, 'Kitchen');
    expect(parsed.tasks[1].section, isNull);
  });

  test('a titleless entry is dropped', () {
    final parsed = ParsedJob.fromJson(const {
      'tasks': [
        {'title': ''},
        {'title': 'Real task'},
      ],
      'confidence': 0.5,
    });

    expect(parsed.tasks, hasLength(1));
    expect(parsed.tasks.single.title, 'Real task');
  });

  test('a list-only message still counts as content', () {
    final parsed = ParsedJob.fromJson(const {
      'service_title': null,
      'tasks': [
        {'title': 'Do the thing'},
      ],
      'confidence': 0.6,
    });

    expect(parsed.hasContent, isTrue);
  });

  test('no tasks key yields an empty list, not a crash', () {
    final parsed = ParsedJob.fromJson(const {'service_title': 'Roof repair'});
    expect(parsed.tasks, isEmpty);
  });
}
