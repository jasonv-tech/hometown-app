import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// Shown where a model would answer, on an install without an assistant: says
/// so plainly and leaves the manual way open.
class AssistantUnavailable extends StatelessWidget {
  const AssistantUnavailable({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.all(compact ? Sp.s12 : Sp.s20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(AppIcons.assistantOff, size: 20),
          const SizedBox(width: Sp.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TitleText.s(l10n.assistantUnavailableTitle),
                const SizedBox(height: Sp.s4),
                BodyText.s(l10n.assistantUnavailableBody, muted: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
