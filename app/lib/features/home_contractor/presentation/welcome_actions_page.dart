import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/features/home_contractor/data/pending_actions.dart';

/// A premium first-open screen that gathers the contractor's pending setup
/// tasks into one calm, scannable list — each with a clear "Do it now" and a
/// low-pressure "Remind me later" (snooze 2 days). Replaces the scattered
/// little green banners on the home screen.
class WelcomeActionsPage extends ConsumerWidget {
  const WelcomeActionsPage({super.key});

  String _title(BuildContext context, String key) => switch (key) {
        'pendingVerificationTitle' => context.l10n.pendingVerificationTitle,
        'pendingProfileTitle' => context.l10n.pendingProfileTitle,
        'pendingAvailabilityTitle' => context.l10n.pendingAvailabilityTitle,
        _ => key,
      };

  String _body(BuildContext context, String key) => switch (key) {
        'pendingVerificationBody' => context.l10n.pendingVerificationBody,
        'pendingProfileBody' => context.l10n.pendingProfileBody,
        'pendingAvailabilityBody' => context.l10n.pendingAvailabilityBody,
        _ => key,
      };

  IconData _icon(String id) => switch (id) {
        'verification' => AppIcons.verified,
        'profile' => AppIcons.user,
        'availability' => AppIcons.schedule,
        _ => AppIcons.sparkle,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final actions = ref.watch(pendingActionsProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Sp.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The cards are centered in the available space (with the header
              // pinned above and the footer below) so a single pending action
              // doesn't leave a big empty gap — it sits balanced on screen.
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: Sp.s24),
                      Icon(AppIcons.sparkle,
                          size: 32, color: context.portal.accent),
                      const SizedBox(height: Sp.s12),
                      TitleText.l(l10n.welcomeActionsTitle),
                      const SizedBox(height: Sp.s6),
                      BodyText.m(l10n.welcomeActionsSubtitle, muted: true),
                      const SizedBox(height: Sp.s24),
                      for (var i = 0; i < actions.length; i++) ...[
                        if (i > 0) const SizedBox(height: Sp.s12),
                        Builder(builder: (context) {
                          final a = actions[i];
                          return _ActionCard(
                            icon: _icon(a.id),
                            title: _title(context, a.titleKey),
                            body: _body(context, a.bodyKey),
                            onDoNow: () {
                              context.pop();
                              unawaited(context.push(a.route));
                            },
                            onRemindLater: () async {
                              await PendingActionSnooze.snooze(a.id);
                              ref.invalidate(pendingActionsProvider);
                            },
                          );
                        }),
                      ],
                    ],
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: Sp.s12),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      // "Not now" means not until something changes. A day-long
                      // rest meant the screen came back on the next morning's
                      // first launch, forever, which is what people kept asking
                      // about. It reappears when the outstanding set differs
                      // from the one dismissed here.
                      onPressed: () async {
                        await PendingActionSnooze.dismissUntilChanged(
                          PendingActionSnooze.welcomeAll,
                          actions.map((a) => a.id),
                        );
                        if (context.mounted) context.pop();
                      },
                      child: Text(l10n.welcomeActionsNotNow),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.onDoNow,
    required this.onRemindLater,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onDoNow;
  final VoidCallback onRemindLater;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(Sp.s8),
                decoration: BoxDecoration(
                  color: context.portal.accentSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: context.portal.accentStrong),
              ),
              const SizedBox(width: Sp.s12),
              Expanded(child: TitleText.s(title)),
            ],
          ),
          const SizedBox(height: Sp.s8),
          BodyText.m(body, muted: true),
          const SizedBox(height: Sp.s12),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: onDoNow,
                  child: Text(context.l10n.welcomeActionsDoNow),
                ),
              ),
              const SizedBox(width: Sp.s10),
              Expanded(
                child: OutlinedButton(
                  onPressed: onRemindLater,
                  child: Text(context.l10n.welcomeActionsRemindLater),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
