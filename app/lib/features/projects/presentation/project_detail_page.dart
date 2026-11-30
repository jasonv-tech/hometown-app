import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/premium_gate.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/features/projects/data/projects_api.dart';

/// C-04.1: one project — overall progress plus its steps. Planned steps
/// book through the AI chat (which links the appointment back); booked
/// steps link to the appointment detail.
class ProjectDetailPage extends ConsumerStatefulWidget {
  const ProjectDetailPage({required this.id, super.key});
  final int id;

  @override
  ConsumerState<ProjectDetailPage> createState() => _ProjectDetailPageState();
}

class _ProjectDetailPageState extends ConsumerState<ProjectDetailPage> {
  Future<void> _apply(Future<Result<ConsumerProject>> Function() op) async {
    final result = await op();
    if (!mounted) return;
    switch (result) {
      case Success():
        ref.invalidate(consumerProjectsProvider);
      case Fail(:final failure):
        AppSnackBar.show(context, failure.localized(context.l10n),
            isError: true);
    }
  }

  Future<void> _addStep() async {
    final l10n = context.l10n;
    final controller = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.projectAddStep),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: l10n.projectStepHint),
          onSubmitted: (v) => Navigator.of(dialogContext).pop(v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    controller.dispose();
    if (title == null || title.isEmpty) return;
    await _apply(() => ref.read(projectsApiProvider).addStep(widget.id, title));
  }

  Future<void> _delete(ConsumerProject project) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.projectDelete),
        content: Text(l10n.projectDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            child: Text(l10n.projectDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final result = await ref.read(projectsApiProvider).delete(widget.id);
    if (!mounted) return;
    switch (result) {
      case Success():
        ref.invalidate(consumerProjectsProvider);
        context.pop();
      case Fail(:final failure):
        AppSnackBar.show(context, failure.localized(context.l10n),
            isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final projects = ref.watch(consumerProjectsProvider);
    final project = projects.value
        ?.where((p) => p.id == widget.id)
        .firstOrNull;
    final needsSignIn =
        gateReasonFor(ref, GateTier.signedIn) != GateReason.unlocked;

    if (needsSignIn) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.projectsTitle)),
        body: const Padding(
          padding: EdgeInsets.all(Sp.s16),
          child: PremiumTeaser(reason: GateReason.needsSignIn),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(project?.title ?? l10n.projectsTitle),
        actions: [
          if (project != null)
            PopupMenuButton<String>(
              onSelected: (action) => unawaited(switch (action) {
                'toggle' => _apply(
                    () => ref.read(projectsApiProvider).setStatus(
                          widget.id,
                          project.isActive ? 'closed' : 'active',
                        ),
                  ),
                _ => _delete(project),
              }),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'toggle',
                  child: Text(
                    project.isActive ? l10n.projectClose : l10n.projectReopen,
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(
                    l10n.projectDelete,
                    style: context.textStyles.bodyMedium?.copyWith(
                      color: context.colors.error,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: projects.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => EmptyStateView(
          icon: AppIcons.projects,
          title: l10n.errorGeneric,
          message: l10n.projectLoadError,
          actionLabel: l10n.commonRetry,
          onAction: () => ref.invalidate(consumerProjectsProvider),
        ),
        data: (_) {
          if (project == null) {
            return EmptyStateView(
              icon: AppIcons.projects,
              title: l10n.projectsEmptyTitle,
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(consumerProjectsProvider.future),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(Sp.s16),
              children: [
                _ProgressHeader(project: project),
                const SizedBox(height: Sp.s16),
                for (final step in project.steps) ...[
                  _StepTile(
                    projectId: widget.id,
                    step: step,
                    onApply: _apply,
                  ),
                  const SizedBox(height: Sp.s10),
                ],
                TextButton.icon(
                  onPressed: () => unawaited(_addStep()),
                  icon: const Icon(AppIcons.add, size: 18),
                  label: Text(l10n.projectAddStep),
                ),
              ],
            ),
          );
        },
        ),
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.project});
  final ConsumerProject project;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final portal = context.portal;
    final total = project.totalCount;
    final progress = total == 0 ? 0.0 : project.doneCount / total;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (project.description?.isNotEmpty ?? false) ...[
            BodyText.m(project.description!),
            const SizedBox(height: Sp.s12),
          ],
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(Rd.pill),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: portal.accentSoft,
                  ),
                ),
              ),
              const SizedBox(width: Sp.s12),
              LabelText.s(
                l10n.projectsJobsProgress(project.doneCount, total),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepTile extends ConsumerWidget {
  const _StepTile({
    required this.projectId,
    required this.step,
    required this.onApply,
  });

  final int projectId;
  final ProjectStep step;
  final Future<void> Function(Future<Result<ConsumerProject>> Function())
      onApply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final portal = context.portal;
    final muted = context.colors.onSurface.withValues(alpha: 0.4);

    final (icon, color) = switch (step.status) {
      'done' => (AppIcons.markDone, portal.accent),
      'booked' => (AppIcons.calendarCheck, portal.accent),
      _ => (AppIcons.schedule, muted),
    };

    return SectionCard(
      onTap: step.appointmentId == null
          ? null
          : () => context.push('/schedule/${step.appointmentId}'),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: Sp.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TitleText.s(step.title, maxLines: 2),
                if (step.appointmentAt != null) ...[
                  const SizedBox(height: Sp.s2),
                  BodyText.s(
                    '${Fmt.dayMonthTime(step.appointmentAt!)}'
                    '${step.providerName == null ? '' : ' · ${step.providerName}'}',
                    muted: true,
                    maxLines: 2,
                  ),
                ],
              ],
            ),
          ),
          if (step.isPlanned)
            FilledButton.tonal(
              onPressed: () => context.push(
                '/search/results',
                extra: {
                  'prompt': step.title,
                  'projectId': projectId,
                  'stepId': step.id,
                },
              ),
              child: Text(l10n.projectStepBook),
            ),
          PopupMenuButton<String>(
            onSelected: (action) => unawaited(
              onApply(
                () => switch (action) {
                  'done' => ref
                      .read(projectsApiProvider)
                      .updateStep(projectId, step.id, status: 'done'),
                  'planned' => ref
                      .read(projectsApiProvider)
                      .updateStep(projectId, step.id, status: 'planned'),
                  _ => ref
                      .read(projectsApiProvider)
                      .removeStep(projectId, step.id),
                },
              ),
            ),
            itemBuilder: (_) => [
              if (!step.isDone)
                PopupMenuItem(
                  value: 'done',
                  child: Text(l10n.projectStepMarkDone),
                ),
              if (step.isDone)
                PopupMenuItem(
                  value: 'planned',
                  child: Text(l10n.projectStepReopen),
                ),
              PopupMenuItem(
                value: 'remove',
                child: Text(l10n.projectStepRemove),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
