import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hometown_workforce/core/utils/logger.dart';

/// Copy for the persistent notification shown while a foreground location
/// service is running (Android). Sourced from l10n by the caller so the
/// service text is localized.
class TripNotification {
  const TripNotification({
    required this.title,
    required this.text,
    required this.channelName,
  });

  final String title;
  final String text;
  final String channelName;
}

/// Thin wrapper over geolocator: permission handling, a position stream for
/// en-route tracking, and single fixes for drive-time estimates. Kept isolated
/// in core so any feature can read the device location without depending on the
/// plugin directly.
class LocationService {
  /// Ensure we have permission AND location services are on. Prompts if needed.
  /// Returns false when the user denies or services are off (the caller shows
  /// the reason). Use this behind an explicit user action, not on screen load.
  Future<bool> ensurePermission() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return false;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      return perm == LocationPermission.always ||
          perm == LocationPermission.whileInUse;
    } on Object catch (e) {
      Log.w('location.ensurePermission failed: $e');
      return false;
    }
  }

  /// Whether location permission is already granted, WITHOUT prompting. Lets a
  /// screen decide to show a "turn on drive time" affordance instead of firing
  /// a permission dialog the moment a job opens. `checkPermission` never shows
  /// UI, unlike `requestPermission`.
  Future<bool> hasPermission() async {
    try {
      final perm = await Geolocator.checkPermission();
      return perm == LocationPermission.always ||
          perm == LocationPermission.whileInUse;
    } on Object catch (e) {
      Log.w('location.hasPermission failed: $e');
      return false;
    }
  }

  /// The OS's last cached fix if it has one (instant, no GPS spin-up), falling
  /// back to a fresh read. Good enough for a drive-time estimate where a few
  /// blocks of staleness doesn't matter. Null when unavailable.
  ///
  /// The fresh read is bounded. `getCurrentPosition` waits indefinitely for a
  /// fix by default, and indoors on a cold GPS that never arrives — the drive
  /// time then sat on a spinner forever with nothing to show and no error to
  /// report. A drive-time estimate is not worth more than a few seconds.
  Future<Position?> lastKnown() async {
    try {
      return await Geolocator.getLastKnownPosition() ??
          await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.medium,
              timeLimit: Duration(seconds: 8),
            ),
          );
    } on Object catch (e) {
      Log.w('location.lastKnown failed: $e');
      return null;
    }
  }

  /// A stream of position updates (~every 20 m) for sharing while en route.
  ///
  /// On Android, passing [notification] starts a real foreground location
  /// service with a persistent, non-dismissable notification, so sharing keeps
  /// running when the pro locks the screen or switches apps (the Uber-style
  /// behavior that justifies FOREGROUND_SERVICE_LOCATION). Without it, sharing
  /// only runs while the screen is open.
  Stream<Position> watch({TripNotification? notification}) {
    if (Platform.isAndroid && notification != null) {
      return Geolocator.getPositionStream(
        locationSettings: AndroidSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 20,
          foregroundNotificationConfig: ForegroundNotificationConfig(
            notificationTitle: notification.title,
            notificationText: notification.text,
            notificationChannelName: notification.channelName,
            enableWakeLock: true,
            setOngoing: true,
          ),
        ),
      );
    }
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 20,
      ),
    );
  }

  /// A single current fix (for the customer's "where am I relative to the pro").
  Future<Position?> current() async {
    try {
      return await Geolocator.getCurrentPosition();
    } on Object catch (e) {
      Log.w('location.current failed: $e');
      return null;
    }
  }

  /// Open the OS app-settings page so a user who declined location can turn it
  /// back on — a hard denial can't be re-prompted in-app, only fixed here.
  Future<void> openSettings() async {
    try {
      await Geolocator.openAppSettings();
    } on Object catch (e) {
      Log.w('location.openSettings failed: $e');
    }
  }
}

final locationServiceProvider = Provider<LocationService>(
  (ref) => LocationService(),
);

/// Whether location permission is currently granted, without prompting. Lets a
/// card show a "Location off" hint instead of a bare dash when the pro has no
/// drive time because permission is missing.
final locationGrantedProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(locationServiceProvider).hasPermission(),
);

/// The device's current position as a maps [LatLng], or null when permission
/// isn't granted yet or no fix is available. Never prompts — the drive-time
/// widget offers an explicit "enable" affordance and invalidates this provider
/// after the grant.
///
/// KEPT ALIVE (not autoDispose): the inbox rebuilds every few seconds while it
/// polls for new messages, and an autoDispose origin was re-read on each of
/// those rebuilds — its value jittered, which changed the rounded directions
/// key, so a card's drive-time lookup kept restarting and never settled for a
/// freshly-added (manually created) job. One stable origin lets every card's
/// route resolve and stick. Refreshed explicitly after a permission grant.
final deviceOriginProvider = FutureProvider<LatLng?>((ref) async {
  final service = ref.watch(locationServiceProvider);
  if (!await service.hasPermission()) return null;
  final pos = await service.lastKnown();
  if (pos == null) return null;
  // A real fix is worth holding onto for the session; see the keepAlive note
  // above. A null is NOT: it means "not yet", and caching it forever is what
  // took drive time down. resolveDeviceOrigin() is how callers retry.
  return LatLng(pos.latitude, pos.longitude);
});

/// Read the device origin, re-reading it when the cached value is null.
///
/// [deviceOriginProvider] is deliberately kept alive so its value can't jitter
/// between the inbox's 5-second polls (that jitter was what broke drive time
/// the first time). The cost is that a null sticks just as hard as a real fix:
/// if the very first read came back empty — indoors, GPS cold, permission
/// granted a moment later — every card showed a dash for the rest of the
/// install, because the one place that invalidated the provider only ran once
/// ever. This retries exactly that case and nothing else.
Future<LatLng?> resolveDeviceOrigin(WidgetRef ref) async {
  final cached = ref.read(deviceOriginProvider).asData?.value;
  if (cached != null) return cached;
  ref.invalidate(deviceOriginProvider);
  return ref.read(deviceOriginProvider.future);
}
