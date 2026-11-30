import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/router/notification_route_resolver.dart';
import 'package:hometown_workforce/core/utils/markdown_strip.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/core/widgets/skeleton_loader.dart';

/// A simple in-app notification item.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    this.body,
    this.route,
    this.read = false,
  });
  final int id;
  final String title;
  final String? body;

  /// In-app GoRouter path the backend wants this notification to open.
  final String? route;
  final bool read;
}

/// Fetches the in-app notification list from the backend.
final notificationsListProvider =
    FutureProvider.autoDispose<List<AppNotification>>((ref) async {
      try {
        final res = await ref
            .watch(apiClientProvider)
            .dio
            .get<Map<String, dynamic>>(ApiEndpoints.notifications);
        final data = res.data ?? const {};
        final list =
            (data['data'] as List? ?? data['notifications'] as List? ?? [])
                .cast<Map<String, dynamic>>();
        return list
            .map(
              (n) => AppNotification(
                id: (n['id'] as num?)?.toInt() ?? 0,
                title: n['title'] as String? ?? '',
                body: () {
                  final raw = n['body'] as String? ?? n['message'] as String?;
                  return raw == null ? null : MarkdownStrip.toPlain(raw);
                }(),
                route: (n['route'] as String?)?.trim().isEmpty ?? true
                    ? null
                    : n['route'] as String?,
                read: n['read'] == true || n['is_read'] == true,
              ),
            )
            .toList();
      } on DioException {
        return const [];
      }
    });

/// The in-app notifications list.
class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final notifications = ref.watch(notificationsListProvider);
    final hasUnread = notifications.asData?.value.any((n) => !n.read) ?? false;
    return AppPageScaffold(
      title: l10n.notifTitle,
      scrollable: false,
      padding: EdgeInsets.zero,
      actions: hasUnread
          ? [
              TextButton(
                onPressed: () => unawaited(_markAllRead(ref)),
                child: Text(l10n.notifMarkAllRead),
              ),
            ]
          : null,
      body: notifications.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(Sp.s16),
          child: SkeletonRows(),
        ),
        error: (_, _) => EmptyStateView(
          icon: AppIcons.bell,
          title: l10n.notifEmpty,
        ),
        data: (rows) => rows.isEmpty
            ? EmptyStateView(icon: AppIcons.bell, title: l10n.notifEmpty)
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: rows.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final n = rows[i];
                  return SectionCard(
                    onTap: () => unawaited(_onTap(context, ref, n)),
                    child: Row(
                      children: [
                        // Unread dot — the whole reason this list has state.
                        if (!n.read) ...[
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: context.portal.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TitleText.s(n.title),
                              if (n.body != null && n.body!.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                BodyText.s(n.body!, muted: true),
                              ],
                            ],
                          ),
                        ),
                        if (n.route != null)
                          Icon(
                            AppIcons.chevronRight,
                            size: 18,
                            color: context.colors.onSurface.withValues(
                              alpha: 0.4,
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }

  /// Mark the notification read (best-effort) then follow its route. Refreshes
  /// the list so the unread dot clears immediately.
  Future<void> _onTap(
    BuildContext context,
    WidgetRef ref,
    AppNotification n,
  ) async {
    if (!n.read && n.id != 0) {
      try {
        await ref
            .read(apiClientProvider)
            .dio
            .put<Map<String, dynamic>>(
              ApiEndpoints.notificationRead('${n.id}'),
            );
        ref.invalidate(notificationsListProvider);
      } on DioException {
        // Non-fatal: navigation still proceeds.
      }
    }
    if (n.route != null) {
      await ref.read(notificationRouteResolverProvider).open(n.route!);
    }
  }

  Future<void> _markAllRead(WidgetRef ref) async {
    try {
      await ref
          .read(apiClientProvider)
          .dio
          .put<Map<String, dynamic>>(ApiEndpoints.notificationsReadAll);
    } on DioException {
      // Non-fatal.
    }
    ref.invalidate(notificationsListProvider);
  }
}
