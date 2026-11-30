import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';

/// A reusable list header: a search field + a horizontal row of filter chips,
/// matching the messages inbox. Drop it above any list so every list in the
/// app gets the same modern search-and-filter affordance.
///
/// Generic over the filter enum [T]. Parent owns the query + selected filter.
class ListControls<T> extends StatelessWidget {
  const ListControls({
    required this.searchHint,
    required this.query,
    required this.onQuery,
    required this.filters,
    required this.selected,
    required this.onFilter,
    super.key,
    this.showSearch = true,
  });

  final String searchHint;
  final String query;
  final ValueChanged<String> onQuery;

  /// Ordered filter options as (value, label).
  final List<(T, String)> filters;
  final T selected;
  final ValueChanged<T> onFilter;

  /// Hide the search field for filter-only headers (e.g. the earnings window).
  final bool showSearch;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (showSearch)
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s8, Sp.s16, Sp.s4),
            child: _SearchField(
              hint: searchHint,
              query: query,
              onChanged: onQuery,
            ),
          ),
        if (filters.length > 1)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s4, Sp.s16, Sp.s8),
            child: Row(
              children: [
                for (final (value, label) in filters)
                  Padding(
                    padding: const EdgeInsets.only(right: Sp.s8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: selected == value,
                      onSelected: (_) => onFilter(value),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SearchField extends StatefulWidget {
  const _SearchField({
    required this.hint,
    required this.query,
    required this.onChanged,
  });
  final String hint;
  final String query;
  final ValueChanged<String> onChanged;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  late final TextEditingController _ctrl =
      TextEditingController(text: widget.query);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _ctrl,
      onChanged: widget.onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        isDense: true,
        hintText: widget.hint,
        prefixIcon: const Icon(AppIcons.search, size: 20),
        suffixIcon: _ctrl.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(AppIcons.close, size: 18),
                onPressed: () {
                  _ctrl.clear();
                  widget.onChanged('');
                  setState(() {});
                },
              ),
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Rd.pill),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

/// Case-insensitive substring match helper for list search.
bool listMatch(String query, Iterable<String?> haystacks) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  for (final h in haystacks) {
    if (h != null && h.toLowerCase().contains(q)) return true;
  }
  return false;
}
