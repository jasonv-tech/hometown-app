import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'receipt_ocr_service.g.dart';

/// One line item read off a receipt.
class ReceiptItem {
  const ReceiptItem({
    required this.name,
    this.quantity = 1,
    this.unitPriceCents,
    this.totalCents,
  });

  factory ReceiptItem.fromJson(Map<String, dynamic> j) => ReceiptItem(
        name: (j['name'] as String?) ?? '',
        quantity: (j['quantity'] as num?)?.toDouble() ?? 1,
        unitPriceCents: (j['unit_price_cents'] as num?)?.toDouble(),
        totalCents: (j['total_cents'] as num?)?.toDouble(),
      );

  final String name;
  final double quantity;
  final double? unitPriceCents;
  final double? totalCents;

  Map<String, dynamic> toJson() => {
        'name': name,
        'quantity': quantity,
        'unit_price_cents': unitPriceCents,
        'total_cents': totalCents,
      };
}

/// The parsed fields pulled off a receipt photo. With AI structuring it also
/// carries the itemized lines, subtotal/tax, and a suggested expense category.
class ReceiptParse {
  const ReceiptParse({
    this.vendor,
    this.totalCents,
    this.subtotalCents,
    this.taxCents,
    this.category,
    this.items = const [],
    this.rawText = '',
  });

  final String? vendor;
  final double? totalCents;
  final double? subtotalCents;
  final double? taxCents;
  final String? category;
  final List<ReceiptItem> items;
  final String rawText;

  bool get isEmpty => vendor == null && totalCents == null && items.isEmpty;
}

/// Reads a receipt photo in two stages:
///  1. On-device OCR (Google ML Kit) extracts the raw text — fully offline.
///  2. The text is sent to the backend, which uses the app's LLM to structure
///     it into vendor / total / tax / category / line items. The photo never
///     leaves the device. If the AI step is unavailable (offline / error), a
///     local heuristic still fills vendor + total.
class ReceiptOcrService {
  ReceiptOcrService(this._client);

  final ApiClient _client;

  static final _money = RegExp(r'(\d{1,3}(?:[.,]\d{3})*(?:\.\d{2}))');

  Future<ReceiptParse> scan(String imagePath) async {
    String text;
    // A fresh recognizer per scan — reusing one across calls can wedge the
    // native pipeline on some devices (the call never returns). The hard
    // timeout guarantees we never hang the form even if OCR stalls.
    final recognizer = TextRecognizer();
    try {
      final input = InputImage.fromFilePath(imagePath);
      final result = await recognizer
          .processImage(input)
          .timeout(const Duration(seconds: 15));
      text = result.text;
    } on Object catch (e, st) {
      Log.e('receipt OCR failed', error: e, stackTrace: st);
      return const ReceiptParse();
    } finally {
      await recognizer.close();
    }
    if (text.trim().isEmpty) return const ReceiptParse();

    // Stage 2: AI structuring (vendor/total/items/category) from the text.
    final ai = await _structure(text);
    if (ai != null && !ai.isEmpty) return ai;

    // Fallback: local heuristic so the form still pre-fills when AI is down.
    return ReceiptParse(
      vendor: _vendor(text),
      totalCents: _total(text),
      rawText: text,
    );
  }

  Future<ReceiptParse?> _structure(String text) async {
    try {
      final res = await _client.dio.post<dynamic>(
        ApiEndpoints.receiptParse,
        data: {'text': text},
        options: Options(
          receiveTimeout: const Duration(seconds: 20),
          sendTimeout: const Duration(seconds: 20),
        ),
      );
      final body = res.data is String ? jsonDecode(res.data as String) : res.data;
      final data = ((body as Map?)?['data'] as Map?)?.cast<String, dynamic>();
      if (data == null) return null;
      return ReceiptParse(
        vendor: data['vendor'] as String?,
        totalCents: (data['total_cents'] as num?)?.toDouble(),
        subtotalCents: (data['subtotal_cents'] as num?)?.toDouble(),
        taxCents: (data['tax_cents'] as num?)?.toDouble(),
        category: data['category'] as String?,
        items: [
          for (final it in (data['items'] as List? ?? const []))
            if (it is Map<String, dynamic>) ReceiptItem.fromJson(it),
        ],
        rawText: text,
      );
    } on Object catch (e) {
      Log.w('receipt AI parse unavailable: $e');
      return null;
    }
  }

  String? _vendor(String text) {
    for (final line in text.split('\n')) {
      final t = line.trim();
      if (t.length >= 3 && !_money.hasMatch(t) && !t.contains(RegExp(r'^\d'))) {
        return t;
      }
    }
    return null;
  }

  double? _total(String text) {
    double? best;
    for (final line in text.split('\n')) {
      final lower = line.toLowerCase();
      for (final m in _money.allMatches(line)) {
        final value = double.tryParse(m.group(1)!.replaceAll(',', ''));
        if (value == null) continue;
        if (lower.contains('total') && !lower.contains('subtotal')) {
          return value * 100;
        }
        if (best == null || value > best) best = value;
      }
    }
    return best == null ? null : best * 100;
  }
}

@riverpod
ReceiptOcrService receiptOcrService(Ref ref) =>
    ReceiptOcrService(ref.watch(apiClientProvider));
