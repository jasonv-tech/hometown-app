import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// Standard empty state: icon bubble + title + optional body + optional CTA.
/// Never ship a bare "No data" string; always a specific copy and a next step.
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    required this.icon,
    required this.title,
    super.key,
    this.message,
    this.actionLabel,
    this.onAction,
    this.steps,
    this.secondaryLabel,
    this.onSecondary,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Optional "how it works" steps shown as a numbered list under the message,
  /// so an empty screen still teaches its value instead of looking blank.
  final List<String>? steps;

  /// Optional secondary (text) action below the primary CTA.
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        builder: (context, t, child) => Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - t)),
            child: child,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(Sp.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: portal.accentSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 40, color: portal.accent),
              ),
              const SizedBox(height: Sp.s20),
              TitleText.m(title, align: TextAlign.center),
              if (message != null) ...[
                const SizedBox(height: Sp.s8),
                BodyText.m(message!, align: TextAlign.center, muted: true),
              ],
              if (steps != null && steps!.isNotEmpty) ...[
                const SizedBox(height: Sp.s20),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Column(
                    children: [
                      for (var i = 0; i < steps!.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: Sp.s10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 22,
                                height: 22,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: portal.accentSoft,
                                  shape: BoxShape.circle,
                                ),
                                child: LabelText.s(
                                  '${i + 1}',
                                  color: portal.accentStrong,
                                ),
                              ),
                              const SizedBox(width: Sp.s10),
                              Expanded(
                                child: BodyText.s(steps![i], muted: true),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: Sp.s20),
                FilledButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
              if (secondaryLabel != null && onSecondary != null) ...[
                const SizedBox(height: Sp.s8),
                TextButton(
                  onPressed: onSecondary,
                  child: Text(secondaryLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
