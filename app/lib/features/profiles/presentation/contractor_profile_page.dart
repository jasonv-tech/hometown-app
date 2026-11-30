import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/widgets/action_sheets.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/avatar_tile.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/photo_viewer.dart';
import 'package:hometown_workforce/core/widgets/premium_gate.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/features/chat/data/chat_repository.dart';
import 'package:hometown_workforce/features/profiles/data/profiles_api.dart';
import 'package:hometown_workforce/features/social/data/blocked_users.dart';
import 'package:hometown_workforce/features/social/data/social_graph_repository.dart';
import 'package:hometown_workforce/features/social/presentation/widgets/profile_header.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// The public, consumer-facing contractor profile: hero avatar + verified pill
/// + rating, message/book CTAs, a portfolio grid, and reviews. Online-only;
/// degrades to an error empty state offline.
class ContractorProfilePage extends ConsumerWidget {
  const ContractorProfilePage({required this.userId, super.key});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final profile = ref.watch(contractorProfileProvider(userId));
    final signedIn =
        gateReasonFor(ref, GateTier.signedIn) == GateReason.unlocked;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.contractorProfilePortfolio)),
      body: profile.when(
        loading: () => const _ProfileSkeleton(),
        // A load failure for an anonymous viewer is most likely an auth wall —
        // show a sign-in teaser with a recovery path, not a bare error icon.
        error: (e, _) => signedIn
            ? EmptyStateView(
                icon: AppIcons.user,
                title:
                    e is Failure ? e.localized(context.l10n) : l10n.errorGeneric,
                actionLabel: l10n.commonRetry,
                onAction: () =>
                    ref.invalidate(contractorProfileProvider(userId)),
              )
            : const Padding(
                padding: EdgeInsets.all(Sp.s16),
                child: PremiumTeaser(reason: GateReason.needsSignIn),
              ),
        data: (data) => _ProfileBody(profile: data, userId: userId),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.profile, required this.userId});

  final ContractorProfile profile;
  final String userId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Localized fallback when the API gave no name (data layer returns '').
    final displayName =
        profile.name.trim().isEmpty ? l10n.feedLocalPro : profile.name;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              // Premium Instagram-grade header — kept pro: the booking CTA and
              // reviews still anchor the page.
              ProfileHeader(
                name: displayName,
                avatarUrl: profile.avatarUrl,
                posts: profile.portfolioPhotos.length,
                followers: profile.followers,
                following: profile.following,
                verified: profile.verified,
                rating: profile.rating,
                reviewCount: profile.reviewCount,
                headline: profile.headline,
                bio: profile.bio,
                yearsExperience: profile.yearsExperience,
                availableForCollab: profile.availableForCollab,
                actions:
                    profile.isSelf ? null : _SocialActions(profile: profile),
              ),
              const SizedBox(height: Sp.s16),
              _PortfolioGrid(photos: profile.portfolioPhotos),
              if (profile.reviews.isNotEmpty) ...[
                const SizedBox(height: Sp.s24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Sp.s16),
                  child: LabelText.m(
                    '${l10n.contractorProfileReviews} (${profile.reviewCount})',
                    uppercase: true,
                  ),
                ),
                const SizedBox(height: Sp.s12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Sp.s16),
                  child: _Reviews(reviews: profile.reviews),
                ),
              ],
              const SizedBox(height: Sp.s24),
            ],
          ),
        ),
        // D10: the book/message CTA stays pinned so it's always one tap away —
        // the pro focus of the network. Hidden on your own profile.
        if (!profile.isSelf)
          _StickyCtaBar(userId: userId, name: displayName),
      ],
    );
  }
}

/// A pinned bar with the message + book actions, raised above the surface with
/// a top divider so it reads as a sticky footer.
class _StickyCtaBar extends ConsumerStatefulWidget {
  const _StickyCtaBar({required this.userId, required this.name});

  final String userId;
  final String name;

  @override
  ConsumerState<_StickyCtaBar> createState() => _StickyCtaBarState();
}

class _StickyCtaBarState extends ConsumerState<_StickyCtaBar> {
  bool _opening = false;

  Future<void> _message() async {
    setState(() => _opening = true);
    final result = await ref.read(chatRepositoryProvider).createDirectMessage(
          peerId: widget.userId,
          peerName: widget.name,
        );
    if (!mounted) return;
    setState(() => _opening = false);
    switch (result) {
      case Success(:final value):
        unawaited(context.push('/messages/$value'));
      case Fail(:final failure):
        AppSnackBar.show(context, failure.localized(context.l10n),
            isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: EdgeInsets.fromLTRB(
        Sp.s16,
        Sp.s12,
        Sp.s16,
        Sp.s12 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(
          top: BorderSide(color: context.colors.outline),
        ),
        // Soft upward shadow so content visibly passes beneath the sticky bar.
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _opening ? null : () => unawaited(_message()),
              icon: _opening
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(AppIcons.messages, size: 18),
              label: Text(l10n.contractorProfileMessage),
            ),
          ),
          const SizedBox(width: Sp.s12),
          Expanded(
            child: FilledButton.icon(
              onPressed: () => unawaited(context.push(
                AppRoutes.searchResults.path,
                extra: {'prompt': l10n.contractorBookPrompt(widget.name)},
              )),
              icon: const Icon(AppIcons.schedule, size: 18),
              label: Text(l10n.contractorProfileBook),
            ),
          ),
        ],
      ),
    );
  }
}


class _PortfolioGrid extends StatelessWidget {
  const _PortfolioGrid({required this.photos});

  final List<String> photos;

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(Sp.s32),
        child: Center(
          child: BodyText.s(context.l10n.portfolioEmpty, muted: true),
        ),
      );
    }
    // Instagram-tight grid: square tiles, 2px hairline gaps, edge to edge.
    // Tapping opens a full-screen swipeable viewer at that photo.
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 2,
      crossAxisSpacing: 2,
      children: [
        for (var i = 0; i < photos.length; i++)
          GestureDetector(
            onTap: () => unawaited(PhotoViewer.show(
              context,
              [for (final u in photos) NetworkImage(u)],
              initialIndex: i,
            )),
            child: Image.network(
              photos[i],
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _Fallback(),
              loadingBuilder: (_, child, progress) =>
                  progress == null ? child : _Fallback(),
            ),
          ),
      ],
    );
  }
}

class _Fallback extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    color: context.colors.surfaceContainerHighest,
    alignment: Alignment.center,
    child: Icon(
      AppIcons.camera,
      size: 22,
      color: context.colors.onSurface.withValues(alpha: 0.3),
    ),
  );
}

class _Reviews extends StatelessWidget {
  const _Reviews({required this.reviews});

  final List<ProfileReview> reviews;

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) {
      return BodyText.s(context.l10n.contractorNoReviews, muted: true);
    }
    return Column(
      children: [
        for (final r in reviews)
          Padding(
            padding: const EdgeInsets.only(bottom: Sp.s10),
            child: SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AvatarTile(label: r.author, size: 28),
                      const SizedBox(width: Sp.s8),
                      Expanded(child: TitleText.s(r.author, maxLines: 1)),
                      if (r.rating != null)
                        Row(
                          children: [
                            Icon(
                              AppIcons.star,
                              size: 14,
                              color: context.portal.accent,
                            ),
                            const SizedBox(width: Sp.s4),
                            BodyText.s(r.rating!.toStringAsFixed(1)),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: Sp.s6),
                  BodyText.m(r.body),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Follow / Connect actions + follower counts + an overflow (block) for another
/// contractor's profile. Optimistic; reverts on failure.
class _SocialActions extends ConsumerStatefulWidget {
  const _SocialActions({required this.profile});
  final ContractorProfile profile;

  @override
  ConsumerState<_SocialActions> createState() => _SocialActionsState();
}

class _SocialActionsState extends ConsumerState<_SocialActions> {
  late bool _following = widget.profile.isFollowing;
  bool _busy = false;
  bool _connectSent = false;

  Future<void> _toggleFollow() async {
    if (_busy) return;
    final repo = ref.read(socialGraphRepositoryProvider);
    final wasFollowing = _following;
    setState(() {
      _busy = true;
      _following = !wasFollowing;
    });
    final id = bareUserId(widget.profile.userId);
    final result =
        wasFollowing ? await repo.unfollow(id) : await repo.follow(id);
    if (!mounted) return;
    setState(() {
      _busy = false;
      switch (result) {
        case Success():
          break;
        case Fail():
          _following = wasFollowing;
      }
    });
  }

  Future<void> _connect() async {
    final result = await ref
        .read(socialGraphRepositoryProvider)
        .requestConnection(bareUserId(widget.profile.userId));
    if (!mounted) return;
    switch (result) {
      case Success():
        setState(() => _connectSent = true);
        AppSnackBar.success(context, context.l10n.profileConnectSent);
      case Fail(:final failure):
        AppSnackBar.show(context, failure.localized(context.l10n),
            isError: true);
    }
  }

  Future<void> _block() async {
    await ref
        .read(blockedUsersProvider.notifier)
        .block(prefixedUserId(widget.profile.userId));
    final result = await ref
        .read(socialGraphRepositoryProvider)
        .block(bareUserId(widget.profile.userId));
    if (!mounted) return;
    switch (result) {
      case Success():
        AppSnackBar.show(context, context.l10n.profileBlocked);
        if (context.canPop()) context.pop();
      case Fail(:final failure):
        AppSnackBar.show(context, failure.localized(context.l10n),
            isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Stats + collab live in the header now; this is purely the action row.
    return Row(
      children: [
        Expanded(
          child: _following
              ? OutlinedButton(
                  onPressed: _busy ? null : _toggleFollow,
                  child: Text(l10n.profileFollowing),
                )
              : FilledButton(
                  onPressed: _busy ? null : _toggleFollow,
                  child: Text(l10n.profileFollow),
                ),
        ),
        const SizedBox(width: Sp.s12),
        Expanded(
          child: OutlinedButton(
            onPressed: _connectSent ? null : () => unawaited(_connect()),
            child: Text(_connectSent
                ? l10n.profileConnectPending
                : l10n.profileConnect),
          ),
        ),
        const SizedBox(width: Sp.s4),
        RowActionMenu(
          actions: [
            RowAction(
              label: l10n.profileBlock,
              icon: AppIcons.lock,
              destructive: true,
              onTap: () => unawaited(_block()),
            ),
          ],
        ),
      ],
    );
  }
}

/// A shimmering placeholder that mirrors the real profile layout (cover band,
/// ringed avatar, three stats, a 3×3 grid) so the load reads as intentional.
class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    final surface = context.colors.surfaceContainerHighest;
    Widget box(double w, double h, [double r = 8]) => Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(r),
          ),
        );
    return Skeletonizer(
      effect: context.reduceMotion
          ? const SolidColorEffect(color: Color(0x22000000))
          : null,
      child: ListView(
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Container(height: 96, color: surface),
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.s16, 0, Sp.s16, 0),
            child: Transform.translate(
              offset: const Offset(0, -28),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  box(84, 84, 42),
                  const SizedBox(width: Sp.s16),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [box(36, 36), box(36, 36), box(36, 36)],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.s16, 0, Sp.s16, Sp.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [box(160, 18), const SizedBox(height: Sp.s8), box(220, 12)],
            ),
          ),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 2,
            crossAxisSpacing: 2,
            children: [for (var i = 0; i < 9; i++) box(0, 0, 0)],
          ),
        ],
      ),
    );
  }
}
