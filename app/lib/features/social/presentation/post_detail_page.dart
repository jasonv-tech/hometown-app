import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/avatar_tile.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/premium_gate.dart';
import 'package:hometown_workforce/core/widgets/status_pill.dart';
import 'package:hometown_workforce/features/social/data/social_repository.dart';
import 'package:hometown_workforce/features/social/presentation/widgets/feed_post_card.dart';

/// The full post + its comment thread, with an inline add-comment field.
/// Comments are Drift-backed; pending ones show a "Sending" pill until the
/// outbox drains them.
class PostDetailPage extends ConsumerStatefulWidget {
  const PostDetailPage({required this.remoteId, super.key});

  final String remoteId;

  @override
  ConsumerState<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends ConsumerState<PostDetailPage> {
  final _input = TextEditingController();
  final _inputFocus = FocusNode();
  bool _sending = false;

  Timer? _encodingPoll;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final repo = ref.read(socialRepositoryProvider);
      unawaited(repo.refreshComments(widget.remoteId));
      unawaited(repo.refreshPost(widget.remoteId));
      // A freshly-posted video shows "Encoding…"; poll a few times so it flips
      // to ready on its own without the user pulling to refresh.
      var tries = 0;
      _encodingPoll = Timer.periodic(const Duration(seconds: 5), (t) {
        if (!mounted || ++tries > 6) {
          t.cancel();
          return;
        }
        unawaited(repo.refreshPost(widget.remoteId));
      });
    });
  }

  @override
  void dispose() {
    _encodingPoll?.cancel();
    _input.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  void _focusComposer() => _inputFocus.requestFocus();

  Future<void> _deleteComment(Comment comment) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.commentDeleteTitle),
        content: Text(l10n.commentDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final remoteId = comment.remoteId;
    if (remoteId == null) return;
    final result = await ref
        .read(socialRepositoryProvider)
        .deleteComment(widget.remoteId, remoteId);
    if (!mounted) return;
    if (result case Fail(:final failure)) {
      AppSnackBar.show(context, failure.localized(context.l10n), isError: true);
    }
  }

  /// Pull-to-refresh: re-fetch the post (so an encoding video flips to ready)
  /// and its comments.
  Future<void> _refresh() async {
    final repo = ref.read(socialRepositoryProvider);
    await Future.wait([
      repo.refreshPost(widget.remoteId),
      repo.refreshComments(widget.remoteId),
    ]);
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    // Clear optimistically so the field feels instant; the pending comment
    // already shows in the list via the Drift stream.
    _input.clear();
    setState(() => _sending = true);
    await ref.read(socialRepositoryProvider).comment(widget.remoteId, text);
    if (mounted) {
      setState(() => _sending = false);
      _inputFocus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final post = ref.watch(postByRemoteIdProvider(widget.remoteId));
    // Deleted from this screen (the menu, or the not-posted banner): the post
    // it shows is gone, so go back to where it was opened from instead of
    // standing on "Something went wrong".
    ref.listen(postByRemoteIdProvider(widget.remoteId), (prev, next) {
      // Only when this page is the one in front: a sheet over it, or a second
      // page above it, is not this page to close.
      if (prev?.value != null &&
          next.hasValue &&
          next.value == null &&
          (ModalRoute.of(context)?.isCurrent ?? false)) {
        Navigator.of(context).pop();
      }
    });
    final comments = ref.watch(commentsProvider(widget.remoteId));
    // Anyone can read the thread, but commenting needs an account (otherwise
    // the comment silently never syncs) — so anon gets an inline sign-in
    // teaser where the input would be, instead of a no-op text field.
    final canComment =
        gateReasonFor(ref, GateTier.signedIn) == GateReason.unlocked;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.feedCommentsTitle)),
      body: Column(
        children: [
          Expanded(
            child: post.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => EmptyStateView(
                icon: AppIcons.social,
                title: l10n.errorGeneric,
              ),
              data: (row) => row == null
                  ? EmptyStateView(
                      icon: AppIcons.social,
                      title: l10n.errorGeneric,
                    )
                  : RefreshIndicator(
                      onRefresh: _refresh,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: Sp.s24),
                        children: [
                          // The card bleeds full-width like the feed; only the
                          // comments get the standard horizontal inset.
                          FeedPostCard(post: row, onCommentTap: _focusComposer),
                          const SizedBox(height: Sp.s8),
                          Divider(
                            height: Sp.s16,
                            thickness: 0.5,
                            color: context.colors.outline.withValues(
                              alpha: 0.4,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Sp.s16,
                            ),
                            child: _CommentList(
                              comments: comments,
                              currentUserId: ref.watch(ownerUserIdProvider),
                              postOwnerId: row.ownerUserId,
                              onDelete: _deleteComment,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          if (canComment)
            _CommentInput(
              controller: _input,
              focusNode: _inputFocus,
              sending: _sending,
              onSend: _send,
            )
          else
            const SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.all(Sp.s12),
                child: PremiumTeaser(
                  reason: GateReason.needsSignIn,
                  next: '/post',
                  compact: true,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CommentList extends StatelessWidget {
  const _CommentList({
    required this.comments,
    required this.currentUserId,
    required this.postOwnerId,
    required this.onDelete,
  });

  final AsyncValue<List<Comment>> comments;
  final String currentUserId;
  final String postOwnerId;
  final ValueChanged<Comment> onDelete;

  @override
  Widget build(BuildContext context) {
    return comments.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (rows) {
        if (rows.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: Sp.s12),
            child: BodyText.s(
              context.l10n.feedNoCommentsYet,
              muted: true,
              align: TextAlign.center,
            ),
          );
        }
        return Column(
          children: [
            for (final c in rows)
              _CommentTile(
                comment: c,
                // Delete is allowed for the comment's author OR the post owner.
                canDelete:
                    c.ownerUserId == currentUserId ||
                    postOwnerId == currentUserId,
                onDelete: () => onDelete(c),
              ),
          ],
        );
      },
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({
    required this.comment,
    required this.canDelete,
    required this.onDelete,
  });

  final Comment comment;
  final bool canDelete;
  final VoidCallback onDelete;

  String _authorLabel(BuildContext context, Comment comment) {
    // Pending optimistic rows persist the legacy 'You' marker; localize at
    // render time.
    if (comment.pending || comment.authorName == 'You') {
      return context.l10n.commentYou;
    }
    return comment.authorName.isEmpty
        ? context.l10n.feedLocalPro
        : comment.authorName;
  }

  void _openProfile(BuildContext context) {
    final id = comment.ownerUserId.trim();
    // Optimistic 'You'/local rows have the raw provider id; still valid.
    if (id.isEmpty || comment.pending) return;
    unawaited(context.push('/contractor/${Uri.encodeComponent(id)}'));
  }

  @override
  Widget build(BuildContext context) {
    final label = _authorLabel(context, comment);
    return Opacity(
      opacity: comment.pending ? 0.6 : 1,
      child: Padding(
        padding: const EdgeInsets.only(bottom: Sp.s14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => _openProfile(context),
              child: AvatarTile(label: label, size: 32),
            ),
            const SizedBox(width: Sp.s10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: GestureDetector(
                          onTap: () => _openProfile(context),
                          child: TitleText.s(label, maxLines: 1),
                        ),
                      ),
                      const SizedBox(width: Sp.s8),
                      BodyText.s(
                        Fmt.relativeShort(comment.createdAt),
                        muted: true,
                      ),
                      if (comment.pending) ...[
                        const SizedBox(width: Sp.s8),
                        StatusPill(context.l10n.feedSending),
                      ],
                    ],
                  ),
                  const SizedBox(height: Sp.s2),
                  BodyText.m(comment.body),
                ],
              ),
            ),
            // 3-dot menu — only when the viewer can moderate this comment.
            if (canDelete)
              SizedBox(
                width: 32,
                height: 32,
                child: PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    AppIcons.more,
                    size: 18,
                    color: context.colors.onSurfaceVariant,
                  ),
                  onSelected: (v) {
                    if (v == 'delete') onDelete();
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            AppIcons.delete,
                            size: 16,
                            color: context.colors.error,
                          ),
                          const SizedBox(width: Sp.s8),
                          Text(context.l10n.commonDelete),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CommentInput extends StatelessWidget {
  const _CommentInput({
    required this.controller,
    required this.focusNode,
    required this.sending,
    required this.onSend,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool sending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(Sp.s12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: context.l10n.feedAddCommentHint,
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Rd.pill),
                    borderSide: BorderSide.none,
                  ),
                ),
                onSubmitted: (_) => onSend(),
              ),
            ),
            const SizedBox(width: Sp.s8),
            IconButton.filled(
              onPressed: sending ? null : onSend,
              icon: sending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(AppIcons.forward),
            ),
          ],
        ),
      ),
    );
  }
}
