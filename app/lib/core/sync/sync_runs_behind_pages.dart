import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/sync/sync_coordinator.dart';

/// Keeps the sync listening for new writes whatever page is open.
///
/// Riverpod pauses a provider that nothing on screen listens to. The only
/// thing listening to the outbox count was the sync dot on Today, so with any
/// page pushed over Today (an invoice, an estimate) the coordinator never
/// heard of the write and it waited until the pro went back to Today or
/// reopened the app. Jason's invoices reached the server in pairs within the
/// same second (8-oct), made 15 to 70 seconds apart. Sits above the router,
/// where nothing is ever offstage.
class SyncRunsBehindPages extends ConsumerWidget {
  const SyncRunsBehindPages({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(syncCoordinatorProvider, (_, _) {});
    return child;
  }
}
