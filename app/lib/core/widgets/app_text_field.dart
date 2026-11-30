import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// The single form field across the app: a label above a filled, rounded
/// input that adopts the surface accent on focus. Keeps every form visually
/// consistent and keyboard-correct (type, capitalization, action).
///
/// When [obscureText] is true (password fields) it shows a built-in
/// show/hide eye toggle, so every password input across the app gets the
/// expected reveal affordance without each call site wiring it up.
class AppTextField extends StatefulWidget {
  const AppTextField({
    required this.label,
    super.key,
    this.controller,
    this.hint,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.sentences,
    this.maxLines = 1,
    this.inputFormatters,
    this.autofocus = false,
    this.focusNode,
    this.obscureText = false,
    this.readOnly = false,
    this.onChanged,
    this.onSubmitted,
    this.validator,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final int maxLines;
  final List<TextInputFormatter>? inputFormatters;
  final bool autofocus;
  final FocusNode? focusNode;
  final bool obscureText;
  final bool readOnly;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? Function(String?)? validator;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscured = widget.obscureText;

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabelText.s(widget.label, uppercase: true),
        const SizedBox(height: Sp.s6),
        TextFormField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          readOnly: widget.readOnly,
          autofocus: widget.autofocus,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          textCapitalization: widget.textCapitalization,
          maxLines: widget.maxLines,
          obscureText: _obscured,
          inputFormatters: widget.inputFormatters,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted,
          validator: widget.validator,
          decoration: InputDecoration(
            hintText: widget.hint,
            filled: true,
            fillColor: context.colors.surfaceContainerHighest.withValues(
              alpha: context.isDark ? 0.4 : 0.6,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: Sp.s14,
              vertical: Sp.s14,
            ),
            // Built-in show/hide toggle for password fields.
            suffixIcon: widget.obscureText
                ? IconButton(
                    onPressed: () => setState(() => _obscured = !_obscured),
                    icon: Icon(
                      _obscured
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: context.colors.onSurfaceVariant,
                      size: 22,
                    ),
                    tooltip: _obscured
                        ? context.l10n.commonShow
                        : context.l10n.commonHide,
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Rd.medium),
              borderSide: BorderSide(color: context.colors.outline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Rd.medium),
              borderSide: BorderSide(color: context.colors.outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Rd.medium),
              borderSide: BorderSide(color: portal.accent, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
