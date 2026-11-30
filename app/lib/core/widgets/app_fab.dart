import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hometown_workforce/core/theme/app_colors.dart';

/// The single floating action button per shell page. Tooltip is mandatory
/// for accessibility (asserted in debug). Hometown gold, as on the web (Jason:
/// the teal ones did not read as ours).
class AppFab extends StatelessWidget {
  const AppFab({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
    this.heroTag,
  }) : assert(tooltip != '', 'AppFab requires a non-empty tooltip');

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {
        unawaited(HapticFeedback.lightImpact());
        onPressed();
      },
      tooltip: tooltip,
      heroTag: heroTag,
      backgroundColor: AppColors.brandGold,
      foregroundColor: AppColors.onBrandGold,
      elevation: 4,
      child: Icon(icon),
    );
  }
}
