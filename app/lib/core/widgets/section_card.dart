import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';

/// A rounded surface card. Replaces ad-hoc `Container + BoxDecoration`.
/// `tonal: true` tints it with the portal accent-soft for highlight cards.
class SectionCard extends StatelessWidget {
  const SectionCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(Sp.s16),
    this.onTap,
    this.tonal = false,
    this.accentRail = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool tonal;
  final bool accentRail;

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: tonal ? portal.accentSoft : context.colors.surface,
        borderRadius: BorderRadius.circular(Rd.large),
        border: Border.all(color: context.colors.outline),
      ),
      child: child,
    );

    final railed = accentRail
        ? Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Rd.large),
              border: Border(
                left: BorderSide(color: portal.accent, width: 3),
              ),
            ),
            child: card,
          )
        : card;

    if (onTap == null) return railed;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Rd.large),
        child: railed,
      ),
    );
  }
}
