import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';

/// One action in the home bento grid. A premium tile: a filled circular icon
/// chip in its own accent color, a clear label, soft surface, big radius, and
/// a tactile press state. [hero] makes it taller/bolder for the star actions.
class BentoAction {
  const BentoAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.subtitle,
    this.locked = false,
    this.hero = false,
    this.tile,
  });

  final IconData icon;
  final String label;

  /// Short helper line shown under the label on hero tiles (fills the larger
  /// tile with purpose instead of empty space).
  final String? subtitle;
  final Color color;
  final VoidCallback onTap;
  final bool locked;
  final bool hero;

  /// Its name in the server's dashboard.tiles, which decides whether it shows.
  final String? tile;

  BentoAction copyWith({bool? hero}) => BentoAction(
        icon: icon,
        label: label,
        color: color,
        onTap: onTap,
        subtitle: subtitle,
        locked: locked,
        hero: hero ?? this.hero,
        tile: tile,
      );
}

class BentoActionTile extends StatefulWidget {
  const BentoActionTile({required this.action, super.key, this.onLongPress});
  final BentoAction action;

  /// Holding a tile arranges the home (Jason, 7 Nov).
  final VoidCallback? onLongPress;

  @override
  State<BentoActionTile> createState() => _BentoActionTileState();
}

class _BentoActionTileState extends State<BentoActionTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final a = widget.action;
    final colors = context.colors;
    final hero = a.hero;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: a.onTap,
      onLongPress: widget.onLongPress == null
          ? null
          : () {
              setState(() => _pressed = false);
              widget.onLongPress!();
            },
      child: AnimatedScale(
        // 0.98x press state for ~100ms — the premium tap feel (2026 spec).
        scale: _pressed ? 0.98 : 1,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: Container(
          padding: EdgeInsets.all(hero ? Sp.s16 : Sp.s12),
          decoration: BoxDecoration(
            color: hero
                ? a.color.withValues(alpha: 0.12)
                : colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(Rd.large + 4),
            border: Border.all(
              color: hero
                  ? a.color.withValues(alpha: 0.30)
                  : colors.outline.withValues(alpha: 0.30),
            ),
          ),
          child: hero
              ? _heroContent(context, a, colors)
              : _compactContent(context, a, colors),
        ),
      ),
    );
  }

  Widget _iconChip(BentoAction a,
          {required double size, required double pad, bool solid = false}) =>
      Container(
        padding: EdgeInsets.all(pad),
        decoration: BoxDecoration(
          color: solid ? a.color : a.color.withValues(alpha: 0.22),
          shape: BoxShape.circle,
        ),
        child: Icon(a.icon,
            size: size, color: solid ? Colors.white : a.color),
      );

  // Hero tile: icon chip + lock on top, then label + helper line. No dead
  // space — the helper text fills the taller tile with purpose.
  Widget _heroContent(BuildContext context, BentoAction a, ColorScheme colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _iconChip(a, size: 24, pad: Sp.s10, solid: true),
            if (a.locked)
              Icon(AppIcons.lock,
                  size: 14, color: colors.onSurface.withValues(alpha: 0.35)),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              a.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            if (a.subtitle != null) ...[
              const SizedBox(height: Sp.s2),
              Text(
                a.subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.bodySmall?.copyWith(
                  color: colors.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  // Compact tile: icon chip + label, centered as a group so a single-line
  // label sits balanced (no top-heavy gap).
  Widget _compactContent(
      BuildContext context, BentoAction a, ColorScheme colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _iconChip(a, size: 20, pad: Sp.s8),
            if (a.locked)
              Icon(AppIcons.lock,
                  size: 13, color: colors.onSurface.withValues(alpha: 0.35)),
          ],
        ),
        const SizedBox(height: Sp.s8),
        // Scale the label down to fit one line instead of truncating: a long
        // label like "Customers" shrinks slightly rather than reading "Custo…",
        // while short labels ("Snap") keep their size. Flexible + the infinite
        // width give FittedBox the tile's bounds so it never overflows.
        Flexible(
          child: SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                a.label,
                maxLines: 1,
                style: context.textStyles.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
