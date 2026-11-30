import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/config/app_links.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_network_image.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/avatar_tile.dart';
import 'package:hometown_workforce/core/widgets/photo_viewer.dart';
import 'package:hometown_workforce/features/auth/data/auth_controller.dart';
import 'package:hometown_workforce/features/discover/data/discover_repository.dart';
import 'package:hometown_workforce/features/social/data/social_graph_repository.dart';
import 'package:hometown_workforce/features/social/data/social_repository.dart';
import 'package:hometown_workforce/features/social/presentation/widgets/feed_cost_line.dart';
import 'package:hometown_workforce/features/social/presentation/widgets/feed_video.dart';
import 'package:hometown_workforce/features/social/presentation/widgets/post_moderation_menu.dart';
import 'package:share_plus/share_plus.dart';

/// A single feed entry: author + neighborhood, caption, a before/after image
/// carousel, a cost line that honors the post's price visibility, and the
/// engagement row (like, comment, share, book).
class FeedPostCard extends ConsumerWidget {
  const FeedPostCard({required this.post, this.onCommentTap, super.key});

  final Post post;

  /// Null in the feed (tap opens the detail); supplied on the detail page so
  /// tapping comment focuses the composer instead of re-pushing the route.
  final VoidCallback? onCommentTap;

  List<String> _photos(String? json) {
    if (json == null || json.isEmpty) return const [];
    final decoded = jsonDecode(json);
    if (decoded is! List) return const [];
    return decoded.map((e) => '$e').toList();
  }

  List<PostVideo> _videos(String? json) {
    if (json == null || json.isEmpty) return const [];
    final decoded = jsonDecode(json);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(PostVideo.fromJson)
        .where((v) => v.url.isNotEmpty || v.processing)
        .toList();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final before = _photos(post.beforePhotosJson);
    final after = _photos(post.afterPhotosJson);
    final videos = _videos(post.videoJson);
    final location = [
      post.neighborhood,
      post.city,
    ].whereType<String>().where((s) => s.isNotEmpty).join(', ');

    // Instagram-style post: full-bleed media, header + actions/caption padded.
    const pad = EdgeInsets.symmetric(horizontal: Sp.s14);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Sp.s14, Sp.s10, Sp.s6, Sp.s10),
          child: _AuthorRow(
            name: _authorName(context, ref),
            location: location,
            timestamp: Fmt.relativeShort(post.createdAt),
            onTap: post.ownerUserId.trim().isEmpty
                ? null
                : () => context.push(
                    '/contractor/${Uri.encodeComponent(post.ownerUserId.trim())}',
                  ),
            trailing: PostModerationMenu(post: post),
          ),
        ),
        if (SocialRepository.isUnsent(post.remoteId) &&
            post.ownerUserId == ref.watch(ownerUserIdProvider))
          _UnsentBanner(post: post)
        else if (post.status == PostStatus.removed &&
            post.ownerUserId == ref.watch(ownerUserIdProvider))
          _UnsentBanner(post: post, rejected: true),
        if (videos.isNotEmpty)
          FeedVideo(
            video: videos.first,
            height: MediaQuery.sizeOf(context).width.clamp(0.0, 480.0),
          )
        // A rejected post's photos cannot be served to anyone; drawing them
        // gave its author empty frames under the not-published note.
        else if ((before.isNotEmpty || after.isNotEmpty) &&
            post.status != PostStatus.removed)
          FeedPhotoCarousel(
            before: before,
            after: after,
            onDoubleTapLike: post.remoteId == null
                ? null
                : () => unawaited(
                    ref
                        .read(socialRepositoryProvider)
                        .setLiked(post.remoteId!, liked: true),
                  ),
          ),
        const SizedBox(height: Sp.s4),
        Padding(
          padding: pad,
          child: _EngagementRow(post: post, onCommentTap: onCommentTap),
        ),
        // A true before/after offers the immersive drag-to-compare detail.
        if (before.isNotEmpty && after.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: Sp.s6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => context.push(
                  '/discover/detail',
                  extra: BeforeAfterItem(
                    postId: post.remoteId ?? '${post.id}',
                    contractorId: post.ownerUserId.replaceFirst('user_', ''),
                    contractorName: _authorName(context, ref),
                    serviceTitle: post.caption ?? '',
                    serviceCategory: '',
                    beforePhotos: before,
                    afterPhotos: after,
                    city: post.city,
                    state: post.state,
                  ),
                ),
                icon: const Icon(AppIcons.image, size: 16),
                label: Text(context.l10n.discoverDragToCompare),
              ),
            ),
          ),
        if (post.caption != null && post.caption!.isNotEmpty)
          Padding(
            padding: pad,
            child: _HashtagCaption(text: post.caption!),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Sp.s14, Sp.s8, Sp.s14, Sp.s4),
          child: FeedCostLine(post: post),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Sp.s14, Sp.s8, Sp.s14, Sp.s4),
          child: _BookCta(post: post),
        ),
      ],
    );
  }

  String _authorName(BuildContext context, WidgetRef ref) {
    final name = (post.authorName ?? '').trim();
    if (name.isNotEmpty && name.toLowerCase() != 'you') {
      return name;
    }
    // The author's own post before the server has echoed it back carries no
    // name: it read "Pro #419" on Jason's own phone.
    if (post.ownerUserId == ref.watch(ownerUserIdProvider)) {
      final mine = ref.watch(authProvider)?.displayName.trim() ?? '';
      if (mine.isNotEmpty) return mine;
    }
    final id = post.ownerUserId;
    if (id.startsWith('user_')) {
      return context.l10n.feedProNumber(id.substring(5));
    }
    return context.l10n.feedLocalPro;
  }
}

class _AuthorRow extends StatelessWidget {
  const _AuthorRow({
    required this.name,
    required this.location,
    this.timestamp,
    this.onTap,
    this.trailing,
  });

  final String name;
  final String location;
  final String? timestamp;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final identity = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Rd.medium),
      child: Row(
        children: [
          AvatarTile(label: name),
          const SizedBox(width: Sp.s12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TitleText.s(name),
                if (location.isNotEmpty || timestamp != null) ...[
                  const SizedBox(height: Sp.s2),
                  Row(
                    children: [
                      if (location.isNotEmpty) ...[
                        Icon(
                          AppIcons.mapPin,
                          size: 12,
                          color: context.colors.onSurface.withValues(
                            alpha: 0.5,
                          ),
                        ),
                        const SizedBox(width: Sp.s4),
                        Flexible(child: BodyText.s(location, muted: true)),
                      ],
                      if (location.isNotEmpty && timestamp != null)
                        const BodyText.s('  ·  ', muted: true),
                      if (timestamp != null)
                        BodyText.s(timestamp!, muted: true),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    return Row(
      children: [
        Expanded(child: identity),
        ?trailing,
      ],
    );
  }
}

/// The photo strip of a feed post.
///
/// Public only so a test can pump it on its own: the phase badge it draws was
/// stamping "After" on every photo in the feed and that is worth pinning down.
@visibleForTesting
class FeedPhotoCarousel extends StatelessWidget {
  const FeedPhotoCarousel({
    required this.before,
    required this.after,
    super.key,
    this.onDoubleTapLike,
  });

  final List<String> before;
  final List<String> after;
  final VoidCallback? onDoubleTapLike;

  @override
  Widget build(BuildContext context) {
    final urls = [...before, ...after];
    // Full-bleed square media like Instagram; a slim dot row when there's more
    // than one photo.
    final size = MediaQuery.sizeOf(context).width;
    final side = size.clamp(0.0, 480.0);
    return _CarouselBody(
      urls: urls,
      before: before,
      // Only a post with both halves is a before/after. A plain post's photos
      // arrive in `after` too — the repository puts untyped media there so it
      // still shows — so labelling everything in that list stamped "After" on
      // every photo in the feed, the before ones included. If nobody said which
      // half a photo is, the honest answer is no label.
      labelled: before.isNotEmpty && after.isNotEmpty,
      side: side,
      onDoubleTapLike: onDoubleTapLike,
    );
  }
}

class _CarouselBody extends StatefulWidget {
  const _CarouselBody({
    required this.urls,
    required this.before,
    required this.labelled,
    required this.side,
    this.onDoubleTapLike,
  });
  final List<String> urls;
  final List<String> before;
  final bool labelled;
  final double side;
  final VoidCallback? onDoubleTapLike;

  @override
  State<_CarouselBody> createState() => _CarouselBodyState();
}

class _CarouselBodyState extends State<_CarouselBody> {
  final _controller = PageController();
  int _page = 0;
  bool _burst = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDoubleTap() {
    final cb = widget.onDoubleTapLike;
    if (cb == null) return;
    cb();
    unawaited(HapticFeedback.mediumImpact());
    setState(() => _burst = true);
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _burst = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final urls = widget.urls;
    return Column(
      children: [
        SizedBox(
          height: widget.side,
          width: double.infinity,
          child: PageView.builder(
            controller: _controller,
            itemCount: urls.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) {
              final isBefore = i < widget.before.length;
              return Stack(
                fit: StackFit.expand,
                children: [
                  GestureDetector(
                    onTap: () => unawaited(
                      PhotoViewer.show(
                        context,
                        [
                          for (final u in urls)
                            PostPhoto.isLocal(u)
                                ? FileImage(File(PostPhoto.path(u)))
                                : NetworkImage(u),
                        ],
                        initialIndex: i,
                      ),
                    ),
                    onDoubleTap: widget.onDoubleTapLike == null
                        ? null
                        : _onDoubleTap,
                    child: PostPhoto(src: urls[i], fallback: _ImageFallback()),
                  ),
                  // Center heart that pops on double-tap-to-like.
                  if (_burst)
                    Center(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.4, end: 1.2),
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.easeOutBack,
                        builder: (_, scale, _) => Transform.scale(
                          scale: scale,
                          child: Icon(
                            AppIcons.heartFill,
                            size: 96,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ),
                    ),
                  if (widget.labelled)
                    Positioned(
                      left: Sp.s10,
                      top: Sp.s10,
                      child: _PhaseBadge(isBefore: isBefore),
                    ),
                ],
              );
            },
          ),
        ),
        if (urls.length > 1) ...[
          const SizedBox(height: Sp.s8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < urls.length; i++)
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == _page
                        ? context.portal.accent
                        : context.colors.onSurface.withValues(alpha: 0.25),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _PhaseBadge extends StatelessWidget {
  const _PhaseBadge({required this.isBefore});

  final bool isBefore;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Sp.s10, vertical: Sp.s4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(Rd.pill),
      ),
      child: Text(
        isBefore ? context.l10n.feedBefore : context.l10n.feedAfter,
        style: context.textStyles.labelSmall?.copyWith(color: Colors.white),
      ),
    );
  }
}

/// A post photo from wherever it is: the server once it uploaded, this phone
/// until then. Only network images were ever drawn, so a post that had not
/// uploaded showed an empty frame with a camera in it.
class PostPhoto extends StatelessWidget {
  const PostPhoto({required this.src, required this.fallback, super.key});

  final String src;
  final Widget fallback;

  static bool isLocal(String src) =>
      src.startsWith('/') || src.startsWith('file://');

  static String path(String src) =>
      src.startsWith('file://') ? Uri.parse(src).toFilePath() : src;

  @override
  Widget build(BuildContext context) {
    if (isLocal(src)) {
      return Image.file(
        File(path(src)),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return AppNetworkImage(url: src, errorWidget: fallback);
  }
}

/// On the author's own post that never uploaded: say so, and offer the two
/// ways out, send it again or take it down.
class _UnsentBanner extends ConsumerStatefulWidget {
  const _UnsentBanner({required this.post, this.rejected = false});

  final Post post;

  /// Uploaded, then turned down in review: nothing to send again, only to
  /// delete and post with other photos.
  final bool rejected;

  @override
  ConsumerState<_UnsentBanner> createState() => _UnsentBannerState();
}

class _UnsentBannerState extends ConsumerState<_UnsentBanner> {
  bool _busy = false;

  Future<void> _run(Future<Result<Unit>> Function() action, String done) async {
    setState(() => _busy = true);
    Result<Unit> result;
    try {
      result = await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    switch (result) {
      case Success():
        if (done.isNotEmpty) AppSnackBar.success(context, done);
      case Fail(:final failure):
        AppSnackBar.show(
          context,
          failure.localized(context.l10n),
          isError: true,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: SocialRepository.uploading,
      builder: (context, uploading, _) =>
          _banner(context, posting: uploading.contains(widget.post.remoteId)),
    );
  }

  Widget _banner(BuildContext context, {required bool posting}) {
    final l10n = context.l10n;
    final repo = ref.read(socialRepositoryProvider);
    if (posting) {
      return Container(
        margin: const EdgeInsets.fromLTRB(Sp.s14, 0, Sp.s14, Sp.s10),
        padding: const EdgeInsets.all(Sp.s12),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(Rd.medium),
        ),
        child: Row(
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: Sp.s10),
            Expanded(child: BodyText.m(l10n.postPosting)),
          ],
        ),
      );
    }
    return Container(
      margin: const EdgeInsets.fromLTRB(Sp.s14, 0, Sp.s14, Sp.s10),
      padding: const EdgeInsets.fromLTRB(Sp.s12, Sp.s10, Sp.s6, Sp.s6),
      decoration: BoxDecoration(
        color: context.colors.errorContainer,
        borderRadius: BorderRadius.circular(Rd.medium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BodyText.m(
            widget.rejected ? l10n.postNotPublished : l10n.postNotPosted,
            color: context.colors.onErrorContainer,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: _busy
                    ? null
                    : () => _run(
                        () => repo.deletePost(widget.post.remoteId!),
                        l10n.postDeleted,
                      ),
                child: Text(l10n.commonDelete),
              ),
              if (!widget.rejected)
                FilledButton(
                  onPressed: _busy
                      ? null
                      : () => _run(() => repo.retryPost(widget.post), ''),
                  child: _busy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.commonRetry),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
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

class _EngagementRow extends ConsumerStatefulWidget {
  const _EngagementRow({required this.post, this.onCommentTap});

  final Post post;
  final VoidCallback? onCommentTap;

  @override
  ConsumerState<_EngagementRow> createState() => _EngagementRowState();
}

class _EngagementRowState extends ConsumerState<_EngagementRow> {
  bool? _likedOverride;
  bool _saved = false;
  bool _likeBump = false;

  Post get post => widget.post;
  bool get _liked => _likedOverride ?? post.likedByMe;
  int get _likeCount {
    final base = post.likeCount;
    if (_likedOverride == null || _likedOverride == post.likedByMe) return base;
    return (_likedOverride! ? base + 1 : base - 1).clamp(0, 1 << 30);
  }

  Future<void> _toggleLike() async {
    if (post.remoteId == null) return;
    final next = !_liked;
    setState(() {
      _likedOverride = next;
      _likeBump = true;
    });
    unawaited(HapticFeedback.lightImpact());
    Future.delayed(const Duration(milliseconds: 180), () {
      if (mounted) setState(() => _likeBump = false);
    });
    await ref
        .read(socialRepositoryProvider)
        .setLiked(post.remoteId!, liked: next);
  }

  Future<void> _toggleSave() async {
    if (post.remoteId == null) return;
    final next = !_saved;
    setState(() => _saved = next);
    unawaited(HapticFeedback.selectionClick());
    final repo = ref.read(socialGraphRepositoryProvider);
    final r = next
        ? await repo.savePost(post.remoteId!)
        : await repo.unsavePost(post.remoteId!);
    if (mounted && r is Fail) setState(() => _saved = !next);
  }

  Future<void> _share() {
    final caption = post.caption ?? context.l10n.feedShareFallback;
    final remoteId = post.remoteId;
    final text = remoteId == null
        ? caption
        : '$caption\n${AppLinks.postLink(remoteId)}';
    return SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        AnimatedScale(
          scale: _likeBump ? 1.25 : 1.0,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          child: _IconAction(
            icon: _liked ? AppIcons.heartFill : AppIcons.heart,
            label: _likeCount == 0 ? '' : '$_likeCount',
            tooltip: l10n.feedLike,
            active: _liked,
            onTap: post.remoteId == null ? null : _toggleLike,
          ),
        ),
        const SizedBox(width: Sp.s4),
        _IconAction(
          icon: AppIcons.messages,
          label: post.commentCount == 0 ? '' : '${post.commentCount}',
          tooltip: l10n.feedComment,
          onTap:
              widget.onCommentTap ??
              (post.remoteId == null
                  ? null
                  : () => context.push('/post/${post.remoteId}')),
        ),
        const SizedBox(width: Sp.s4),
        _IconAction(
          icon: AppIcons.share,
          label: '',
          tooltip: l10n.feedShare,
          onTap: _share,
        ),
        const Spacer(),
        _IconAction(
          icon: _saved ? AppIcons.bookmarkFill : AppIcons.bookmark,
          label: '',
          tooltip: _saved ? l10n.feedSaved : l10n.feedSave,
          active: _saved,
          onTap: post.remoteId == null ? null : _toggleSave,
        ),
      ],
    );
  }
}

/// The book/reserve CTA for a post — its own row under the cost line so the
/// engagement row stays purely like/comment/share/save (Instagram pattern).
class _BookCta extends ConsumerWidget {
  const _BookCta({required this.post});
  final Post post;

  bool _isMine(String me) {
    final owner = post.ownerUserId.trim();
    return owner == me || owner == 'user_$me';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final id = post.ownerUserId.trim();
    if (id.isEmpty || _isMine(ref.watch(ownerUserIdProvider))) {
      return const SizedBox.shrink();
    }
    return SizedBox(
      width: double.infinity,
      child: FilledButton.tonal(
        onPressed: () => context.push('/contractor/${Uri.encodeComponent(id)}'),
        child: Text(l10n.feedBookThis),
      ),
    );
  }
}

class _IconAction extends StatelessWidget {
  const _IconAction({
    required this.icon,
    required this.label,
    required this.tooltip,
    this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final String tooltip;
  final VoidCallback? onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active
        ? context.portal.accent
        : context.colors.onSurface.withValues(alpha: 0.75);
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(Rd.pill),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Sp.s8,
            vertical: Sp.s6,
          ),
          child: Row(
            children: [
              Icon(icon, size: 24, color: color),
              if (label.isNotEmpty) ...[
                const SizedBox(width: Sp.s4),
                LabelText.s(label, color: color),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A caption that renders #hashtags as tappable links opening the hashtag feed.
class _HashtagCaption extends StatefulWidget {
  const _HashtagCaption({required this.text});
  final String text;

  @override
  State<_HashtagCaption> createState() => _HashtagCaptionState();
}

class _HashtagCaptionState extends State<_HashtagCaption> {
  final _recognizers = <TapGestureRecognizer>[];
  bool _expanded = false;

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
    final base = context.textStyles.bodyMedium;
    final linkStyle = base?.copyWith(
      color: context.portal.accent,
      fontWeight: FontWeight.w600,
    );
    final spans = <InlineSpan>[];
    // Split on whitespace but keep it, so the caption reads naturally.
    final pattern = RegExp(r'(#[\w]+)');
    var last = 0;
    for (final m in pattern.allMatches(widget.text)) {
      if (m.start > last) {
        spans.add(TextSpan(text: widget.text.substring(last, m.start)));
      }
      final tag = m.group(0)!;
      final slug = tag.substring(1).toLowerCase();
      final rec = TapGestureRecognizer()
        ..onTap = () => context.push('/social/hashtag/$slug');
      _recognizers.add(rec);
      spans.add(TextSpan(text: tag, style: linkStyle, recognizer: rec));
      last = m.end;
    }
    if (last < widget.text.length) {
      spans.add(TextSpan(text: widget.text.substring(last)));
    }

    final rich = Text.rich(
      TextSpan(style: base, children: spans),
      maxLines: _expanded ? null : 2,
      overflow: _expanded ? TextOverflow.clip : TextOverflow.ellipsis,
    );

    // Show a "more" affordance only when the caption is long enough to clip.
    return LayoutBuilder(
      builder: (context, constraints) {
        final tp = TextPainter(
          text: TextSpan(text: widget.text, style: base),
          maxLines: 2,
          textDirection: Directionality.of(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = tp.didExceedMaxLines;
        if (!overflows) return rich;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            rich,
            const SizedBox(height: 2),
            GestureDetector(
              onTap: () => setState(() => _expanded = !_expanded),
              child: BodyText.s(
                _expanded
                    ? context.l10n.feedShowLess
                    : context.l10n.feedShowMore,
                muted: true,
              ),
            ),
          ],
        );
      },
    );
  }
}
