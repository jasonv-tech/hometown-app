import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/utils/device_timezone.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:hometown_workforce/features/notifications/data/notification_prefs.dart';

/// Mirrors the quiet-hours window to the account.
///
/// Quiet hours only ever lived on the device, and that could never have worked:
/// Android draws any push carrying a `notification` payload straight from the
/// system, without waking Dart. The server is the real gate now (see
/// App\Support\QuietHours), so the phone's job is to keep the account in sync -
/// including the device's timezone, since the column defaulted to
/// America/Mexico_City for a product that sells in the US.
class QuietHoursSync {
  QuietHoursSync(this._ref);
  final Ref _ref;

  /// Push the local window (and this device's timezone) to the account.
  /// Best-effort: the local prefs are already saved, so a failed call just
  /// means the server keeps its previous window until the next change.
  Future<void> push(NotificationPrefs prefs) async {
    try {
      final tz = await deviceTimezone();
      await _ref
          .read(apiClientProvider)
          .dio
          .put<Map<String, dynamic>>(
            ApiEndpoints.userSettings,
            data: {
              'quiet_hours_enabled': prefs.quietHoursOn,
              'quiet_follows_hours': prefs.quietFollowsHours,
              // Following their hours, the server works the window out; the
              // times it would get back are its own.
              if (!prefs.quietFollowsHours) ...{
                'quiet_start': prefs.quietStart,
                'quiet_end': prefs.quietEnd,
              },
              // A quiet window is only meaningful in the user's own zone, and
              // the column default was America/Mexico_City for a US product.
              'timezone': ?tz,
            },
          );
    } on DioException catch (e) {
      Log.w('quietHours.push failed: ${ApiClient.mapError(e)}');
    } on Object catch (e, st) {
      Log.e('quietHours.push failed', error: e, stackTrace: st);
    }
  }

  /// Adopt the account's window, so a second device shows the same setting.
  /// Silently does nothing when signed out or unreachable.
  Future<void> pull(NotificationPrefs prefs) async {
    try {
      final res = await _ref
          .read(apiClientProvider)
          .dio
          .get<Map<String, dynamic>>(ApiEndpoints.me);
      final user = (res.data?['user'] as Map?)?.cast<String, dynamic>();
      if (user == null || !user.containsKey('quiet_hours_enabled')) return;
      prefs
        ..quietHoursOn = user['quiet_hours_enabled'] == true
        ..quietFollowsHours = user['quiet_follows_hours'] != false
        ..quietStart =
            (user['quiet_start'] as num?)?.toInt() ?? prefs.quietStart
        ..quietEnd = (user['quiet_end'] as num?)?.toInt() ?? prefs.quietEnd;
    } on DioException {
      // Signed out or offline: keep whatever the device already has.
    }
  }
}

final quietHoursSyncProvider = Provider<QuietHoursSync>(QuietHoursSync.new);
