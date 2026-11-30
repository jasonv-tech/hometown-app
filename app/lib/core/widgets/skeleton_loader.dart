import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Loading placeholders. Wrap real-shaped content in [Skeletonized] so the
/// skeleton matches the eventual layout. Falls back to a static block when
/// the user has reduced motion enabled.
class Skeletonized extends StatelessWidget {
  const Skeletonized({
    required this.enabled,
    required this.child,
    super.key,
  });

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: enabled,
      effect: context.reduceMotion
          ? const SolidColorEffect(color: Color(0x22000000))
          : null,
      child: child,
    );
  }
}

/// A skeleton card placeholder for first-load lists. Shimmers (via
/// Skeletonizer) unless reduced-motion is on, in which case it's a static
/// tinted block.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key, this.height = 72});
  final double height;

  @override
  Widget build(BuildContext context) {
    final block = Container(
      height: height,
      margin: const EdgeInsets.only(bottom: Sp.s8),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(Rd.large),
        border: Border.all(color: context.colors.outline),
      ),
    );
    return Skeletonizer(
      effect: context.reduceMotion
          ? const SolidColorEffect(color: Color(0x22000000))
          : null,
      child: block,
    );
  }
}

/// Shimmering placeholder rows that mirror an avatar + two text lines list,
/// for social-graph screens (connections, saved, blocked) on first load.
class SkeletonRows extends StatelessWidget {
  const SkeletonRows({this.count = 6, super.key});
  final int count;

  @override
  Widget build(BuildContext context) {
    final surface = context.colors.surfaceContainerHighest;
    Widget bar(double w, double h) => Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(6),
          ),
        );
    return Skeletonizer(
      effect: context.reduceMotion
          ? const SolidColorEffect(color: Color(0x22000000))
          : null,
      child: ListView.separated(
        padding: const EdgeInsets.all(Sp.s16),
        itemCount: count,
        separatorBuilder: (_, _) => const SizedBox(height: Sp.s12),
        itemBuilder: (_, _) => Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: surface, shape: BoxShape.circle),
            ),
            const SizedBox(width: Sp.s12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                bar(140, 14),
                const SizedBox(height: Sp.s8),
                bar(90, 11),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
