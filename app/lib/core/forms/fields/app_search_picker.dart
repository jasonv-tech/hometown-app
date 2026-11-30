import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// A generic searchable picker — the replacement for flat dropdowns. Renders a
/// tappable field showing the current selection; tapping opens a bottom sheet
/// with a live search box that filters [items] as the user types. Optionally
/// offers a "create new" action. Reused for customer / trade / category pickers.
class AppSearchPicker<T> extends StatelessWidget {
  const AppSearchPicker({
    required this.label,
    required this.items,
    required this.labelOf,
    required this.onSelected,
    super.key,
    this.value,
    this.hint,
    this.errorText,
    this.subtitleOf,
    this.searchableOf,
    this.leadingIcon,
    this.onCreateNew,
    this.createNewLabel,
    this.createNewLabelBuilder,
  });

  final String label;
  final List<T> items;
  final T? value;

  /// Display text for an item.
  final String Function(T) labelOf;

  /// Optional second line per item (e.g. a customer's phone).
  final String Function(T)? subtitleOf;

  /// The text matched against the query (defaults to labelOf + subtitle).
  final String Function(T)? searchableOf;

  final ValueChanged<T> onSelected;
  final String? hint;
  final String? errorText;
  final IconData? leadingIcon;

  /// When provided, the sheet shows a "create new" row that calls this with the
  /// current query (e.g. add a customer inline).
  final void Function(String query)? onCreateNew;
  final String? createNewLabel;

  /// When provided, builds the "create new" row label from the live query
  /// (e.g. `Add "Maria"`), so the affordance reads naturally as the user types.
  final String Function(String query)? createNewLabelBuilder;

  /// Opens the search sheet standalone (no anchored field) and resolves with
  /// the picked item, or null when dismissed / "create new" was chosen.
  static Future<S?> showSheet<S>(
    BuildContext context, {
    required List<S> items,
    required String Function(S) labelOf,
    String Function(S)? subtitleOf,
    String Function(S)? searchableOf,
    IconData? leadingIcon,
    void Function(String query)? onCreateNew,
    String? createNewLabel,
    String Function(String query)? createNewLabelBuilder,
  }) {
    return showModalBottomSheet<S>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PickerSheet<S>(
        items: items,
        labelOf: labelOf,
        subtitleOf: subtitleOf,
        searchableOf: searchableOf,
        leadingIcon: leadingIcon,
        onCreateNew: onCreateNew,
        createNewLabel: createNewLabel,
        createNewLabelBuilder: createNewLabelBuilder,
      ),
    );
  }

  Future<void> _open(BuildContext context) async {
    final picked = await AppSearchPicker.showSheet<T>(
      context,
      items: items,
      labelOf: labelOf,
      subtitleOf: subtitleOf,
      searchableOf: searchableOf,
      leadingIcon: leadingIcon,
      onCreateNew: onCreateNew,
      createNewLabel: createNewLabel,
      createNewLabelBuilder: createNewLabelBuilder,
    );
    if (picked != null) onSelected(picked);
  }

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    final hasError = errorText != null;
    final display = value == null ? (hint ?? 'Select') : labelOf(value as T);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabelText.s(label, uppercase: true),
        const SizedBox(height: Sp.s6),
        InkWell(
          onTap: () => _open(context),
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
                if (leadingIcon != null) ...[
                  Icon(leadingIcon, size: 18, color: portal.accent),
                  const SizedBox(width: Sp.s10),
                ],
                Expanded(
                  child: BodyText.m(
                    display,
                    muted: value == null,
                  ),
                ),
                Icon(AppIcons.search, size: 18, color: context.colors.onSurface),
              ],
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: Sp.s4),
          BodyText.s(errorText!, color: context.colors.error),
        ],
      ],
    );
  }
}

class _PickerSheet<T> extends StatefulWidget {
  const _PickerSheet({
    required this.items,
    required this.labelOf,
    this.subtitleOf,
    this.searchableOf,
    this.leadingIcon,
    this.onCreateNew,
    this.createNewLabel,
    this.createNewLabelBuilder,
  });

  final List<T> items;
  final String Function(T) labelOf;
  final String Function(T)? subtitleOf;
  final String Function(T)? searchableOf;
  final IconData? leadingIcon;
  final void Function(String query)? onCreateNew;
  final String? createNewLabel;
  final String Function(String query)? createNewLabelBuilder;

  @override
  State<_PickerSheet<T>> createState() => _PickerSheetState<T>();
}

class _PickerSheetState<T> extends State<_PickerSheet<T>> {
  String _query = '';

  List<T> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.items;
    return widget.items.where((it) {
      final hay = (widget.searchableOf?.call(it) ??
              '${widget.labelOf(it)} ${widget.subtitleOf?.call(it) ?? ''}')
          .toLowerCase();
      return hay.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final results = _filtered;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
          left: Sp.s16,
          right: Sp.s16,
          top: Sp.s4,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              autofocus: true,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Rd.medium),
                ),
              ),
            ),
            const SizedBox(height: Sp.s8),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final it in results)
                    ListTile(
                      leading: widget.leadingIcon == null
                          ? null
                          : Icon(widget.leadingIcon,
                              color: context.portal.accent),
                      title: Text(widget.labelOf(it)),
                      subtitle: widget.subtitleOf == null
                          ? null
                          : Text(widget.subtitleOf!(it)),
                      onTap: () => Navigator.of(context).pop(it),
                    ),
                  if (widget.onCreateNew != null)
                    ListTile(
                      leading: Icon(AppIcons.add, color: context.portal.accent),
                      title: Text(
                        widget.createNewLabelBuilder?.call(_query.trim()) ??
                            widget.createNewLabel ??
                            (_query.isEmpty
                                ? 'Create new'
                                : 'Create "$_query"'),
                        style: context.textStyles.bodyMedium?.copyWith(
                          color: context.portal.accent,
                        ),
                      ),
                      onTap: () {
                        Navigator.of(context).pop();
                        widget.onCreateNew!(_query);
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
