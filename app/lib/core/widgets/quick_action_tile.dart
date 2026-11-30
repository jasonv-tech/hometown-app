import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/constants/durations.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// A quick-action button: tinted icon chip + label, optionally locked for
/// gated (premium) actions. Used in the dashboard quick-actions grid. Presses
/// give a subtle scale (matching `BentoTile`) so the grid feels tactile.
class QuickActionTile extends StatefulWidget {
  const QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
    this.locked = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool locked;

  @override
  State<QuickActionTile> createState() => _QuickActionTileState();
}

class _QuickActionTileState extends State<QuickActionTile> {
  bool _pressed = false;

  void _set(bool v) => setState(() => _pressed = v);

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    final reduce = context.reduceMotion;
    return GestureDetector(
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed && !reduce ? 0.97 : 1,
        duration: reduce ? Duration.zero : AppDurations.fast,
        curve: Curves.easeOut,
        child: Opacity(
          opacity: widget.locked ? 0.6 : 1,
          child: AnimatedContainer(
            duration: reduce ? Duration.zero : AppDurations.fast,
            padding: const EdgeInsets.all(Sp.s12),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(Rd.medium),
              border: Border.all(
                color: _pressed ? portal.accent : context.colors.outline,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: portal.accentSoft,
                        borderRadius: BorderRadius.circular(Rd.small),
                      ),
                      child: Icon(
                        widget.icon,
                        size: 18,
                        color: portal.accentStrong,
                      ),
                    ),
                    if (widget.locked)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Icon(
                          AppIcons.lock,
                          size: 12,
                          color: context.colors.onSurface
                              .withValues(alpha: 0.5),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: Sp.s8),
                LabelText.m(widget.label, color: context.colors.onSurface),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
