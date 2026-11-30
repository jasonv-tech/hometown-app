import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/storage/hive_service.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/features/notifications/data/notification_service.dart';
import 'package:in_app_review/in_app_review.dart';

/// Usage-paced prompts, at most one per session: a store-rating ask
/// (rate / never / later — rate and never both end it forever) and, when
/// notifications are off, a reminder every [_notifEvery] opens that new texts
/// and jobs are being missed.
abstract final class EngagementPrompts {
  static const _openCountKey = 'app_open_count';
  static const _ratingDoneKey = 'in_app_review_prompted';
  static const _ratingNextKey = 'in_app_review_next_ask';
  static const _ratingFirstAsk = 8;
  static const _ratingRetryEvery = 12;
  static const _notifEvery = 15;

  static bool _ranThisSession = false;

  static Future<void> onAppOpened(
    BuildContext context,
    NotificationService notifications,
  ) async {
    if (_ranThisSession) return;
    _ranThisSession = true;

    final settings = HiveService.settings;
    final count = (settings.get(_openCountKey) as int? ?? 0) + 1;
    await settings.put(_openCountKey, count);
    if (!context.mounted) return;

    if (settings.get(_ratingDoneKey) != true &&
        count >= (settings.get(_ratingNextKey) as int? ?? _ratingFirstAsk)) {
      await _askRating(context, count);
      return;
    }

    if (count % _notifEvery == 0 && !await notifications.permissionGranted()) {
      if (!context.mounted) return;
      AppSnackBar.show(
        context,
        context.l10n.notifNudgeText,
        action: SnackBarAction(
          label: context.l10n.notifNudgeEnable,
          onPressed: notifications.requestPermission,
        ),
      );
    }
  }

  static Future<void> _askRating(BuildContext context, int count) async {
    final l10n = context.l10n;
    final settings = HiveService.settings;
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.ratePromptTitle),
        content: Text(l10n.ratePromptBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'never'),
            child: Text(l10n.ratePromptNever),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'later'),
            child: Text(l10n.ratePromptLater),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, 'rate'),
            child: Text(l10n.ratePromptRate),
          ),
        ],
      ),
    );

    switch (choice) {
      case 'rate':
        await settings.put(_ratingDoneKey, true);
        final review = InAppReview.instance;
        if (await review.isAvailable()) {
          await review.requestReview();
        } else {
          await review.openStoreListing(appStoreId: '6752311448');
        }
      case 'never':
        await settings.put(_ratingDoneKey, true);
      default:
        await settings.put(_ratingNextKey, count + _ratingRetryEvery);
    }
  }
}
