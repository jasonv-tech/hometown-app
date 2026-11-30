import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/features/ai_estimator/domain/estimate_draft.dart';

/// Jason wrote ten percent, twice, in August. The estimator was seeded at
/// fifteen and the two were never reconciled, so the app quoted a markup its
/// owner had not asked for. The service was corrected; the app kept fifteen in
/// two places and the onboarding screenshot still showed it.
///
/// The server always sends the field, so this fallback is only ever reached by
/// an old or broken payload. That is exactly when a number nobody chose should
/// not quietly appear on a customer's quote.
void main() {
  test('a payload without a markup falls back to ten percent', () {
    final draft = EstimateDraft.fromJson(const {
      'service_title': 'Build a wood privacy fence',
      'labor_total': 1000.0,
      'materials_total': 400.0,
    });

    expect(draft.markupPct, 0.10);
  });

  test('the server value wins', () {
    final draft = EstimateDraft.fromJson(const {
      'service_title': 'Build a wood privacy fence',
      'labor_total': 1000.0,
      'materials_total': 400.0,
      'materials_markup_pct': 0.2,
    });

    expect(
      draft.markupPct,
      0.2,
      reason: 'a contractor who set their own markup lost it',
    );
  });
}
