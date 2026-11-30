import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';

/// A draggable before/after comparison: the "after" image fills the frame and
/// the "before" image is revealed up to a vertical handle the user drags left
/// and right. The signature "wow" interaction of the showcase.
class BeforeAfterSlider extends StatefulWidget {
  const BeforeAfterSlider({
    required this.beforeUrl,
    required this.afterUrl,
    this.beforeLabel = 'Before',
    this.afterLabel = 'After',
    super.key,
  });

  final String beforeUrl;
  final String afterUrl;
  final String beforeLabel;
  final String afterLabel;

  @override
  State<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends State<BeforeAfterSlider> {
  // 0 = all "after", 1 = all "before". Start centered.
  double _t = 0.5;
  bool _dragging = false;

  void _setT(double v) {
    final next = v.clamp(0.0, 1.0);
    // A little tactile click when hitting either rail.
    if ((next == 0.0 && _t != 0.0) || (next == 1.0 && _t != 1.0)) {
      unawaited(HapticFeedback.selectionClick());
    }
    setState(() => _t = next);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        return GestureDetector(
          onHorizontalDragStart: (_) => setState(() => _dragging = true),
          onHorizontalDragEnd: (_) => setState(() => _dragging = false),
          onHorizontalDragUpdate: (d) => _setT(_t + d.delta.dx / w),
          onTapDown: (d) => _setT(d.localPosition.dx / w),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Rd.large),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // After (base layer): fills the whole frame.
                Positioned.fill(child: _img(context, widget.afterUrl)),
                _badge(context, widget.afterLabel, Alignment.bottomRight),
                // Before, revealed only on the left of the handle: a window of
                // explicit width (w * _t) that clips the full-width before image
                // (OverflowBox keeps it at full width inside the narrow window,
                // so we see the left slice — not a squished whole image).
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: w * _t,
                  child: ClipRect(
                    child: OverflowBox(
                      alignment: Alignment.centerLeft,
                      minWidth: w,
                      maxWidth: w,
                      child: SizedBox(
                        width: w,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            _img(context, widget.beforeUrl),
                            _badge(
                              context,
                              widget.beforeLabel,
                              Alignment.bottomLeft,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Divider line — a dark hairline under the white line keeps it
                // visible over both bright and dark photos.
                Positioned(
                  left: _t * w - 1.5,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 3,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.45),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
                // Handle: a white knob with a dark ring + two opposed chevrons,
                // and a subtle scale-up while dragging.
                Positioned(
                  left: _t * w - 20,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: AnimatedScale(
                      scale: _dragging ? 1.12 : 1.0,
                      duration: const Duration(milliseconds: 120),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.black.withValues(alpha: 0.15),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.35),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(AppIcons.chevronLeft,
                                size: 14, color: context.colors.surface),
                            Icon(AppIcons.chevronRight,
                                size: 14, color: context.colors.surface),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _img(BuildContext context, String url) => Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => ColoredBox(
          color: context.colors.surfaceContainerHighest,
          child: Icon(AppIcons.camera, color: context.colors.onSurfaceVariant),
        ),
        loadingBuilder: (_, child, p) => p == null
            ? child
            : ColoredBox(color: context.colors.surfaceContainerHighest),
      );

  Widget _badge(BuildContext context, String text, Alignment align) => Align(
        alignment: align,
        child: Padding(
          padding: const EdgeInsets.all(Sp.s8),
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: Sp.s8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(Rd.pill),
            ),
            child: Text(
              text.toUpperCase(),
              style: context.textStyles.labelSmall?.copyWith(
                color: Colors.white,
              ),
            ),
          ),
        ),
      );
}
