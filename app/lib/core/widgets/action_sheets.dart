import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_form_sheet.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// One entry in a [RowActionMenu].
class RowAction {
  const RowAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.destructive = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool destructive;
}

/// A trailing 3-dot button that opens a sheet of row actions (edit, send,
/// duplicate, delete…). Generalises the social moderation-menu pattern so every
/// list row gets a consistent action affordance.
class RowActionMenu extends StatelessWidget {
  const RowActionMenu({required this.actions, super.key});

  final List<RowAction> actions;

  static Future<void> show(BuildContext context, List<RowAction> actions) {
    return AppFormSheet.show<void>(
      context,
      title: '',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final a in actions)
            InkWell(
              onTap: () {
                Navigator.of(context).pop();
                a.onTap();
              },
              borderRadius: BorderRadius.circular(Rd.medium),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Sp.s4,
                  vertical: Sp.s14,
                ),
                child: Row(
                  children: [
                    Icon(
                      a.icon,
                      size: 20,
                      color: a.destructive
                          ? context.colors.error
                          : context.portal.accent,
                    ),
                    const SizedBox(width: Sp.s14),
                    BodyText.m(
                      a.label,
                      color: a.destructive ? context.colors.error : null,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(AppIcons.more, size: 20),
      tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
      onPressed: () => unawaited(show(context, actions)),
    );
  }
}

/// One sort option: a label + the comparison it represents (the caller applies
/// the actual ordering).
class SortOption<T> {
  const SortOption(this.value, this.label);
  final T value;
  final String label;
}

/// A reusable "Sort by" bottom sheet. Returns the chosen value (or null on
/// dismiss). Pure client-side; the caller reorders its own list.
class AppSortSheet {
  static Future<T?> show<T>(
    BuildContext context, {
    required List<SortOption<T>> options,
    required T selected,
    String? title,
  }) {
    return AppFormSheet.show<T>(
      context,
      title: title ?? MaterialLocalizations.of(context).modalBarrierDismissLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final o in options)
            InkWell(
              onTap: () => Navigator.of(context).pop(o.value),
              borderRadius: BorderRadius.circular(Rd.medium),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Sp.s4,
                  vertical: Sp.s14,
                ),
                child: Row(
                  children: [
                    Expanded(child: BodyText.m(o.label)),
                    if (o.value == selected)
                      Icon(AppIcons.check,
                          size: 18, color: context.portal.accent),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
