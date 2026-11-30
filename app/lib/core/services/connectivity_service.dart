import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'connectivity_service.g.dart';

/// Streams the raw connectivity result list from the OS.
@Riverpod(keepAlive: true)
Stream<List<ConnectivityResult>> connectivityChanges(Ref ref) {
  final connectivity = Connectivity();
  return connectivity.onConnectivityChanged;
}

/// Whether the device currently has any network transport.
///
/// This is presence-of-transport, not reachability. The SyncCoordinator still
/// confirms real reachability before draining the outbox, but for UI banners
/// this is the right signal.
@Riverpod(keepAlive: true)
bool isOnline(Ref ref) {
  final async = ref.watch(connectivityChangesProvider);
  return async.maybeWhen(
    data: (results) => results.any((r) => r != ConnectivityResult.none),
    // Optimistically assume online until the first event arrives.
    orElse: () => true,
  );
}
