import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/features/jobs/domain/job_guide.dart';

/// What comes back from the How To Guide button.
///
/// The parsing is where this can quietly go wrong: three of these fields are
/// independently optional, and treating a partial answer as a whole one is how
/// a blank box or an invented price reaches the contractor.
void main() {
  test('a full answer carries the method, the steps and the price', () {
    final g = JobGuide.fromJson({
      'guide': 'Call 811 before digging.',
      'steps': ['Scope: 100 linear foot of fence (install)', 'Hours: 16.00'],
      'price_min': 1040,
      'price_max': 1560,
      'labor_hours': 16,
      'crew_size': 2,
      'task': 'home-improvement.fence.install',
      'question': null,
    });

    expect(g.guide, contains('811'));
    expect(g.steps, hasLength(2));
    expect(g.hasPrice, isTrue);
    expect(g.crewSize, 2);
    expect(g.isEmpty, isFalse);
  });

  test('work with no rate row still has a guide worth reading', () {
    final g = JobGuide.fromJson({
      'guide': 'Rewiring a jukebox is bench work.',
      'steps': <String>[],
      'price_min': null,
      'price_max': null,
    });

    expect(g.hasPrice, isFalse);
    expect(g.isEmpty, isFalse, reason: 'the method alone is worth showing');
    expect(g.steps, isEmpty);
  });

  test('a price is only a price when both ends are there', () {
    // Half a range is not a range, and writing one end into the form would
    // leave the other holding whatever was there before.
    final g = JobGuide.fromJson({'guide': 'x', 'price_min': 500});

    expect(g.hasPrice, isFalse);
  });

  test('an answer with nothing in it is recognised as nothing', () {
    expect(JobGuide.fromJson(const {}).isEmpty, isTrue);
    expect(JobGuide.fromJson(const {'guide': '   '}).isEmpty, isTrue);
  });

  test('a question instead of a price is still something to show', () {
    final g = JobGuide.fromJson({
      'guide': null,
      'question': 'How many linear feet?',
    });

    expect(g.isEmpty, isFalse);
    expect(g.hasPrice, isFalse);
    expect(g.question, 'How many linear feet?');
  });

  test('steps survive whatever the server sends them as', () {
    // The engine builds these with sprintf and they arrive as strings, but a
    // null or a number in the list must not take the whole parse down.
    final g = JobGuide.fromJson({
      'steps': ['Scope: x', 42, null],
    });

    expect(g.steps, ['Scope: x', '42', 'null']);
  });
}
