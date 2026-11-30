import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/constants/service_categories.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/premium_gate.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/core/widgets/skeleton_loader.dart';
import 'package:hometown_workforce/features/discover/data/discover_repository.dart';

/// C-02b: the "before & after" browse. Real job transformations from pros near
/// you or nationwide, filterable by service category, each bookable in one tap.
class DiscoverPage extends ConsumerWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // The before/after feed is server-side and needs an account; anon users get
    // the sign-in teaser instead of a feed that can never load for them.
    final needsSignIn =
        gateReasonFor(ref, GateTier.signedIn) != GateReason.unlocked;
    if (needsSignIn) {
      return AppPageScaffold(
        title: l10n.discoverTitle,
        body: const Padding(
          padding: EdgeInsets.all(Sp.s16),
          child: PremiumTeaser(reason: GateReason.needsSignIn, next: '/discover'),
        ),
      );
    }

    final filter = ref.watch(discoverFilterProvider);
    final feed = ref.watch(discoverFeedProvider);

    return AppPageScaffold(
      title: l10n.discoverTitle,
      scrollable: false,
      padding: EdgeInsets.zero,
      body: Column(
        children: [
          _FilterBar(filter: filter),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => ref.invalidate(discoverFeedProvider),
              child: feed.when(
                loading: () => ListView(
                  padding: const EdgeInsets.all(Sp.s16),
                  children: const [SkeletonCard(), SkeletonCard()],
                ),
                error: (_, _) => _Empty(message: l10n.discoverEmpty),
                data: (items) {
                  if (items.isEmpty) return _Empty(message: l10n.discoverEmpty);
                  return ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                        Sp.s16, Sp.s12, Sp.s16, Sp.s24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: Sp.s12),
                    itemBuilder: (_, i) => _BeforeAfterCard(item: items[i]),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends ConsumerWidget {
  const _FilterBar({required this.filter});
  final DiscoverFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final notifier = ref.read(discoverFilterProvider.notifier);
    final local = filter.scope == 'local';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Nationwide / Near me toggle.
        Padding(
          padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s8, Sp.s16, 0),
          child: SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(l10n.discoverScopeNational)),
              ButtonSegment(value: true, label: Text(l10n.discoverScopeLocal)),
            ],
            selected: {local},
            showSelectedIcon: false,
            onSelectionChanged: (s) =>
                notifier.setScope(s.first ? 'local' : 'national'),
          ),
        ),
        // Category chips.
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Sp.s16),
            children: [
              _CategoryChip(
                label: l10n.discoverAllCategories,
                selected: filter.category == null,
                onTap: () => notifier.setCategory(null),
              ),
              for (final c in serviceCategories)
                _CategoryChip(
                  label: c.label(l10n),
                  selected: filter.category == c.slug,
                  onTap: () => notifier.setCategory(c.slug),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: Sp.s8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _BeforeAfterCard extends ConsumerStatefulWidget {
  const _BeforeAfterCard({required this.item});
  final BeforeAfterItem item;

  @override
  ConsumerState<_BeforeAfterCard> createState() => _BeforeAfterCardState();
}

class _BeforeAfterCardState extends ConsumerState<_BeforeAfterCard> {

  void _book() {
    final item = widget.item;
    final title = item.serviceTitle.isNotEmpty
        ? item.serviceTitle
        : ServiceCategory.labelForSlug(context.l10n, item.serviceCategory);
    // Open the booking concierge pre-seeded with the service. The appointment
    // is created by the concierge when the user confirms a time — tapping
    // "Book now" must NOT create an orphaned pending appointment up front.
    unawaited(context.push(
      '/search/results',
      extra: {'prompt': context.l10n.discoverBookPrompt(title)},
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final item = widget.item;
    final title = item.serviceTitle.isNotEmpty
        ? item.serviceTitle
        : ServiceCategory.labelForSlug(l10n, item.serviceCategory);
    return SectionCard(
      // Tap the card → immersive detail (drag-to-compare, gallery, pro, book).
      onTap: () => context.push('/discover/detail', extra: item),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Side-by-side before/after — unless both URLs are the same photo
          // (incomplete data), in which case show one clean image, never a fake
          // "before vs before" comparison.
          ClipRRect(
            borderRadius: BorderRadius.circular(Rd.medium),
            child: item.beforePhotos.first == item.afterPhotos.first
                ? _LabeledShot(url: item.afterPhotos.first, label: l10n.discoverAfter)
                : Row(
                    children: [
                      Expanded(
                        child: _LabeledShot(
                          url: item.beforePhotos.first,
                          label: l10n.discoverBefore,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: _LabeledShot(
                          url: item.afterPhotos.first,
                          label: l10n.discoverAfter,
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: Sp.s12),
          TitleText.s(title, maxLines: 1),
          const SizedBox(height: Sp.s2),
          Row(
            children: [
              Expanded(
                child: BodyText.s(
                  l10n.discoverByPro(
                    item.contractorName.trim().isEmpty
                        ? l10n.feedLocalPro
                        : item.contractorName,
                  ),
                  muted: true,
                  maxLines: 1,
                ),
              ),
              if (item.location != null) ...[
                Icon(AppIcons.mapPin,
                    size: 13,
                    color: context.colors.onSurface.withValues(alpha: 0.5)),
                const SizedBox(width: Sp.s2),
                Flexible(
                  child: BodyText.s(item.location!, muted: true, maxLines: 1),
                ),
              ],
            ],
          ),
          const SizedBox(height: Sp.s12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _book,
              icon: const Icon(AppIcons.check, size: 18),
              label: Text(l10n.discoverBookNow),
            ),
          ),
        ],
      ),
    );
  }
}

class _LabeledShot extends StatelessWidget {
  const _LabeledShot({required this.url, required this.label});
  final String url;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => ColoredBox(
              color: context.colors.surfaceContainerHighest,
              child: Icon(AppIcons.camera,
                  color: context.colors.onSurfaceVariant),
            ),
            loadingBuilder: (_, child, progress) => progress == null
                ? child
                : ColoredBox(color: context.colors.surfaceContainerHighest),
          ),
          Positioned(
            left: Sp.s6,
            top: Sp.s6,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: Sp.s8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(Rd.pill),
              ),
              child: Text(
                label.toUpperCase(),
                style: context.textStyles.labelSmall?.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.6,
            child: EmptyStateView(
              icon: AppIcons.social,
              title: context.l10n.discoverTitle,
              message: message,
            ),
          ),
        ],
      );
}
