import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// A row: tinted icon chip + title + optional subtitle + optional trailing.
/// The workhorse for settings, menus, and list rows.
class IconTile extends StatelessWidget {
  const IconTile({
    required this.icon,
    required this.title,
    super.key,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showChevron = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Rd.medium),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Sp.s12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: portal.accentSoft,
                borderRadius: BorderRadius.circular(Rd.medium),
              ),
              child: Icon(icon, size: 18, color: portal.accentStrong),
            ),
            const SizedBox(width: Sp.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TitleText.s(title),
                  if (subtitle != null) ...[
                    const SizedBox(height: 1),
                    BodyText.s(subtitle!, muted: true, maxLines: 1),
                  ],
                ],
              ),
            ),
            ?trailing,
            if (showChevron)
              Icon(
                AppIcons.chevronRight,
                size: 16,
                color: context.colors.onSurface.withValues(alpha: 0.4),
              ),
          ],
        ),
      ),
    );
  }
}
