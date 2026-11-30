import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/premium_gate.dart';
import 'package:hometown_workforce/features/projects/data/projects_api.dart';

/// C-04.2: the new-project wizard. A free-form goal is turned into a short
/// bookable plan by the AI (editable before creating); steps can also be
/// added by hand.
class NewProjectPage extends ConsumerStatefulWidget {
  const NewProjectPage({super.key});

  @override
  ConsumerState<NewProjectPage> createState() => _NewProjectPageState();
}

class _NewProjectPageState extends ConsumerState<NewProjectPage> {
  final _description = TextEditingController();
  final _title = TextEditingController();
  final List<TextEditingController> _steps = [];
  bool _planning = false;
  bool _creating = false;
  bool _planned = false;

  @override
  void dispose() {
    _description.dispose();
    _title.dispose();
    for (final c in _steps) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _generatePlan() async {
    final description = _description.text.trim();
    if (description.isEmpty) return;
    setState(() => _planning = true);
    final result = await ref.read(projectsApiProvider).plan(description);
    if (!mounted) return;
    setState(() => _planning = false);
    switch (result) {
      case Success(:final value):
        setState(() {
          _planned = true;
          if (_title.text.trim().isEmpty) _title.text = value.title;
          for (final c in _steps) {
            c.dispose();
          }
          _steps
            ..clear()
            ..addAll([for (final s in value.steps) TextEditingController(text: s)]);
          if (_steps.isEmpty) _steps.add(TextEditingController());
        });
      case Fail(:final failure):
        AppSnackBar.show(context, failure.localized(context.l10n),
            isError: true);
    }
  }

  Future<void> _create() async {
    final l10n = context.l10n;
    final title = _title.text.trim();
    if (title.isEmpty) return;
    setState(() => _creating = true);
    final result = await ref.read(projectsApiProvider).create(
          title: title,
          description: _description.text.trim().isEmpty
              ? null
              : _description.text.trim(),
          steps: [
            for (final c in _steps)
              if (c.text.trim().isNotEmpty) c.text.trim(),
          ],
        );
    if (!mounted) return;
    setState(() => _creating = false);
    switch (result) {
      case Success(:final value):
        ref.invalidate(consumerProjectsProvider);
        AppSnackBar.success(context, l10n.commonDone);
        context.pop();
        unawaited(context.push('/projects/${value.id}'));
      case Fail(:final failure):
        AppSnackBar.show(context, failure.localized(l10n), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canCreate =
        !_creating && (_planned || _title.text.trim().isNotEmpty);
    // Creating a project syncs to the account, so anon gets a sign-in teaser
    // instead of a form whose "create" silently 401s.
    if (gateReasonFor(ref, GateTier.signedIn) != GateReason.unlocked) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.projectsNew)),
        body: const Padding(
          padding: EdgeInsets.all(Sp.s16),
          child: PremiumTeaser(
            reason: GateReason.needsSignIn,
            next: '/projects/new',
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.projectsNew)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Sp.s16),
          children: [
            LabelText.s(l10n.projectDescribeLabel, uppercase: true),
            const SizedBox(height: Sp.s8),
            TextField(
              controller: _description,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: l10n.projectDescribeHint),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: Sp.s12),
            FilledButton.tonalIcon(
              onPressed:
                  _planning || _description.text.trim().isEmpty
                      ? null
                      : () => unawaited(_generatePlan()),
              icon: _planning
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(AppIcons.sparkleFill, size: 18),
              label: Text(l10n.projectGeneratePlan),
            ),
            if (_planned) ...[
              const SizedBox(height: Sp.s24),
              LabelText.s(l10n.projectTitleLabel, uppercase: true),
              const SizedBox(height: Sp.s8),
              TextField(
                controller: _title,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: Sp.s16),
              LabelText.s(l10n.projectPlanSteps, uppercase: true),
              const SizedBox(height: Sp.s8),
              for (final (i, c) in _steps.indexed) ...[
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: c,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: l10n.projectStepHint,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.projectStepRemove,
                      onPressed: () => setState(() {
                        _steps.removeAt(i).dispose();
                      }),
                      icon: const Icon(AppIcons.close, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: Sp.s8),
              ],
              TextButton.icon(
                onPressed: () =>
                    setState(() => _steps.add(TextEditingController())),
                icon: const Icon(AppIcons.add, size: 18),
                label: Text(l10n.projectAddStep),
              ),
            ],
            const SizedBox(height: Sp.s24),
            FilledButton(
              onPressed: canCreate ? () => unawaited(_create()) : null,
              child: _creating
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.projectCreate),
            ),
          ],
        ),
      ),
    );
  }
}
