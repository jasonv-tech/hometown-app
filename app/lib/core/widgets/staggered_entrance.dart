import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';

/// Fades + slides a list of children in, one after another, on first build —
/// the entrance choreography used across the app's primary screens. Honors
/// reduced-motion (renders instantly) and only animates once per mount, so
/// rebuilds from data changes don't re-trigger it.
///
/// Wrap the children you'd otherwise pass to a [Column]; spacing is preserved
/// because each child animates in place.
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    required this.children,
    super.key,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.interval = const Duration(milliseconds: 60),
    this.duration = const Duration(milliseconds: 360),
    this.offset = 16,
  });

  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;

  /// Delay added per successive child.
  final Duration interval;

  /// How long each child's own fade/slide runs.
  final Duration duration;

  /// Vertical travel (logical px) each child slides up from.
  final double offset;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    final total = widget.duration +
        widget.interval * widget.children.length.clamp(0, 24);
    _controller = AnimationController(vsync: this, duration: total);
    unawaited(_controller.forward());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (context.reduceMotion) {
      return Column(
        crossAxisAlignment: widget.crossAxisAlignment,
        children: widget.children,
      );
    }
    final totalMs = _controller.duration!.inMilliseconds;
    return Column(
      crossAxisAlignment: widget.crossAxisAlignment,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          _StaggerItem(
            controller: _controller,
            startMs: (widget.interval * i).inMilliseconds,
            spanMs: widget.duration.inMilliseconds,
            totalMs: totalMs,
            offset: widget.offset,
            child: widget.children[i],
          ),
      ],
    );
  }
}

class _StaggerItem extends StatelessWidget {
  const _StaggerItem({
    required this.controller,
    required this.startMs,
    required this.spanMs,
    required this.totalMs,
    required this.offset,
    required this.child,
  });

  final AnimationController controller;
  final int startMs;
  final int spanMs;
  final int totalMs;
  final double offset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final begin = (startMs / totalMs).clamp(0.0, 1.0);
    final end = ((startMs + spanMs) / totalMs).clamp(0.0, 1.0);
    final curved = CurvedAnimation(
      parent: controller,
      curve: Interval(begin, end, curve: Curves.easeOutCubic),
    );
    return AnimatedBuilder(
      animation: curved,
      builder: (_, c) => Opacity(
        opacity: curved.value,
        child: Transform.translate(
          offset: Offset(0, offset * (1 - curved.value)),
          child: c,
        ),
      ),
      child: child,
    );
  }
}
