import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/avatar_tile.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/core/widgets/skeleton_loader.dart';
import 'package:hometown_workforce/features/social/data/social_graph_repository.dart';

/// Your professional network: accepted connections + incoming requests to
/// accept or decline. Deep-link target for connection notifications.
class ConnectionsPage extends ConsumerStatefulWidget {
  const ConnectionsPage({super.key});

  @override
  ConsumerState<ConnectionsPage> createState() => _ConnectionsPageState();
}

class _ConnectionsPageState extends ConsumerState<ConnectionsPage> {
  late Future<Result<List<SocialUser>>> _connections;
  late Future<Result<List<SocialUser>>> _requests;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final repo = ref.read(socialGraphRepositoryProvider);
    _connections = repo.connections();
    _requests = repo.connectionRequests();
  }

  Future<void> _refresh() async {
    setState(_load);
    await Future.wait([_connections, _requests]);
  }

  Future<void> _respond(SocialUser u, {required bool accept}) async {
    final repo = ref.read(socialGraphRepositoryProvider);
    final id = u.connectionId;
    if (id == null) return;
    final result =
        accept ? await repo.acceptConnection(id) : await repo.declineConnection(id);
    if (!mounted) return;
    if (result is Success) {
      ref.invalidate(connectionRequestsProvider);
      await _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.connectionsTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.connectionsTabAll),
              Tab(text: l10n.connectionsTabRequests),
            ],
          ),
        ),
        body: RefreshIndicator(
          onRefresh: _refresh,
          child: TabBarView(
            children: [
              _AsyncUserList(
                future: _connections,
                emptyText: l10n.connectionsEmpty,
                onRetry: () => setState(_load),
                itemBuilder: (u) => _ConnectionRow(
                  user: u,
                  onTap: () => context.push('/contractor/${u.userId}'),
                ),
              ),
              _AsyncUserList(
                future: _requests,
                emptyText: l10n.connectionsRequestsEmpty,
                onRetry: () => setState(_load),
                itemBuilder: (u) => _RequestRow(
                  user: u,
                  onAccept: () => unawaited(_respond(u, accept: true)),
                  onDecline: () => unawaited(_respond(u, accept: false)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Resolves a [Result]-bearing future into skeleton / error+retry / empty /
/// data states so a network failure never masquerades as an empty list.
class _AsyncUserList extends StatelessWidget {
  const _AsyncUserList({
    required this.future,
    required this.emptyText,
    required this.onRetry,
    required this.itemBuilder,
  });

  final Future<Result<List<SocialUser>>> future;
  final String emptyText;
  final VoidCallback onRetry;
  final Widget Function(SocialUser) itemBuilder;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FutureBuilder<Result<List<SocialUser>>>(
      future: future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const SkeletonRows();
        }
        final result = snap.data;
        if (result case Fail(:final failure)) {
          return _Empty(
            text: failure.localized(l10n),
            actionLabel: l10n.commonRetry,
            onAction: onRetry,
          );
        }
        final users = result is Success<List<SocialUser>>
            ? result.value
            : const <SocialUser>[];
        if (users.isEmpty) return _Empty(text: emptyText);
        return ListView.separated(
          padding: const EdgeInsets.all(Sp.s16),
          itemCount: users.length,
          separatorBuilder: (_, _) => const SizedBox(height: Sp.s8),
          itemBuilder: (_, i) => itemBuilder(users[i]),
        );
      },
    );
  }
}

class _ConnectionRow extends StatelessWidget {
  const _ConnectionRow({required this.user, required this.onTap});
  final SocialUser user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      onTap: onTap,
      child: Row(
        children: [
          AvatarTile(label: user.name, imageUrl: user.avatarUrl, size: 44),
          const SizedBox(width: Sp.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TitleText.s(user.name, maxLines: 1),
                if (user.subtitle != null && user.subtitle!.isNotEmpty) ...[
                  const SizedBox(height: Sp.s2),
                  BodyText.s(user.subtitle!, muted: true, maxLines: 1),
                ],
              ],
            ),
          ),
          Icon(AppIcons.chevronRight,
              size: 16,
              color: context.colors.onSurface.withValues(alpha: 0.4)),
        ],
      ),
    );
  }
}

class _RequestRow extends StatelessWidget {
  const _RequestRow({
    required this.user,
    required this.onAccept,
    required this.onDecline,
  });
  final SocialUser user;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AvatarTile(label: user.name, imageUrl: user.avatarUrl, size: 44),
              const SizedBox(width: Sp.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TitleText.s(user.name, maxLines: 1),
                    if (user.subtitle != null && user.subtitle!.isNotEmpty) ...[
                      const SizedBox(height: Sp.s2),
                      BodyText.s(user.subtitle!, muted: true, maxLines: 1),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Sp.s12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onDecline,
                  child: Text(l10n.connectionsDecline),
                ),
              ),
              const SizedBox(width: Sp.s12),
              Expanded(
                child: FilledButton(
                  onPressed: onAccept,
                  child: Text(l10n.connectionsAccept),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text, this.actionLabel, this.onAction});
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.6,
            child: EmptyStateView(
              icon: AppIcons.user,
              title: text,
              actionLabel: actionLabel,
              onAction: onAction,
            ),
          ),
        ],
      );
}
