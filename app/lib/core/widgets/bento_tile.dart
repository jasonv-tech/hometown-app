import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/constants/durations.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';

/// A dashboard bento cell. Wraps content in a bordered surface with a soft
/// shadow. Interactive tiles get a subtle hover/press lift.
class BentoTile extends StatefulWidget {
  const BentoTile({
    required this.child,
    super.key,
    this.onTap,
    this.padding = const EdgeInsets.all(Sp.s16),
    this.tonal = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final bool tonal;

  @override
  State<BentoTile> createState() => _BentoTileState();
}

class _BentoTileState extends State<BentoTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final interactive = widget.onTap != null;
    final tile = AnimatedContainer(
      duration: context.reduceMotion ? Duration.zero : AppDurations.fast,
      transform: Matrix4.translationValues(0, _pressed ? 1 : 0, 0),
      padding: widget.padding,
      decoration: BoxDecoration(
        color: widget.tonal
            ? context.portal.accentSoft
            : context.colors.surface,
        borderRadius: BorderRadius.circular(Rd.large),
        border: Border.all(color: context.colors.outline),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDark ? 0.18 : 0.05),
            blurRadius: 18,
            offset: const Offset(0, 6),
            spreadRadius: -10,
          ),
        ],
      ),
      child: widget.child,
    );

    if (!interactive) return tile;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: tile,
    );
  }
}
