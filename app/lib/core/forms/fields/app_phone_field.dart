import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/forms/fields/country_codes.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// Live formats a US/Canada national number as the user types: 5551234567 →
/// (555) 123-4567. Non-NANP countries get light grouping but no mask.
class _PhoneFormatter extends TextInputFormatter {
  _PhoneFormatter(this.country, {this.allowText = false});
  final Country country;
  final bool allowText;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (allowText && newValue.text.contains(RegExp('[a-zA-Z]'))) {
      return newValue;
    }
    var digits = newValue.text.replaceAll(RegExp('[^0-9]'), '');
    final isNanp = country.dial == '1';
    if (!isNanp) {
      return TextEditingValue(
        text: digits,
        selection: TextSelection.collapsed(offset: digits.length),
      );
    }
    // A pasted "+1 555 123 4567" arrives as 11 digits; dropping the trailing
    // digit instead of the leading country code would silently change the
    // number, so strip the leading 1 first.
    if (digits.length == 11 && digits.startsWith('1')) {
      digits = digits.substring(1);
    }
    final d = digits.length > 10 ? digits.substring(0, 10) : digits;
    final b = StringBuffer();
    for (var i = 0; i < d.length; i++) {
      if (i == 0) b.write('(');
      if (i == 3) b.write(') ');
      if (i == 6) b.write('-');
      b.write(d[i]);
    }
    final text = b.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// A phone field with a country selector (flag + dial code) and live number
/// formatting. The bound controller holds the *formatted national* number; use
/// the `PhoneValue` extension (`e164` / `digitsOf`) for the value to store.
/// Defaults to US (+1).
class AppPhoneField extends StatefulWidget {
  const AppPhoneField({
    required this.label,
    required this.controller,
    super.key,
    this.initialCountry,
    this.errorText,
    this.onChanged,
    this.onCountryChanged,
    this.textInputAction,
    this.onSubmitted,
    this.lockCountry = false,
    this.allowText = false,
    this.hintText,
  });

  final String label;
  final TextEditingController controller;
  final Country? initialCountry;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<Country>? onCountryChanged;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  /// Hybrid mode for recipient-style fields (e.g. the SMS "To:" box): input
  /// containing letters passes through unmasked so it can drive a name search,
  /// while pure-digit input keeps the phone mask.
  final bool allowText;

  /// Overrides the default `(555) 123-4567` hint.
  final String? hintText;

  /// When true the country code is fixed (no picker). Used where outbound is
  /// US/Canada-only (e.g. the SMS line), so the user can't pick an
  /// international code that wouldn't actually deliver.
  final bool lockCountry;

  @override
  State<AppPhoneField> createState() => _AppPhoneFieldState();
}

class _AppPhoneFieldState extends State<AppPhoneField> {
  late Country _country = widget.initialCountry ?? Countries.us;

  Future<void> _pickCountry() async {
    final picked = await showModalBottomSheet<Country>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _CountrySheet(selected: _country),
    );
    if (picked != null && mounted) {
      setState(() => _country = picked);
      widget.onCountryChanged?.call(picked);
      widget.onChanged?.call(widget.controller.text);
    }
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
        Row(
          children: [
            // Country selector chip (tappable unless the country is locked).
            InkWell(
              onTap: widget.lockCountry ? null : _pickCountry,
              borderRadius: BorderRadius.circular(Rd.medium),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: Sp.s12,
                  vertical: Sp.s14,
                ),
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerHighest.withValues(
                    alpha: context.isDark ? 0.4 : 0.6,
                  ),
                  borderRadius: BorderRadius.circular(Rd.medium),
                  border: Border.all(color: context.colors.outline),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_country.flag, style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: Sp.s6),
                    BodyText.m(_country.dialPlus),
                    if (!widget.lockCountry)
                      Icon(
                        Icons.arrow_drop_down,
                        color: context.colors.onSurface,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: Sp.s8),
            Expanded(
              child: TextField(
                controller: widget.controller,
                keyboardType: widget.allowText
                    ? TextInputType.text
                    : TextInputType.phone,
                textInputAction: widget.textInputAction,
                onSubmitted: widget.onSubmitted,
                onChanged: widget.onChanged,
                inputFormatters: [
                  _PhoneFormatter(_country, allowText: widget.allowText),
                ],
                decoration: InputDecoration(
                  hintText:
                      widget.hintText ??
                      (_country.dial == '1' ? '(555) 123-4567' : null),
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
            ),
          ],
        ),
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

/// Helpers to extract the storable value from the field's formatted text.
extension PhoneValue on AppPhoneField {
  /// Just the digits typed (national number).
  static String digitsOf(String text) => text.replaceAll(RegExp('[^0-9]'), '');

  /// E.164 string: `+<dial><digits>`. Empty when no number entered.
  ///
  /// The national number only: a country code already in the text is not
  /// added a second time. The profile screen loaded "+16625550174" into this
  /// field and saved "+1" in front of all eleven digits, one more "1" on
  /// every save; four contractors' estimates carried "+1116625550174".
  static String e164(Country country, String text) {
    final d = nationalDigits(country, text);
    return d.isEmpty ? '' : '+${country.dial}$d';
  }

  /// The digits after the country code, however many times it was typed.
  /// For the US and Canada a number is ten digits and never starts with 1,
  /// so any extra leading ones are the country code again.
  static String nationalDigits(Country country, String text) {
    var d = digitsOf(text);
    if (country.dial == '1') {
      while (d.length > 10 && d.startsWith('1')) {
        d = d.substring(1);
      }
    }
    return d;
  }

  /// A stored number as this field shows it: "(662) 555-0174" for +1.
  static String display(Country country, String? stored) {
    if (stored == null || stored.trim().isEmpty) return '';
    final d = nationalDigits(country, stored);
    if (country.dial == '1' && d.length == 10) {
      return '(${d.substring(0, 3)}) ${d.substring(3, 6)}-${d.substring(6)}';
    }
    return d;
  }

  /// Normalizes a phone stored in any format to E.164 with US/CA defaults:
  /// 10 digits → `+1<digits>`, 11 starting with 1 → `+<digits>`, otherwise
  /// `+<digits>`. Null when there are no digits at all.
  static String? normalizeE164(String? raw) {
    if (raw == null) return null;
    final digits = digitsOf(raw);
    if (digits.isEmpty) return null;
    if (digits.length == 10) return '+1$digits';
    return '+$digits';
  }
}

class _CountrySheet extends StatefulWidget {
  const _CountrySheet({required this.selected});
  final Country selected;

  @override
  State<_CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends State<_CountrySheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final results = Countries.search(_query);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
          left: Sp.s16,
          right: Sp.s16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              autofocus: true,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search country',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Rd.medium),
                ),
              ),
            ),
            const SizedBox(height: Sp.s8),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: results.length,
                itemBuilder: (_, i) {
                  final c = results[i];
                  return ListTile(
                    leading: Text(
                      c.flag,
                      style: const TextStyle(fontSize: 22),
                    ),
                    title: Text(c.name),
                    trailing: Text(c.dialPlus),
                    selected: c.iso == widget.selected.iso,
                    onTap: () => Navigator.of(context).pop(c),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
