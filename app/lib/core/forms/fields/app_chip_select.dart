import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// A dynamic multi-select of chips (services, trades, categories). Tapping a
/// chip toggles it; the selected set is reported live. Optional free-add lets
/// the user type a value not in the suggestions.
class AppChipMultiSelect extends StatelessWidget {
  const AppChipMultiSelect({
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
    super.key,
    this.errorText,
  });

  final String label;
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  final String? errorText;

  void _toggle(String value) {
    final next = {...selected};
    if (!next.remove(value)) next.add(value);
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabelText.s(label, uppercase: true),
        const SizedBox(height: Sp.s8),
        Wrap(
          spacing: Sp.s8,
          runSpacing: Sp.s8,
          children: [
            for (final o in options)
              FilterChip(
                label: Text(o),
                selected: selected.contains(o),
                onSelected: (_) => _toggle(o),
                selectedColor: portal.accentSoft,
                checkmarkColor: portal.accentStrong,
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
        if (hasError) ...[
          const SizedBox(height: Sp.s4),
          BodyText.s(errorText!, color: context.colors.error),
        ],
      ],
    );
  }
}

/// A single-select chip group (e.g. job status, urgency) — a richer, more
/// tappable alternative to a dropdown for small enum sets.
class AppChipSingleSelect<T> extends StatelessWidget {
  const AppChipSingleSelect({
    required this.label,
    required this.options,
    required this.value,
    required this.labelOf,
    required this.onChanged,
    super.key,
  });

  final String label;
  final List<T> options;
  final T? value;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabelText.s(label, uppercase: true),
        const SizedBox(height: Sp.s8),
        Wrap(
          spacing: Sp.s8,
          runSpacing: Sp.s8,
          children: [
            for (final o in options)
              ChoiceChip(
                label: Text(labelOf(o)),
                selected: value == o,
                onSelected: (_) => onChanged(o),
                selectedColor: portal.accentSoft,
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
      ],
    );
  }
}
