import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/widgets/app_fab.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/notification_bell.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/core/widgets/skeleton_loader.dart';
import 'package:hometown_workforce/features/account/data/account_repository.dart';
import 'package:hometown_workforce/features/account/presentation/avatar_menu_sheet.dart';
import 'package:hometown_workforce/features/auth/data/auth_controller.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';
import 'package:hometown_workforce/features/profiles/data/profiles_api.dart';
import 'package:hometown_workforce/features/social/data/social_repository.dart';
import 'package:hometown_workforce/features/social/presentation/new_post_sheet.dart';
import 'package:hometown_workforce/features/social/presentation/widgets/feed_post_card.dart';
import 'package:hometown_workforce/features/social/presentation/widgets/profile_header.dart';
import 'package:image_picker/image_picker.dart';

/// K-03: the contractor's social surface — three tabs: their Portfolio (their
/// posted before/after work), the neighborhood Feed, and the local
/// Leaderboard. The FAB opens the publish sheet on the Portfolio tab.
class ContractorSocialPage extends ConsumerStatefulWidget {
  const ContractorSocialPage({super.key});

  @override
  ConsumerState<ContractorSocialPage> createState() =>
      _ContractorSocialPageState();
}

class _ContractorSocialPageState extends ConsumerState<ContractorSocialPage>
    with SingleTickerProviderStateMixin {
  // Leaderboard tab is hidden until rankings are implemented — a "coming soon"
  // tab reads as an unfinished feature to App Review (Guideline 2.2).
  late final _tabs = TabController(length: 2, vsync: this)
    ..addListener(() => setState(() {}));

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = switch (_tabs.index) {
      1 => l10n.socialTabFeed,
      _ => l10n.socialTabPortfolio,
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: const [
          NotificationBell(),
          ShellAvatarButton(),
          SizedBox(width: Sp.s8),
        ],
        bottom: TabBar(
          controller: _tabs,
          tabs: [
            Tab(text: l10n.socialTabPortfolio),
            Tab(text: l10n.socialTabFeed),
          ],
        ),
      ),
      // The publish FAB only makes sense on the Portfolio tab.
      floatingActionButton: _tabs.index == 0
          ? AppFab(
              icon: AppIcons.add,
              tooltip: l10n.postNewTitle,
              onPressed: () => NewPostSheet.show(context),
            )
          : null,
      // Cap the content to a single centered column so the tabs don't stretch
      // edge-to-edge on a wide screen (tablet / iPad). No-op on phones.
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Layout.maxContentWidth),
          child: TabBarView(
            controller: _tabs,
            children: const [
              _PortfolioTab(),
              _FeedTab(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tab 1 — the contractor's own profile: an Instagram-style header (avatar,
/// stats, name, bio, edit/share) above a tight 3-column grid of their work.
class _PortfolioTab extends ConsumerWidget {
  const _PortfolioTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final posts = ref.watch(myPostsProvider);
    return posts.when(
      loading: () => const _LoadingGrid(),
      error: (_, _) =>
          EmptyStateView(icon: AppIcons.social, title: l10n.errorGeneric),
      data: (rows) {
        if (!ref.watch(isSignedInProvider)) {
          return EmptyStateView(
            icon: AppIcons.social,
            title: l10n.socialAnonTitle,
            message: l10n.socialAnonBody,
            actionLabel: l10n.authSignInCta,
            onAction: () => context.push(AppRoutes.signIn.path),
          );
        }
        // Pad a near-empty grid with "add" tiles so a new pro never lands on a
        // sea of black — the grid always reads as a deliberate 3-col mosaic.
        const minCells = 6;
        final addTiles = rows.isEmpty
            ? 0
            : (minCells - rows.length).clamp(0, minCells);
        return RefreshIndicator(
          // Pull from the server + reconcile (drops posts deleted remotely),
          // not just a local re-read.
          onRefresh: () => ref.read(socialRepositoryProvider).refreshMyPosts(),
          child: CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: _MyProfileHeader()),
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: Sp.s12),
                    Divider(
                      height: 1,
                      thickness: 0.5,
                      color: context.colors.outline.withValues(alpha: 0.4),
                    ),
                  ],
                ),
              ),
              if (rows.isEmpty)
                SliverToBoxAdapter(
                  child: _Empty(onAdd: () => NewPostSheet.show(context)),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.only(top: 2, bottom: 96),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 2,
                          crossAxisSpacing: 2,
                        ),
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => i < rows.length
                          ? _PortfolioTile(post: rows[i])
                          : _AddTile(onTap: () => NewPostSheet.show(context)),
                      childCount: rows.length + addTiles,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Instagram-style header for the signed-in contractor's own portfolio tab:
/// big avatar + stats (work · followers · following), name + bio, and
/// Edit profile / Share actions.
class _MyProfileHeader extends ConsumerWidget {
  const _MyProfileHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(authProvider);
    final myId = ref.watch(ownerUserIdProvider);
    final posts = ref.watch(myPostsProvider).value ?? const <Post>[];
    final profile = ref.watch(contractorProfileProvider(myId)).value;
    final name = user?.displayName ?? l10n.feedLocalPro;

    return ProfileHeader(
      name: name,
      avatarUrl: user?.avatarUrl,
      coverUrl: profile?.coverUrl,
      onEditCover: () => _changeCover(context, ref),
      posts: posts.length,
      followers: profile?.followers ?? 0,
      following: profile?.following ?? 0,
      verified: profile?.verified ?? false,
      rating: profile?.rating,
      reviewCount: profile?.reviewCount ?? 0,
      headline: profile?.headline,
      bio: profile?.bio,
      availableForCollab: profile?.availableForCollab ?? false,
      actions: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => context.push(AppRoutes.editProfile.path),
              icon: const Icon(AppIcons.user, size: 16),
              label: Text(l10n.settingsEditProfile),
            ),
          ),
          const SizedBox(width: Sp.s12),
          Expanded(
            child: FilledButton.icon(
              onPressed: () => NewPostSheet.show(context),
              icon: const Icon(AppIcons.add, size: 16),
              label: Text(l10n.postPublish),
            ),
          ),
        ],
      ),
    );
  }

  /// Pick a banner image and upload it; refresh the profile so the new cover
  /// shows. No on-device compression — the image is small enough as-is.
  Future<void> _changeCover(BuildContext context, WidgetRef ref) async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null || !context.mounted) return;
    final result = await ref
        .read(accountRepositoryProvider)
        .uploadCover(picked.path);
    if (!context.mounted) return;
    switch (result) {
      case Success():
        // Refetch the profile from the cloud so the new cover shows in place.
        final id = ref.read(ownerUserIdProvider);
        ref.invalidate(contractorProfileProvider(id));
        await ref.read(contractorProfileProvider(id).future);
        if (context.mounted) {
          AppSnackBar.success(context, context.l10n.profileSaved);
        }
      case Fail(:final failure):
        AppSnackBar.show(
          context,
          failure.localized(context.l10n),
          isError: true,
        );
    }
  }
}

/// Tab 2 — the neighborhood feed (shared with the consumer surface).
class _FeedTab extends ConsumerStatefulWidget {
  const _FeedTab();

  @override
  ConsumerState<_FeedTab> createState() => _FeedTabState();
}

class _FeedTabState extends ConsumerState<_FeedTab> {
  Timer? _encodingPoll;

  @override
  void dispose() {
    _encodingPoll?.cancel();
    super.dispose();
  }

  // While any visible post still has a video encoding, refresh the feed every
  // few seconds so its poster thumbnail appears on its own.
  void _pollWhileEncoding(List<Post> rows) {
    final encoding = rows.any((p) {
      final j = p.videoJson;
      return j != null && j.contains('"processing":true');
    });
    if (encoding && _encodingPoll == null) {
      var tries = 0;
      _encodingPoll = Timer.periodic(const Duration(seconds: 5), (t) {
        if (!mounted || ++tries > 8) {
          t.cancel();
          _encodingPoll = null;
          return;
        }
        unawaited(ref.read(socialRepositoryProvider).refreshFeed());
      });
    } else if (!encoding) {
      _encodingPoll?.cancel();
      _encodingPoll = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final feed = ref.watch(feedProvider);
    feed.whenData(_pollWhileEncoding);
    return RefreshIndicator(
      onRefresh: () => ref.read(socialRepositoryProvider).refreshFeed(),
      child: feed.when(
        loading: () => const _LoadingGrid(),
        error: (_, _) => EmptyStateView(
          icon: AppIcons.social,
          title: l10n.feedEmptyTitle,
          message: l10n.feedEmptyBody,
        ),
        data: (rows) => rows.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.5,
                    child: EmptyStateView(
                      icon: AppIcons.social,
                      title: l10n.feedEmptyTitle,
                      message: l10n.feedEmptyBody,
                    ),
                  ),
                ],
              )
            : ListView.separated(
                padding: const EdgeInsets.only(top: Sp.s4, bottom: 96),
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: rows.length,
                separatorBuilder: (_, _) => Divider(
                  height: Sp.s16,
                  thickness: 0.5,
                  color: context.colors.outline.withValues(alpha: 0.4),
                ),
                itemBuilder: (_, i) => FeedPostCard(
                  key: ValueKey(rows[i].remoteId ?? '${rows[i].id}'),
                  post: rows[i],
                ),
              ),
      ),
    );
  }
}

/// A dashed "+" placeholder tile that fills a sparse grid and invites posting.
class _AddTile extends StatelessWidget {
  const _AddTile({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          color: context.colors.surfaceContainerHighest.withValues(alpha: 0.5),
          alignment: Alignment.center,
          child: Icon(
            AppIcons.add,
            color: context.colors.onSurface.withValues(alpha: 0.3),
          ),
        ),
      ),
    );
  }
}

class _PortfolioTile extends StatelessWidget {
  const _PortfolioTile({required this.post});

  final Post post;

  String? _firstPhoto() {
    for (final json in [post.afterPhotosJson, post.beforePhotosJson]) {
      if (json == null || json.isEmpty) continue;
      final decoded = jsonDecode(json);
      if (decoded is List && decoded.isNotEmpty) return '${decoded.first}';
    }
    return null;
  }

  /// Video poster + whether the clip is still encoding, for video-only posts.
  ({String? thumb, bool processing})? _video() {
    final json = post.videoJson;
    if (json == null || json.isEmpty) return null;
    final decoded = jsonDecode(json);
    if (decoded is! List || decoded.isEmpty) return null;
    final v = decoded.first;
    if (v is! Map) return null;
    final t = v['thumbnail'];
    return (
      thumb: (t is String && t.isNotEmpty) ? t : null,
      processing: v['processing'] == true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final photo = _firstPhoto();
    final video = _video();
    final thumb = photo ?? video?.thumb;
    // Instagram-tight: a flush square tile, no rounding, no caption overlay.
    return GestureDetector(
      onTap: post.remoteId == null
          ? null
          : () => context.push('/post/${post.remoteId}'),
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // The same image as the feed's, retry included: a plain
            // Image.network asked while the new post was still in review,
            // got a 403, and kept the camera on the tile until the screen was
            // left, with the photo long approved.
            if (thumb != null)
              PostPhoto(src: thumb, fallback: _TileFallback())
            else
              _TileFallback(),
            // A play glyph marks a video tile; a spinner if still encoding.
            if (video != null)
              Center(
                child: video.processing && thumb == null
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
              ),
            // Never uploaded: only this phone has it. Tapping it offers to
            // send it again or delete it.
            if (SocialRepository.isUnsent(post.remoteId) ||
                post.status == PostStatus.removed)
              ValueListenableBuilder<Set<String>>(
                valueListenable: SocialRepository.uploading,
                builder: (context, uploading, _) => _TileLabel(
                  text: uploading.contains(post.remoteId)
                      ? context.l10n.postPostingTile
                      : post.status == PostStatus.removed
                      ? context.l10n.postNotPublishedTile
                      : context.l10n.postNotPostedTile,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TileLabel extends StatelessWidget {
  const _TileLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: Sp.s4),
        color: Colors.black.withValues(alpha: 0.6),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: context.textStyles.labelSmall?.copyWith(color: Colors.white),
        ),
      ),
    );
  }
}

class _TileFallback extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.colors.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        AppIcons.camera,
        size: 28,
        color: context.colors.onSurface.withValues(alpha: 0.3),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => EmptyStateView(
    // Portfolio = your photographed work, so a camera reads truer than a globe.
    icon: AppIcons.camera,
    title: context.l10n.portfolioTitle,
    message: context.l10n.portfolioEmpty,
    actionLabel: context.l10n.postNewTitle,
    onAction: onAdd,
  );
}

class _LoadingGrid extends StatelessWidget {
  const _LoadingGrid();

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 2,
    padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s12, Sp.s16, Sp.s24),
    mainAxisSpacing: Sp.s12,
    crossAxisSpacing: Sp.s12,
    children: const [
      SkeletonCard(height: 160),
      SkeletonCard(height: 160),
      SkeletonCard(height: 160),
      SkeletonCard(height: 160),
    ],
  );
}

/// Tab 3 — the local leaderboard. There's no ranking backend yet, so rather
/// than fabricate competitors we surface the contractor's real standing (their
/// completed-job count this month as a podium-style rank card) and an honest
/// note that area rankings unlock as more pros join. Signed-out users see the
/// account wall.
// Kept (not deleted) so the tab can be re-enabled once area rankings ship;
// hidden from the UI for now (see TabController length above).
// ignore: unused_element
class _LeaderboardTab extends ConsumerWidget {
  const _LeaderboardTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (!ref.watch(isSignedInProvider)) {
      return EmptyStateView(
        icon: AppIcons.star,
        title: l10n.socialAnonTitle,
        message: l10n.socialAnonBody,
      );
    }
    final jobs = ref.watch(allJobsProvider).value ?? const <Job>[];
    final monthStart = () {
      final now = DateTime.now();
      return DateTime(now.year, now.month);
    }();
    final doneThisMonth = jobs
        .where(
          (j) =>
              j.status == JobStatus.completed &&
              j.completedAt != null &&
              !j.completedAt!.isBefore(monthStart),
        )
        .length;
    final lifetimeDone = jobs
        .where((j) => j.status == JobStatus.completed)
        .length;
    final name = ref.watch(authProvider)?.displayName ?? '';
    final myId = ref.watch(ownerUserIdProvider);
    final rating = ref.watch(contractorProfileProvider(myId)).value?.rating;

    return ListView(
      padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s16, Sp.s16, 96),
      children: [
        Row(
          children: [
            Icon(AppIcons.star, size: 20, color: context.portal.accent),
            const SizedBox(width: Sp.s8),
            Expanded(child: TitleText.m(l10n.leaderboardTitle)),
          ],
        ),
        const SizedBox(height: Sp.s6),
        BodyText.m(l10n.leaderboardBody, muted: true),
        const SizedBox(height: Sp.s20),
        // The contractor's own standing card.
        SectionCard(
          tonal: true,
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.portal.accent.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  AppIcons.star,
                  size: 20,
                  color: context.portal.accentStrong,
                ),
              ),
              const SizedBox(width: Sp.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LabelText.s(l10n.leaderboardYourRank, uppercase: true),
                    const SizedBox(height: Sp.s2),
                    TitleText.s(
                      name.isEmpty ? l10n.leaderboardThisMonth : name,
                    ),
                    const SizedBox(height: Sp.s2),
                    BodyText.s(
                      l10n.leaderboardJobsDone(doneThisMonth),
                      color: context.portal.accentStrong,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Sp.s12),
        // Real metrics so the tab has substance even before area rankings.
        Row(
          children: [
            Expanded(
              child: _LbStat(
                value: '$doneThisMonth',
                label: l10n.leaderboardStatThisMonth,
              ),
            ),
            const SizedBox(width: Sp.s10),
            Expanded(
              child: _LbStat(
                value: '$lifetimeDone',
                label: l10n.leaderboardStatLifetime,
              ),
            ),
            const SizedBox(width: Sp.s10),
            Expanded(
              child: _LbStat(
                value: rating == null ? '—' : rating.toStringAsFixed(1),
                label: l10n.leaderboardStatRating,
              ),
            ),
          ],
        ),
        const SizedBox(height: Sp.s20),
        // Honest forward-looking note (area rankings unlock as more pros join).
        SectionCard(
          child: Row(
            children: [
              Icon(AppIcons.mapPin, size: 18, color: context.portal.accent),
              const SizedBox(width: Sp.s12),
              Expanded(child: BodyText.s(l10n.leaderboardComingSoon)),
            ],
          ),
        ),
      ],
    );
  }
}

/// A compact metric card for the leaderboard stat row.
class _LbStat extends StatelessWidget {
  const _LbStat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => SectionCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TitleText.m(value, color: context.portal.accentStrong),
        const SizedBox(height: Sp.s2),
        LabelText.s(label, uppercase: true),
      ],
    ),
  );
}
