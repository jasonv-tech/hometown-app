import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_network_image.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/skeleton_loader.dart';
import 'package:hometown_workforce/features/social/data/social_graph_repository.dart';

/// The user's saved/bookmarked posts. Online-only; tapping opens the post.
class SavedPostsPage extends ConsumerStatefulWidget {
  const SavedPostsPage({super.key});

  @override
  ConsumerState<SavedPostsPage> createState() => _SavedPostsPageState();
}

class _SavedPostsPageState extends ConsumerState<SavedPostsPage> {
  late Future<Result<List<Map<String, dynamic>>>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = ref.read(socialGraphRepositoryProvider).savedPosts();
  }

  Future<void> _refresh() async {
    _load();
    await _future;
    if (mounted) setState(() {});
  }

  String _thumb(Map<String, dynamic> p) {
    final after = p['after_photos'];
    if (after is List && after.isNotEmpty) return '${after.first}';
    final media = p['media'];
    if (media is List && media.isNotEmpty) {
      final m = media.first;
      return m is Map ? '${m['url'] ?? ''}' : '$m';
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.savedTitle)),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<Result<List<Map<String, dynamic>>>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.all(Sp.s16),
                child: SkeletonRows(),
              );
            }
            final result = snap.data;
            if (result is! Success<List<Map<String, dynamic>>>) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.6,
                    child: EmptyStateView(
                      icon: AppIcons.social,
                      title: l10n.errorGeneric,
                      actionLabel: l10n.commonRetry,
                      onAction: () => setState(_load),
                    ),
                  ),
                ],
              );
            }
            final posts = result.value;
            if (posts.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.6,
                    child: EmptyStateView(
                      icon: AppIcons.social,
                      title: l10n.savedEmpty,
                    ),
                  ),
                ],
              );
            }
            // A 2-column gallery of media cards reads like a real "Saved"
            // collection rather than a plain list.
            return GridView.builder(
              padding: const EdgeInsets.all(Sp.s12),
              itemCount: posts.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: Sp.s12,
                crossAxisSpacing: Sp.s12,
                childAspectRatio: 0.82,
              ),
              itemBuilder: (_, i) {
                final p = posts[i];
                final id = '${p['id'] ?? ''}';
                final caption = (p['body'] ?? p['caption'] ?? '') as String;
                final author = p['author'];
                final authorName = author is Map
                    ? [
                        author['first_name'] ?? '',
                        author['last_name'] ?? '',
                      ].join(' ').trim()
                    : '';
                final thumb = _thumb(p);
                return GestureDetector(
                  onTap: id.isEmpty ? null : () => context.push('/post/$id'),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(Rd.large),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: thumb.isEmpty
                              ? ColoredBox(
                                  color: context.colors.surfaceContainerHighest,
                                  child: Center(
                                    child: Icon(
                                      AppIcons.camera,
                                      color: context.colors.onSurfaceVariant,
                                    ),
                                  ),
                                )
                              : AppNetworkImage(
                                  url: thumb,
                                  width: double.infinity,
                                ),
                        ),
                        Container(
                          color: context.colors.surfaceContainerHighest
                              .withValues(alpha: 0.5),
                          padding: const EdgeInsets.all(Sp.s8),
                          width: double.infinity,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (authorName.isNotEmpty)
                                LabelText.s(
                                  authorName,
                                  color: context.portal.accent,
                                  maxLines: 1,
                                ),
                              if (caption.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                BodyText.s(caption, maxLines: 2),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
