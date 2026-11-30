import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';

/// Step 5: confirmation that the application was submitted.
class SubmittedStep extends StatelessWidget {
  const SubmittedStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return EmptyStateView(
      icon: AppIcons.verified,
      title: l10n.verifySubmittedTitle,
      message: l10n.verifySubmittedBody,
    );
  }
}
