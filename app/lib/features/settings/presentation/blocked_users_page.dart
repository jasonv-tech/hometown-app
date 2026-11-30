import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/avatar_tile.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/features/social/data/blocked_users.dart';

/// Manage locally blocked feed authors (Privacy & security).
class BlockedUsersPage extends ConsumerWidget {
  const BlockedUsersPage({super.key});

  String _displayName(BuildContext context, String ownerId) =>
      ownerId.startsWith('user_')
      ? context.l10n.blockedProLabel(ownerId.substring(5))
      : ownerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final blocked = ref.watch(blockedUsersProvider).toList()..sort();
    return AppPageScaffold(
      title: l10n.blockedUsersTitle,
      scrollable: false,
      padding: EdgeInsets.zero,
      body: blocked.isEmpty
          ? EmptyStateView(
              icon: AppIcons.user,
              title: l10n.blockedUsersTitle,
              message: l10n.blockedUsersEmpty,
            )
          : ListView.separated(
              padding: const EdgeInsets.all(Sp.s16),
              itemCount: blocked.length,
              separatorBuilder: (_, _) => const SizedBox(height: Sp.s10),
              itemBuilder: (_, i) {
                final name = _displayName(context, blocked[i]);
                return SectionCard(
                  child: Row(
                    children: [
                      AvatarTile(label: name),
                      const SizedBox(width: Sp.s12),
                      Expanded(child: TitleText.s(name)),
                      TextButton(
                        onPressed: () => unawaited(
                          ref
                              .read(blockedUsersProvider.notifier)
                              .unblock(blocked[i]),
                        ),
                        child: Text(l10n.commonUnblock),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
