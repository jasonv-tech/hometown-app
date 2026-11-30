import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// A dynamic date/time picker: quick chips (Today, Tomorrow, Next week) for the
/// common cases plus a tappable field that opens the native date+time pickers.
/// Shows the selected value formatted; blocks past dates when [futureOnly].
class AppDateTimeField extends StatelessWidget {
  const AppDateTimeField({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
    this.includeTime = true,
    this.futureOnly = true,
    this.errorText,
    this.hint,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final bool includeTime;
  final bool futureOnly;
  final String? errorText;
  final String? hint;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: value ?? now,
      firstDate: futureOnly ? now : DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (date == null) return;
    if (!includeTime) {
      onChanged(DateTime(date.year, date.month, date.day));
      return;
    }
    if (!context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(value ?? now),
    );
    onChanged(
      DateTime(
        date.year,
        date.month,
        date.day,
        time?.hour ?? 9,
        time?.minute ?? 0,
      ),
    );
  }

  void _quick(int addDays) {
    final base = DateTime.now().add(Duration(days: addDays));
    onChanged(DateTime(base.year, base.month, base.day, 9));
  }

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    final hasError = errorText != null;
    final display = value == null
        ? (hint ?? context.l10n.datePick)
        : includeTime
            ? Fmt.dayMonthTime(value!)
            : Fmt.dayMonth(value!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabelText.s(label, uppercase: true),
        const SizedBox(height: Sp.s6),
        InkWell(
          onTap: () => _pick(context),
          borderRadius: BorderRadius.circular(Rd.medium),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Sp.s14,
              vertical: Sp.s16,
            ),
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerHighest.withValues(
                alpha: context.isDark ? 0.4 : 0.6,
              ),
              borderRadius: BorderRadius.circular(Rd.medium),
              border: Border.all(
                color: hasError ? context.colors.error : context.colors.outline,
              ),
            ),
            child: Row(
              children: [
                Icon(AppIcons.schedule, size: 18, color: portal.accent),
                const SizedBox(width: Sp.s10),
                Expanded(child: BodyText.m(display, muted: value == null)),
                if (value != null)
                  InkWell(
                    onTap: () => onChanged(null),
                    child: Icon(
                      AppIcons.close,
                      size: 16,
                      color: context.colors.onSurface,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Sp.s8),
        Wrap(
          spacing: Sp.s8,
          children: [
            _QuickChip(label: context.l10n.dateToday, onTap: () => _quick(0)),
            _QuickChip(
              label: context.l10n.dateTomorrow,
              onTap: () => _quick(1),
            ),
            _QuickChip(
              label: context.l10n.dateNextWeek,
              onTap: () => _quick(7),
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

class _QuickChip extends StatelessWidget {
  const _QuickChip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ActionChip(
        label: Text(label),
        onPressed: onTap,
        visualDensity: VisualDensity.compact,
      );
}
