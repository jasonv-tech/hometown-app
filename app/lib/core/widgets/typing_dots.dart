import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';

/// The classic "someone is typing" bubble: three dots pulsing in a wave.
/// [isAi] adds the sparkle so AI activity reads differently from a human.
class TypingBubble extends StatelessWidget {
  const TypingBubble({super.key, this.isAi = false});

  final bool isAi;

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: Sp.s4),
        padding: const EdgeInsets.symmetric(
          horizontal: Sp.s14,
          vertical: Sp.s12,
        ),
        decoration: BoxDecoration(
          color: isAi
              ? portal.accentSoft
              : context.colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(Rd.large),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isAi) ...[
              Icon(AppIcons.sparkleFill, size: 12, color: portal.accentStrong),
              const SizedBox(width: Sp.s8),
            ],
            const _Dots(),
          ],
        ),
      ),
    );
  }
}

class _Dots extends StatefulWidget {
  const _Dots();

  @override
  State<_Dots> createState() => _DotsState();
}

class _DotsState extends State<_Dots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = context.colors.onSurface;
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: Sp.s4),
            Opacity(
              // Staggered wave: each dot peaks a third of a cycle apart.
              opacity:
                  0.25 +
                  0.75 *
                      (0.5 +
                          0.5 *
                              _wave((_controller.value - i / 3) % 1.0)),
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  double _wave(double t) =>
      t < 0.5 ? (t * 4 - 1) : (3 - t * 4); // triangle in [-1, 1]
}
