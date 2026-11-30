import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/theme/app_colors.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';

/// A slim offline banner. Render it at the top of any screen while the device
/// has no connection (Rule 1 of the offline contract).
class ConnectionBanner extends StatelessWidget {
  const ConnectionBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.warning.withValues(alpha: 0.15),
      padding: const EdgeInsets.symmetric(horizontal: Sp.s16, vertical: Sp.s8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(AppIcons.wifiOff, size: 14, color: Color(0xFFB45309)),
          const SizedBox(width: Sp.s8),
          Flexible(
            child: Text(
              context.l10n.offlineBanner,
              style: context.textStyles.labelMedium?.copyWith(
                color: const Color(0xFF92400E),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
