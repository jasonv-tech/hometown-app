import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/constants/durations.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// A labeled group whose body folds away with an animated chevron — the
/// app-standard collapsible section (settings, detail screens). Defaults to
/// expanded so nothing is hidden from first-time users; pass
/// `initiallyExpanded: false` for rarely-touched groups (e.g. Legal).
class CollapsibleSection extends StatefulWidget {
  const CollapsibleSection({
    required this.title,
    required this.children,
    super.key,
    this.initiallyExpanded = true,
    this.trailing,
  });

  final String title;
  final List<Widget> children;
  final bool initiallyExpanded;

  /// Optional widget shown at the right of the header (e.g. a count badge).
  final Widget? trailing;

  @override
  State<CollapsibleSection> createState() => _CollapsibleSectionState();
}

class _CollapsibleSectionState extends State<CollapsibleSection> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final reduce = context.reduceMotion;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          borderRadius: BorderRadius.circular(Rd.small),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Sp.s6),
            child: Row(
              children: [
                Expanded(
                  child: LabelText.s(widget.title, uppercase: true),
                ),
                if (widget.trailing != null) widget.trailing!,
                const SizedBox(width: Sp.s6),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0,
                  duration: reduce ? Duration.zero : AppDurations.base,
                  child: Icon(
                    AppIcons.chevronDown,
                    size: 18,
                    color: context.colors.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Sp.s8),
        AnimatedSize(
          duration: reduce ? Duration.zero : AppDurations.base,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: _expanded
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: widget.children,
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
