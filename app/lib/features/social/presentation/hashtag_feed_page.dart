import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_network_image.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/core/widgets/skeleton_loader.dart';

/// Posts under a single hashtag, opened by tapping a #tag in a caption.
class HashtagFeedPage extends ConsumerStatefulWidget {
  const HashtagFeedPage({required this.slug, super.key});

  final String slug;

  @override
  ConsumerState<HashtagFeedPage> createState() => _HashtagFeedPageState();
}

class _HashtagFeedPageState extends ConsumerState<HashtagFeedPage> {
  late Future<List<Map<String, dynamic>>> _future = _load();

  Future<List<Map<String, dynamic>>> _load() async {
    final res = await ref
        .read(apiClientProvider)
        .dio
        .get<Map<String, dynamic>>(
          ApiEndpoints.socialHashtagPosts(widget.slug),
        );
    final raw = (res.data?['data'] as List?) ?? const [];
    return raw.whereType<Map<String, dynamic>>().toList();
  }

  void _retry() => setState(() => _future = _load());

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
      appBar: AppBar(title: Text('#${widget.slug}')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Padding(
              padding: EdgeInsets.all(Sp.s16),
              child: SkeletonRows(),
            );
          }
          if (snap.hasError) {
            return EmptyStateView(
              icon: AppIcons.social,
              title: l10n.errorGeneric,
              actionLabel: l10n.commonRetry,
              onAction: _retry,
            );
          }
          final posts = snap.data ?? const [];
          if (posts.isEmpty) {
            return EmptyStateView(
              icon: AppIcons.social,
              title: '#${widget.slug}',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(Sp.s16),
            itemCount: posts.length,
            separatorBuilder: (_, _) => const SizedBox(height: Sp.s8),
            itemBuilder: (_, i) {
              final p = posts[i];
              final id = '${p['id'] ?? ''}';
              final caption = (p['body'] ?? p['caption'] ?? '') as String;
              final thumb = _thumb(p);
              return SectionCard(
                onTap: id.isEmpty ? null : () => context.push('/post/$id'),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(Rd.medium),
                      child: SizedBox(
                        width: 56,
                        height: 56,
                        child: thumb.isEmpty
                            ? ColoredBox(
                                color: context.colors.surfaceContainerHighest,
                                child: Icon(
                                  AppIcons.camera,
                                  color: context.colors.onSurfaceVariant,
                                ),
                              )
                            : AppNetworkImage(url: thumb),
                      ),
                    ),
                    const SizedBox(width: Sp.s12),
                    Expanded(child: BodyText.m(caption, maxLines: 2)),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
