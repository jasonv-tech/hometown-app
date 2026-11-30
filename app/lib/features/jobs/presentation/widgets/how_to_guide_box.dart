import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/features/jobs/domain/job_guide.dart';

/// The "How To Guide" box that expands below the notes.
///
/// Jason, 22 Aug: "we should probably also put the project breakdown and 'how
/// to' in another text box that expands below the notes."
///
/// Blank until asked for, with the button inside it, so the box reads as the
/// thing the button fills rather than as an empty field somebody forgot.
///
/// Two sections when it arrives, and the split is the point. The method is
/// prose and a model wrote it. The breakdown is arithmetic and the pricing
/// engine computed it — each line adds up, which is why it is presented as a
/// list of steps rather than folded into the paragraph above it. Somebody
/// asked how you got there; this is the answer they can check.
///
/// It takes the service CONTROLLER rather than a bool, and listens to it. The
/// first version took `enabled` as a plain flag computed in the parent's
/// build(), and typing into a TextEditingController rebuilds nothing — so on a
/// new job the button was frozen disabled forever. Filling in the form and
/// pressing it sent no request and showed no error. Found on the emulator; a
/// widget test could not see it because the widget was doing exactly what it
/// was told.
class HowToGuideBox extends StatelessWidget {
  const HowToGuideBox({
    required this.guide,
    required this.busy,
    required this.service,
    required this.onPressed,
    super.key,
  });

  final JobGuide? guide;
  final bool busy;

  /// What the job is called. There is nothing to write a guide about until
  /// this has something in it.
  final TextEditingController service;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final g = guide;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Sp.s14),
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(Sp.s12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: LabelText.s(l10n.howToGuideTitle, uppercase: true),
              ),
              const SizedBox(width: Sp.s8),
              ListenableBuilder(
                listenable: service,
                builder: (context, _) {
                  final ready = service.text.trim().isNotEmpty;
                  return OutlinedButton.icon(
                    onPressed: (busy || !ready) ? null : onPressed,
                    icon: busy
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(AppIcons.sparkle, size: 16),
                    label: Text(l10n.howToGuideButton),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: Sp.s10),
          if (g == null)
            BodyText.s(l10n.howToGuideEmpty, muted: true)
          else ...[
            if (g.guide != null && g.guide!.trim().isNotEmpty)
              BodyText.m(g.guide!.trim()),
            // The question the engine asked instead of guessing a size. Shown
            // rather than swallowed: it is the one fact that would turn this
            // into a price.
            if (g.question != null && g.question!.trim().isNotEmpty) ...[
              const SizedBox(height: Sp.s10),
              BodyText.s(g.question!.trim(), muted: true),
            ],
            if (g.steps.isNotEmpty) ...[
              const SizedBox(height: Sp.s14),
              LabelText.s(l10n.howToGuideBreakdown, uppercase: true),
              const SizedBox(height: Sp.s6),
              for (final step in g.steps)
                Padding(
                  padding: const EdgeInsets.only(bottom: Sp.s4),
                  child: BodyText.s(step, muted: true),
                ),
            ],
          ],
        ],
      ),
    );
  }
}
