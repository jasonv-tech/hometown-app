import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/maps/maps_api.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// An address input with live Google Places autocomplete. As the user types
/// (debounced), it queries the server-side proxy and shows matching addresses;
/// tapping one fills the field and resolves coordinates via place details, so
/// the caller can drop a map pin. The key never touches the app.
class AppAddressField extends ConsumerStatefulWidget {
  const AppAddressField({
    required this.label,
    required this.controller,
    super.key,
    this.hint,
    this.onResolved,
    this.errorText,
    this.onChanged,
    this.textInputAction,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;

  /// Fired when the user taps a suggestion and we resolve its coordinates.
  final ValueChanged<GeoPlace>? onResolved;

  /// Inline error to show below the field (from the form validation state).
  final String? errorText;

  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  ConsumerState<AppAddressField> createState() => _AppAddressFieldState();
}

class _AppAddressFieldState extends ConsumerState<AppAddressField> {
  Timer? _debounce;
  List<PlaceSuggestion> _suggestions = const [];
  bool _loading = false;
  bool _suppress = false; // don't re-query right after picking a suggestion
  // One Places session token per editing session keeps billing cheap.
  String? _session;
  int _seq = 0; // guards against out-of-order async results

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged() {
    widget.onChanged?.call(widget.controller.text);
    if (_suppress) {
      _suppress = false;
      return;
    }
    _debounce?.cancel();
    final q = widget.controller.text.trim();
    if (q.length < 3) {
      setState(() {
        _suggestions = const [];
        _loading = false;
      });
      return;
    }
    setState(() => _loading = true);
    _debounce = Timer(const Duration(milliseconds: 320), () => _query(q));
  }

  Future<void> _query(String q) async {
    _session ??= DateTime.now().microsecondsSinceEpoch.toString();
    final seq = ++_seq;
    final results = await ref
        .read(mapsApiProvider)
        .autocomplete(q, session: _session);
    if (!mounted || seq != _seq) return;
    setState(() {
      _suggestions = results;
      _loading = false;
    });
  }

  Future<void> _pick(PlaceSuggestion s) async {
    _suppress = true;
    widget.controller
      ..text = s.full
      ..selection = TextSelection.collapsed(offset: s.full.length);
    setState(() {
      _suggestions = const [];
      _loading = false;
    });
    FocusScope.of(context).unfocus();
    final place = await ref
        .read(mapsApiProvider)
        .placeDetails(s.placeId, session: _session);
    _session = null; // session ends when a place is selected
    if (place != null) widget.onResolved?.call(place);
  }

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    final hasError = widget.errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabelText.s(widget.label, uppercase: true),
        const SizedBox(height: Sp.s6),
        TextField(
          controller: widget.controller,
          textCapitalization: TextCapitalization.words,
          textInputAction: widget.textInputAction,
          onSubmitted: widget.onSubmitted,
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: Icon(AppIcons.mapPin, color: portal.accent),
            suffixIcon: _loading
                ? const Padding(
                    padding: EdgeInsets.all(Sp.s12),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : null,
            filled: true,
            fillColor: context.colors.surfaceContainerHighest.withValues(
              alpha: context.isDark ? 0.4 : 0.6,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: Sp.s14,
              vertical: Sp.s14,
            ),
            border: _border(context.colors.outline),
            enabledBorder: _border(
              hasError ? context.colors.error : context.colors.outline,
            ),
            focusedBorder: _border(
              hasError ? context.colors.error : portal.accent,
              width: 2,
            ),
          ),
        ),
        // Inline suggestions — rendered in the form flow (not an Overlay), so
        // they reliably show inside bottom sheets / scroll views.
        if (_suggestions.isNotEmpty) ...[
          const SizedBox(height: Sp.s6),
          _SuggestionList(suggestions: _suggestions, onPick: _pick),
        ],
        if (hasError) ...[
          const SizedBox(height: Sp.s4),
          BodyText.s(widget.errorText!, color: context.colors.error),
        ],
      ],
    );
  }

  OutlineInputBorder _border(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(Rd.medium),
        borderSide: BorderSide(color: color, width: width),
      );
}

class _SuggestionList extends StatelessWidget {
  const _SuggestionList({required this.suggestions, required this.onPick});

  final List<PlaceSuggestion> suggestions;
  final ValueChanged<PlaceSuggestion> onPick;

  @override
  Widget build(BuildContext context) {
    // A plain Column (no inner ListView) so it composes inside the form's
    // SingleChildScrollView without nested-scroll conflicts. Places returns at
    // most ~5 suggestions, so no scrolling is needed.
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(Rd.medium),
      color: context.colors.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < suggestions.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                color: context.colors.outline.withValues(alpha: 0.3),
              ),
            ListTile(
              dense: true,
              leading: Icon(
                AppIcons.mapPin,
                size: 18,
                color: context.portal.accent,
              ),
              title: Text(
                suggestions[i].primary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: suggestions[i].secondary.isEmpty
                  ? null
                  : Text(
                      suggestions[i].secondary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
              onTap: () => onPick(suggestions[i]),
            ),
          ],
        ],
      ),
    );
  }
}
