import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/router/app_router.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/sync/pull_worker.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:hometown_workforce/features/chat/data/chat_repository.dart';

/// Opens a backend-provided notification route. Push payloads and the in-app
/// notification list carry SERVER ids, while the detail routes resolve by
/// local Drift id — remap before navigating, and fall back to the matching
/// list screen when a record can't be resolved instead of opening the wrong
/// (or an empty) detail.
class NotificationRouteResolver {
  NotificationRouteResolver(this._ref);

  final Ref _ref;

  static const Set<String> shellRoots = {
    '/dash', '/messages', '/social', '/store',
    '/home', '/search', '/inbox', '/schedule', '/projects',
  };

  Future<void> open(String route) async {
    if (route.isEmpty) return;
    final resolved = await resolve(route);
    final router = _ref.read(appRouterProvider);
    if (shellRoots.contains(resolved.split('?').first)) {
      router.go(resolved);
    } else {
      await router.push<void>(resolved);
    }
  }

  Future<String> resolve(String route) async {
    final path = route.split('?').first;
    if (shellRoots.contains(path)) return route;
    final threadId = _tail(path, '/messages/');
    if (threadId != null) return _thread(threadId);
    final invoiceId = int.tryParse(_tail(path, '/invoice/') ?? '');
    if (invoiceId != null) {
      return _detail(
        collection: 'invoices',
        serverId: invoiceId,
        localId: (clientId) async =>
            (await _ref.read(appDatabaseProvider).invoicesDao
                    .invoiceByRemoteId(clientId))
                ?.id,
        detailPrefix: '/invoice/',
        listRoute: AppRoutes.invoices.path,
      );
    }
    final customerId = int.tryParse(_tail(path, '/customer/') ?? '');
    if (customerId != null) {
      return _detail(
        collection: 'customers',
        serverId: customerId,
        localId: (clientId) async =>
            (await _ref.read(appDatabaseProvider).customerByRemoteId(clientId))
                ?.id,
        detailPrefix: '/customer/',
        listRoute: AppRoutes.customers.path,
      );
    }
    return route;
  }

  String? _tail(String path, String prefix) {
    if (!path.startsWith(prefix)) return null;
    final tail = path.substring(prefix.length);
    return tail.isEmpty || tail.contains('/') ? null : tail;
  }

  Future<String> _thread(String remoteId) async {
    try {
      final db = _ref.read(appDatabaseProvider);
      var thread = await db.threadByRemoteId(remoteId);
      if (thread == null) {
        await _ref.read(chatRepositoryProvider).refreshThreads();
        thread = await db.threadByRemoteId(remoteId);
      }
      if (thread != null) return '/messages/${thread.id}';
    } on Object catch (e, st) {
      Log.e('notification route thread $remoteId', error: e, stackTrace: st);
    }
    return _ref.read(activeSurfaceProvider) == UserRole.contractor
        ? AppRoutes.messages.path
        : AppRoutes.inbox.path;
  }

  Future<String> _detail({
    required String collection,
    required int serverId,
    required Future<int?> Function(String clientId) localId,
    required String detailPrefix,
    required String listRoute,
  }) async {
    try {
      final clientId = await _clientIdFor(collection, serverId);
      if (clientId != null) {
        var id = await localId(clientId);
        if (id == null) {
          await _pullOnce();
          id = await localId(clientId);
        }
        if (id != null) return '$detailPrefix$id';
      }
    } on Object catch (e, st) {
      Log.e(
        'notification route $collection/$serverId',
        error: e,
        stackTrace: st,
      );
    }
    return listRoute;
  }

  Future<String?> _clientIdFor(String collection, int serverId) async {
    final dio = _ref.read(apiClientProvider).dio;
    var since = 0;
    for (var page = 0; page < 20; page++) {
      final res = await dio.get<Map<String, dynamic>>(
        ApiEndpoints.syncAll,
        queryParameters: {'since': since},
      );
      final body = res.data ?? const <String, dynamic>{};
      final data = (body['data'] as Map?)?.cast<String, dynamic>() ?? {};
      final rows = (data[collection] as List? ?? [])
          .cast<Map<String, dynamic>>();
      for (final r in rows) {
        if ((r['id'] as num?)?.toInt() == serverId) {
          return r['client_id'] as String?;
        }
      }
      final meta = (body['meta'] as Map?)?.cast<String, dynamic>() ?? {};
      if (meta['has_more'] != true) return null;
      final next = (meta['next_since'] as num?)?.toInt() ?? since;
      if (next <= since) return null;
      since = next;
    }
    return null;
  }

  Future<void> _pullOnce() async {
    try {
      await PullWorker(
        _ref.read(apiClientProvider).dio,
        _ref.read(appDatabaseProvider),
        _ref.read(ownerUserIdProvider),
      ).pull();
    } on Object catch (e, st) {
      Log.e('notification route pull', error: e, stackTrace: st);
    }
  }
}

final Provider<NotificationRouteResolver> notificationRouteResolverProvider =
    Provider<NotificationRouteResolver>(NotificationRouteResolver.new);
