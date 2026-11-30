import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/confirm_dialog.dart';
import 'package:hometown_workforce/features/social/data/blocked_users.dart';
import 'package:hometown_workforce/features/social/data/social_graph_repository.dart';
import 'package:hometown_workforce/features/social/data/social_repository.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Overflow menu on every feed post: report for moderation + block the
/// author (Apple UGC Guideline 1.2). Hidden on the user's own posts and on
/// local-only rows that have no remote id yet.
class PostModerationMenu extends ConsumerWidget {
  const PostModerationMenu({required this.post, super.key});

  final Post post;

  Future<void> _report(BuildContext context, WidgetRef ref) async {
    final reason = await _ReportReasonSheet.show(context);
    if (reason == null || !context.mounted) return;
    final messenger = context;
    final result = await ref
        .read(socialRepositoryProvider)
        .report(post.remoteId!, reason);
    await ref.read(hiddenPostsProvider.notifier).hide(post.remoteId!);
    if (!messenger.mounted) return;
    switch (result) {
      case Success():
        AppSnackBar.success(messenger, messenger.l10n.reportSubmitted);
      case Fail(:final failure):
        AppSnackBar.show(messenger, failure.localized(context.l10n), isError: true);
    }
  }

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final id = post.remoteId;
    if (id == null) return;
    final result =
        await ref.read(socialGraphRepositoryProvider).savePost(id);
    if (!context.mounted) return;
    switch (result) {
      case Success():
        AppSnackBar.success(context, context.l10n.feedSaved);
      case Fail(:final failure):
        AppSnackBar.show(context, failure.localized(context.l10n),
            isError: true);
    }
  }

  Future<void> _block(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.blockUserConfirmTitle),
        content: Text(l10n.blockUserConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.commonBlock),
          ),
        ],
      ),
    );
    if (!(ok ?? false) || !context.mounted) return;
    // Hide locally for an instant effect, and block on the server so the
    // author disappears from the feed everywhere (both directions).
    await ref
        .read(blockedUsersProvider.notifier)
        .block(prefixedUserId(post.ownerUserId));
    unawaited(
      ref
          .read(socialGraphRepositoryProvider)
          .block(bareUserId(post.ownerUserId)),
    );
    if (context.mounted) AppSnackBar.success(context, l10n.blockUserDone);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (post.remoteId == null) return const SizedBox.shrink();
    final isMine = post.ownerUserId == ref.watch(ownerUserIdProvider);
    final l10n = context.l10n;
    return PopupMenuButton<String>(
      icon: Icon(
        AppIcons.more,
        size: 20,
        color: context.colors.onSurface.withValues(alpha: 0.6),
      ),
      tooltip: l10n.reportPostAction,
      onSelected: (value) => unawaited(switch (value) {
        'save' => _save(context, ref),
        'report' => _report(context, ref),
        'delete' => _confirmDelete(context, ref),
        _ => _block(context, ref),
      }),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'save',
          child: Row(
            children: [
              const Icon(PhosphorIconsRegular.bookmarkSimple, size: 18),
              const SizedBox(width: Sp.s10),
              Text(l10n.feedSave),
            ],
          ),
        ),
        // The author gets Delete; everyone else gets Report + Block.
        if (isMine)
          PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(PhosphorIconsRegular.trash,
                    size: 18, color: context.colors.error),
                const SizedBox(width: Sp.s10),
                Text(l10n.postDelete,
                    style: TextStyle(color: context.colors.error)),
              ],
            ),
          )
        else ...[
          PopupMenuItem(
            value: 'report',
            child: Row(
              children: [
                const Icon(PhosphorIconsRegular.flag, size: 18),
                const SizedBox(width: Sp.s10),
                Text(l10n.reportPostAction),
              ],
            ),
          ),
          PopupMenuItem(
            value: 'block',
            child: Row(
              children: [
                const Icon(PhosphorIconsRegular.prohibit, size: 18),
                const SizedBox(width: Sp.s10),
                Text(l10n.blockUserAction),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await ConfirmDialog.show(
      context,
      title: l10n.postDeleteConfirmTitle,
      message: l10n.postDeleteConfirmBody,
      confirmLabel: l10n.commonDelete,
      destructive: true,
    );
    if (ok != true || !context.mounted) return;
    final result =
        await ref.read(socialRepositoryProvider).deletePost(post.remoteId!);
    if (!context.mounted) return;
    switch (result) {
      case Success():
        AppSnackBar.success(context, l10n.postDeleted);
      case Fail(:final failure):
        AppSnackBar.show(context, failure.localized(l10n), isError: true);
    }
  }
}

/// Reason picker for a post report.
class _ReportReasonSheet extends StatelessWidget {
  const _ReportReasonSheet();

  static Future<String?> show(BuildContext context) =>
      showModalBottomSheet<String>(
        context: context,
        showDragHandle: true,
        useSafeArea: true,
        builder: (_) => const _ReportReasonSheet(),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reasons = <(String, String)>[
      ('spam', l10n.reportReasonSpam),
      ('inappropriate', l10n.reportReasonInappropriate),
      ('scam', l10n.reportReasonScam),
      ('other', l10n.reportReasonOther),
    ];
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.s20, Sp.s4, Sp.s20, Sp.s8),
            child: TitleText.m(l10n.reportPostTitle),
          ),
          for (final (code, label) in reasons)
            ListTile(
              title: Text(label),
              minTileHeight: 52,
              onTap: () => Navigator.of(context).pop(code),
            ),
          const SizedBox(height: Sp.s8),
        ],
      ),
    );
  }
}
