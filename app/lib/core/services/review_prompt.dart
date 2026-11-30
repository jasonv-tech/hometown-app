import 'package:hometown_workforce/core/storage/hive_service.dart';
import 'package:in_app_review/in_app_review.dart';

/// Asks for a store rating once, at a success moment (first invoice paid,
/// first post published). The OS rate-limits the dialog; the flag keeps us
/// from even asking twice.
abstract final class ReviewPrompt {
  static const _key = 'in_app_review_prompted';

  static Future<void> maybeAsk() async {
    if (HiveService.settings.get(_key) == true) return;
    final review = InAppReview.instance;
    if (await review.isAvailable()) {
      await review.requestReview();
      await HiveService.settings.put(_key, true);
    }
  }
}
