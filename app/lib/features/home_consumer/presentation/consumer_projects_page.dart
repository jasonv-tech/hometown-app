import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/list_controls.dart';
import 'package:hometown_workforce/core/widgets/notification_bell.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/core/widgets/skeleton_loader.dart';
import 'package:hometown_workforce/features/account/presentation/avatar_menu_sheet.dart';
import 'package:hometown_workforce/features/projects/data/projects_api.dart';

enum _Filter { all, active, closed }

/// C-04: the consumer's projects — umbrellas over several bookable steps,
/// with search + status filters (app-standard) and Active/Closed sections.
class ConsumerProjectsPage extends ConsumerStatefulWidget {
  const ConsumerProjectsPage({super.key});

  @override
  ConsumerState<ConsumerProjectsPage> createState() =>
      _ConsumerProjectsPageState();
}

class _ConsumerProjectsPageState extends ConsumerState<ConsumerProjectsPage> {
  String _query = '';
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final projects = ref.watch(consumerProjectsProvider);

    return AppPageScaffold(
      title: l10n.projectsTitle,
      actions: const [NotificationBell(), ShellAvatarButton()],
      scrollable: false,
      padding: EdgeInsets.zero,
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/projects/new'),
        tooltip: l10n.projectsNew,
        child: const Icon(AppIcons.add),
      ),
      body: projects.when(
        loading: () => ListView(
          padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s12, Sp.s16, Sp.s24),
          children: const [
            SkeletonCard(),
            SizedBox(height: Sp.s12),
            SkeletonCard(),
            SizedBox(height: Sp.s12),
            SkeletonCard(),
          ],
        ),
        error: (_, _) => const _Empty(),
        data: (list) {
          if (list.isEmpty) return const _Empty();
          final matched = list
              .where(
                (p) =>
                    (_filter == _Filter.all ||
                        (_filter == _Filter.active) == p.isActive) &&
                    listMatch(_query, [p.title, p.description]),
              )
              .toList();
          final active = matched.where((p) => p.isActive).toList();
          final closed = matched.where((p) => !p.isActive).toList();
          return Column(
            children: [
              ListControls<_Filter>(
                searchHint: l10n.projectsSearchHint,
                query: _query,
                onQuery: (q) => setState(() => _query = q),
                selected: _filter,
                onFilter: (f) => setState(() => _filter = f),
                filters: [
                  (_Filter.all, l10n.commonAll),
                  (_Filter.active, l10n.projectsActive),
                  (_Filter.closed, l10n.projectsClosed),
                ],
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => ref.refresh(consumerProjectsProvider.future),
                  child: matched.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(
                              height: MediaQuery.sizeOf(context).height * 0.5,
                              child: EmptyStateView(
                                icon: AppIcons.search,
                                title: l10n.listNoMatches,
                              ),
                            ),
                          ],
                        )
                      : ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(
                            Sp.s16,
                            Sp.s4,
                            Sp.s16,
                            96,
                          ),
                          children: [
                            if (active.isNotEmpty) ...[
                              LabelText.s(l10n.projectsActive, uppercase: true),
                              const SizedBox(height: Sp.s8),
                              for (final p in active) _ProjectCard(project: p),
                              const SizedBox(height: Sp.s16),
                            ],
                            if (closed.isNotEmpty) ...[
                              LabelText.s(l10n.projectsClosed, uppercase: true),
                              const SizedBox(height: Sp.s8),
                              for (final p in closed) _ProjectCard(project: p),
                            ],
                          ],
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    // Inside a RefreshIndicator the empty state must stay scrollable.
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.6,
          child: EmptyStateView(
            icon: AppIcons.projects,
            title: context.l10n.projectsEmptyTitle,
            message: context.l10n.projectsEmptyBody,
            actionLabel: context.l10n.projectsNew,
            onAction: () => GoRouter.of(context).push('/projects/new'),
          ),
        ),
      ],
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project});
  final ConsumerProject project;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final portal = context.portal;
    final next = project.nextVisitAt;

    return Padding(
      padding: const EdgeInsets.only(bottom: Sp.s10),
      child: SectionCard(
        onTap: () => context.push('/projects/${project.id}'),
        child: Row(
          children: [
            Icon(
              project.isActive ? AppIcons.projectsFill : AppIcons.markDone,
              color: project.isActive
                  ? portal.accent
                  : context.colors.onSurface.withValues(alpha: 0.4),
            ),
            const SizedBox(width: Sp.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TitleText.s(project.title, maxLines: 2),
                  const SizedBox(height: Sp.s2),
                  BodyText.s(
                    l10n.projectsJobsProgress(
                      project.doneCount,
                      project.totalCount,
                    ),
                    muted: true,
                    maxLines: 1,
                  ),
                  if (project.isActive && next != null) ...[
                    const SizedBox(height: Sp.s2),
                    BodyText.s(
                      l10n.projectsNextVisit(
                        '${Fmt.dayMonthTime(next)}'
                        '${project.nextVisitTitle == null ? '' : ' · ${project.nextVisitTitle}'}',
                      ),
                      color: portal.accent,
                      maxLines: 2,
                    ),
                  ],
                ],
              ),
            ),
            const Icon(AppIcons.chevronRight, size: 16),
          ],
        ),
      ),
    );
  }
}
