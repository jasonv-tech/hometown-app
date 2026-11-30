/// What a job involves, and what that makes it worth.
///
/// Jason, 20 Aug 2026: "a separate text box that by default is blank but when
/// the form is filled out and the user pushes a button 'How To Guide' it will
/// fill it with a description like you get on Google... Then that answer could
/// automatically update the low and high estimated price."
///
/// The two halves come from two places on purpose. [guide] is prose and the
/// model writes it; [steps], [priceMin] and [priceMax] are arithmetic and the
/// pricing engine computes them. Any of them can be missing on its own: work
/// the rate table has never seen still deserves a method, and a job whose size
/// nobody stated gets a [question] instead of an invented number.
class JobGuide {
  const JobGuide({
    this.guide,
    this.steps = const [],
    this.priceMin,
    this.priceMax,
    this.laborHours,
    this.crewSize,
    this.task,
    this.question,
  });

  factory JobGuide.fromJson(Map<String, dynamic> j) => JobGuide(
    guide: j['guide'] as String?,
    steps: (j['steps'] as List? ?? const []).map((s) => '$s').toList(),
    priceMin: (j['price_min'] as num?)?.toDouble(),
    priceMax: (j['price_max'] as num?)?.toDouble(),
    laborHours: (j['labor_hours'] as num?)?.toDouble(),
    crewSize: (j['crew_size'] as num?)?.toInt(),
    task: j['task'] as String?,
    question: j['question'] as String?,
  );

  /// The method, in plain language. Null when the model could not be reached.
  final String? guide;

  /// How the price was worked out, one line per step. Empty when there is no
  /// price — never filled with prose, because these lines are checkable.
  final List<String> steps;

  final double? priceMin;
  final double? priceMax;
  final double? laborHours;
  final int? crewSize;

  /// The rate row this was priced from, e.g. `home-improvement.fence.install`.
  final String? task;

  /// The one fact that would let this be priced, when it could not be.
  final String? question;

  bool get hasPrice => priceMin != null && priceMax != null;

  /// Whether there is anything at all to put on screen. A response with no
  /// guide, no price and no question is a failure wearing a 200.
  bool get isEmpty =>
      (guide == null || guide!.trim().isEmpty) &&
      !hasPrice &&
      (question == null || question!.trim().isEmpty);
}
