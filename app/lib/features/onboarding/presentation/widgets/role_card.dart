import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// A selectable role card for onboarding (contractor vs consumer).
class RoleCard extends StatelessWidget {
  const RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Rd.large),
      child: Container(
        padding: const EdgeInsets.all(Sp.s16),
        decoration: BoxDecoration(
          color: selected ? portal.accentSoft : context.colors.surface,
          borderRadius: BorderRadius.circular(Rd.large),
          border: Border.all(
            color: selected ? portal.accent : context.colors.outline,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: selected ? portal.accent : context.colors.surface,
                borderRadius: BorderRadius.circular(Rd.medium),
                border: selected
                    ? null
                    : Border.all(color: context.colors.outline),
              ),
              child: Icon(
                icon,
                color: selected ? Colors.white : context.colors.onSurface,
              ),
            ),
            const SizedBox(width: Sp.s14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TitleText.m(title),
                  const SizedBox(height: 2),
                  BodyText.s(subtitle, muted: true),
                ],
              ),
            ),
            if (selected) Icon(AppIcons.check, color: portal.accent, size: 22),
          ],
        ),
      ),
    );
  }
}
