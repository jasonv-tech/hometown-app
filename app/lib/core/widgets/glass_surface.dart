import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';

/// A frosted-glass surface: a blurred backdrop with a translucent tint and a
/// hairline top border — the premium chrome used behind the bottom nav, app
/// bars, and sheets.
///
/// Accessibility-first: when the platform requests reduced transparency or
/// reduced motion (which we treat as the same intent here), it falls back to a
/// near-opaque solid surface — no blur — so the chrome stays legible and cheap.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    required this.child,
    super.key,
    this.blur = 18,
    this.opacity = 0.72,
    this.topBorder = true,
    this.tint,
  });

  final Widget child;
  final double blur;
  final double opacity;
  final bool topBorder;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final base = tint ?? context.colors.surface;
    final reduceTransparency =
        SchedulerBinding.instance.platformDispatcher.accessibilityFeatures
            .reduceMotion ||
        MediaQuery.of(context).disableAnimations;

    final border = topBorder
        ? Border(
            top: BorderSide(
              color: context.colors.onSurface.withValues(alpha: 0.08),
            ),
          )
        : null;

    // Reduced-transparency / reduced-motion: solid, no blur.
    if (reduceTransparency) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: base.withValues(alpha: 0.98),
          border: border,
        ),
        child: child,
      );
    }

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: base.withValues(alpha: opacity),
            border: border,
          ),
          child: child,
        ),
      ),
    );
  }
}
