import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// Email field with live domain suggestions ("user@gm" → "user@gmail.com") and
/// a valid/invalid affordance. Validation itself is owned by the form (pass
/// [errorText]); this widget adds the dynamic domain-complete chip + check icon.
class AppEmailField extends StatefulWidget {
  const AppEmailField({
    required this.label,
    required this.controller,
    super.key,
    this.hint,
    this.errorText,
    this.onChanged,
    this.textInputAction,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppEmailField> createState() => _AppEmailFieldState();
}

class _AppEmailFieldState extends State<AppEmailField> {
  static const _domains = [
    'gmail.com',
    'yahoo.com',
    'outlook.com',
    'hotmail.com',
    'icloud.com',
    'aol.com',
    'proton.me',
  ];
  static final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  List<String> _suggestions = const [];

  void _onChanged(String v) {
    widget.onChanged?.call(v);
    final at = v.indexOf('@');
    if (at < 0) {
      setState(() => _suggestions = const []);
      return;
    }
    final local = v.substring(0, at);
    final partial = v.substring(at + 1).toLowerCase();
    if (local.isEmpty) {
      setState(() => _suggestions = const []);
      return;
    }
    final matches = _domains
        .where((d) => partial.isEmpty || d.startsWith(partial))
        .where((d) => d != partial) // already fully typed → no chip
        .take(3)
        .map((d) => '$local@$d')
        .toList();
    setState(() => _suggestions = matches);
  }

  void _apply(String full) {
    widget.controller
      ..text = full
      ..selection = TextSelection.collapsed(offset: full.length);
    widget.onChanged?.call(full);
    setState(() => _suggestions = const []);
  }

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    final hasError = widget.errorText != null;
    final value = widget.controller.text.trim();
    final isValid = value.isNotEmpty && _emailRe.hasMatch(value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabelText.s(widget.label, uppercase: true),
        const SizedBox(height: Sp.s6),
        TextField(
          controller: widget.controller,
          keyboardType: TextInputType.emailAddress,
          textInputAction: widget.textInputAction,
          onChanged: _onChanged,
          onSubmitted: widget.onSubmitted,
          autocorrect: false,
          decoration: InputDecoration(
            hintText: widget.hint,
            suffixIcon: value.isEmpty
                ? null
                : Icon(
                    isValid ? AppIcons.check : AppIcons.close,
                    color: isValid ? portal.accent : context.colors.error,
                    size: 18,
                  ),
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
        if (_suggestions.isNotEmpty) ...[
          const SizedBox(height: Sp.s8),
          Wrap(
            spacing: Sp.s8,
            runSpacing: Sp.s8,
            children: [
              for (final s in _suggestions)
                ActionChip(
                  label: Text(s),
                  onPressed: () => _apply(s),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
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
