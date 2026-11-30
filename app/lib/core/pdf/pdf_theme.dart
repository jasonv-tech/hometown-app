import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/widgets.dart' as pw;

/// The typeface every PDF a customer receives is set in: the app's own Geist.
///
/// The pdf package's built-in Helvetica has no Unicode. An em dash, the curly
/// apostrophe the estimator writes into a scope ("customer’s"), or a bullet
/// came out as a crossed box: the estimate Jason forwarded on 26-sep read
/// "PREPARED FOR ☒". Geist has every character the app writes, Spanish
/// included.
Future<pw.ThemeData> pdfTheme() => _theme ??= _load();

Future<pw.ThemeData>? _theme;

Future<pw.ThemeData> _load() async {
  final base = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Geist-Regular.ttf'),
  );
  final bold = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Geist-Bold.ttf'),
  );
  return pw.ThemeData.withFont(base: base, bold: bold);
}
