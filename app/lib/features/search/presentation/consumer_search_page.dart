import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/constants/service_categories.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/services/connectivity_service.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/notification_bell.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/features/account/presentation/avatar_menu_sheet.dart';

/// C-02: discovery. A prompt card that opens the AI booking chat, an entry to
/// the before/after browse, and a category grid that seeds the chat on-topic.
/// Offline-safe: when there's no connection the prompt card surfaces a gentle
/// browse-your-saved-work note.
class ConsumerSearchPage extends ConsumerWidget {
  const ConsumerSearchPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final online = ref.watch(isOnlineProvider);

    return AppPageScaffold(
      title: l10n.searchPrompt,
      actions: const [NotificationBell(), ShellAvatarButton()],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PromptCard(online: online),
          const SizedBox(height: Sp.s12),
          // Browse real before/after work and book a similar service.
          SectionCard(
            onTap: () => context.push('/discover'),
            child: Row(
              children: [
                Icon(AppIcons.social, color: context.portal.accent),
                const SizedBox(width: Sp.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TitleText.s(l10n.discoverTitle),
                      const SizedBox(height: Sp.s4),
                      BodyText.s(l10n.discoverSubtitle, muted: true),
                    ],
                  ),
                ),
                Icon(AppIcons.chevronRight,
                    size: 18,
                    color: context.colors.onSurface.withValues(alpha: 0.4)),
              ],
            ),
          ),
          const SizedBox(height: Sp.s24),
          LabelText.m(l10n.searchCategories, uppercase: true),
          const SizedBox(height: Sp.s12),
          const _CategoryGrid(),
        ],
      ),
    );
  }
}

class _PromptCard extends StatelessWidget {
  const _PromptCard({required this.online});

  final bool online;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SectionCard(
      tonal: true,
      onTap: online ? () => context.push('/search/results') : null,
      child: Row(
        children: [
          Icon(AppIcons.sparkleFill, color: context.portal.accentStrong),
          const SizedBox(width: Sp.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TitleText.s(l10n.searchPrompt),
                const SizedBox(height: Sp.s4),
                BodyText.s(
                  online ? l10n.searchHint : l10n.searchOffline,
                  muted: true,
                ),
              ],
            ),
          ),
          if (online)
            Icon(
              AppIcons.chevronRight,
              size: 18,
              color: context.portal.accentStrong,
            ),
        ],
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: Sp.s12,
      crossAxisSpacing: Sp.s12,
      childAspectRatio: 0.95,
      children: [
        for (final c in serviceCategories) _CategoryTile(category: c),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category});

  final ServiceCategory category;

  @override
  Widget build(BuildContext context) {
    final label = category.label(context.l10n);
    return SectionCard(
      padding: const EdgeInsets.all(Sp.s12),
      // Seed the booking chat with this category so the concierge starts on
      // topic instead of a blank prompt.
      onTap: () => context.push(
        '/search/results',
        extra: {'prompt': context.l10n.searchSeedHelpWith(label)},
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(category.icon, size: 26, color: context.portal.accent),
          const SizedBox(height: Sp.s8),
          BodyText.s(label, align: TextAlign.center, maxLines: 2),
        ],
      ),
    );
  }
}
