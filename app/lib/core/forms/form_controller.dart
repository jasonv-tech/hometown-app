import 'package:flutter/widgets.dart';

/// A single validation rule: returns an error string when invalid, or null.
typedef Validator = String? Function(String value);

/// Real-time validation state for one field. Holds the live value, whether the
/// user has touched it (so we don't shout errors before they've typed), and the
/// current error. Notifies listeners so the field + the form's submit button
/// rebuild as the user types.
class FieldState extends ChangeNotifier {
  FieldState({
    List<Validator> validators = const [],
    this.required = false,
    String initial = '',
  })  : validators = List<Validator>.of(validators), // always mutable
        _value = initial;

  /// Always a growable, mutable copy — callers may add/clear validators after
  /// construction (e.g. once locale-dependent messages are known) without
  /// risking "Cannot clear an unmodifiable list".
  final List<Validator> validators;
  final bool required;

  String _value;
  bool _touched = false;

  String get value => _value;
  bool get touched => _touched;

  /// Message shown when a required field is empty; the form sets this from the
  /// active locale.
  String requiredMessage = 'Required';

  /// The error to *display*: only after the field is touched, so a pristine
  /// form isn't covered in red.
  String? get visibleError => _touched ? _error : null;

  /// The raw error regardless of touch — used to compute form validity.
  String? get _error {
    final v = _value.trim();
    if (required && v.isEmpty) return requiredMessage;
    for (final validate in validators) {
      final e = validate(_value);
      if (e != null) return e;
    }
    return null;
  }

  bool get isValid => _error == null;

  void setValue(String v) {
    if (_value == v) return;
    _value = v;
    notifyListeners();
  }

  void touch() {
    if (_touched) return;
    _touched = true;
    notifyListeners();
  }

  /// Force-reveal the error (e.g. on a failed submit attempt).
  void revealError() => touch();
}

/// Coordinates a set of [FieldState]s so a form knows, in real time, whether it
/// is submittable — and blocks the submit button until every field is valid.
/// Drop one of these in a StatefulWidget, register fields, and gate the submit
/// button on [isValid] (wrap the button in a [ListenableBuilder] over this
/// controller so it re-evaluates as the user types).
class FormController extends ChangeNotifier {
  final Map<String, FieldState> _fields = {};

  /// Register (or fetch) a field by key.
  FieldState field(
    String key, {
    List<Validator> validators = const [],
    bool required = false,
    String initial = '',
  }) {
    final existing = _fields[key];
    if (existing != null) return existing;
    final f = FieldState(
      validators: validators,
      required: required,
      initial: initial,
    )..addListener(notifyListeners);
    _fields[key] = f;
    return f;
  }

  /// True only when every registered field is valid — the submit-button gate.
  bool get isValid => _fields.values.every((f) => f.isValid);

  /// Reveal all errors at once (call when the user taps a disabled-looking
  /// submit, or before an attempted submit, so they see what's wrong).
  void revealAll() {
    for (final f in _fields.values) {
      f.revealError();
    }
  }

  @override
  void dispose() {
    for (final f in _fields.values) {
      f
        ..removeListener(notifyListeners)
        ..dispose();
    }
    super.dispose();
  }
}

/// Common reusable validators. Locale-aware variants live alongside the fields
/// that use them; these are the format-level checks.
abstract final class Validators {
  static final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static Validator email(String message) =>
      (v) => v.trim().isEmpty || _emailRe.hasMatch(v.trim()) ? null : message;

  static Validator minLength(int n, String message) =>
      (v) => v.trim().length >= n ? null : message;

  /// At least [n] digits — for phone numbers (after stripping non-digits).
  static Validator minDigits(int n, String message) => (v) {
    final digits = v.replaceAll(RegExp('[^0-9]'), '');
    return digits.isEmpty || digits.length >= n ? null : message;
  };

  static Validator positiveMoney(String message) => (v) {
    if (v.trim().isEmpty) return null;
    final n = double.tryParse(v.replaceAll(RegExp('[^0-9.]'), ''));
    return (n != null && n > 0) ? null : message;
  };
}
