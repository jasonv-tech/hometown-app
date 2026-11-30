import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/services/engagement_prompts.dart';
import 'package:hometown_workforce/core/widgets/app_fab.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/notification_bell.dart';
import 'package:hometown_workforce/core/widgets/skeleton_loader.dart';
import 'package:hometown_workforce/features/account/presentation/avatar_menu_sheet.dart';
import 'package:hometown_workforce/features/notifications/data/notification_service.dart';
import 'package:hometown_workforce/features/social/data/social_repository.dart';
import 'package:hometown_workforce/features/social/presentation/widgets/feed_post_card.dart';

/// C-01: the neighborhood feed. Streams cached posts from Drift (instant,
/// offline) and pulls fresh ones on open + pull-to-refresh. The FAB opens
/// search to book a pro.
class ConsumerHomePage extends ConsumerStatefulWidget {
  const ConsumerHomePage({super.key});

  @override
  ConsumerState<ConsumerHomePage> createState() => _ConsumerHomePageState();
}

class _ConsumerHomePageState extends ConsumerState<ConsumerHomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(ref.read(socialRepositoryProvider).refreshFeed());
      if (!mounted) return;
      unawaited(
        EngagementPrompts.onAppOpened(
          context,
          ref.read(notificationServiceProvider),
        ),
      );
    });
  }

  Future<void> _refresh() async {
    await ref.read(socialRepositoryProvider).refreshFeed();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final feed = ref.watch(feedProvider);

    return AppPageScaffold(
      title: l10n.feedTitle,
      actions: const [NotificationBell(), ShellAvatarButton()],
      scrollable: false,
      padding: EdgeInsets.zero,
      floatingActionButton: AppFab(
        icon: AppIcons.search,
        tooltip: l10n.searchPrompt,
        onPressed: () => context.push('/search'),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.pixels > n.metrics.maxScrollExtent - 600) {
              unawaited(ref.read(socialRepositoryProvider).loadMoreFeed());
            }
            return false;
          },
          child: feed.when(
            loading: () => const _LoadingFeed(),
            error: (_, _) => const _EmptyFeed(),
            data: (rows) =>
                rows.isEmpty ? const _EmptyFeed() : _Feed(rows: rows),
          ),
        ),
      ),
    );
  }
}

class _Feed extends StatelessWidget {
  const _Feed({required this.rows});

  final List<Post> rows;

  @override
  Widget build(BuildContext context) {
    // One extra item: the pagination footer (spinner / "all caught up").
    return ListView.separated(
      padding: const EdgeInsets.only(top: Sp.s4, bottom: 96),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: rows.length + 1,
      separatorBuilder: (_, i) => i < rows.length - 1
          ? Divider(
              height: Sp.s16,
              thickness: 0.5,
              color: context.colors.outline.withValues(alpha: 0.4),
            )
          : const SizedBox(height: Sp.s12),
      itemBuilder: (_, i) =>
          i < rows.length
              ? FeedPostCard(
                  key: ValueKey(rows[i].remoteId ?? '${rows[i].id}'),
                  post: rows[i],
                )
              : const _FeedFooter(),
    );
  }
}

/// Infinite-scroll footer: a spinner while the next page loads, or a quiet
/// "you're all caught up" once the feed is exhausted.
class _FeedFooter extends ConsumerWidget {
  const _FeedFooter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(feedPaginationProvider).value;
    final loadingMore = state?.loadingMore ?? false;
    final hasMore = state?.hasMore ?? true;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Sp.s20),
      child: Center(
        child: loadingMore
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : hasMore
            ? const SizedBox.shrink()
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    AppIcons.check,
                    size: 14,
                    color: context.colors.onSurface.withValues(alpha: 0.45),
                  ),
                  const SizedBox(width: Sp.s6),
                  BodyText.s(l10n.feedAllCaughtUp, muted: true),
                ],
              ),
      ),
    );
  }
}

class _EmptyFeed extends StatelessWidget {
  const _EmptyFeed();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Keep it scrollable so pull-to-refresh works on the empty state too.
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.6,
          child: EmptyStateView(
            icon: AppIcons.social,
            title: l10n.feedEmptyTitle,
            message: l10n.feedEmptyBody,
            actionLabel: l10n.feedEmptyCta,
            onAction: () => context.go(AppRoutes.search.path),
          ),
        ),
      ],
    );
  }
}

class _LoadingFeed extends StatelessWidget {
  const _LoadingFeed();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s12, Sp.s16, Sp.s24),
    children: const [
      SkeletonCard(height: 320),
      SizedBox(height: Sp.s12),
      SkeletonCard(height: 320),
    ],
  );
}
