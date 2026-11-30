import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/pdf/pdf_theme.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/features/auth/domain/auth_user.dart';
import 'package:hometown_workforce/features/invoices/domain/invoice_draft.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// The from/business block printed at the top of the invoice. Sourced from the
/// signed-in contractor's profile, with a sensible brand fallback.
class InvoiceBusiness {
  const InvoiceBusiness({
    required this.name,
    this.phone,
    this.email,
    this.address,
    this.logoBytes,
  });

  factory InvoiceBusiness.fromUser(AuthUser? u, {Uint8List? logoBytes}) {
    final name = (u?.displayName.isNotEmpty ?? false)
        ? u!.displayName
        : 'Hometown Workforce';
    return InvoiceBusiness(
      name: name,
      phone: u?.phone,
      email: u?.email,
      logoBytes: logoBytes,
    );
  }

  final String name;
  final String? phone;
  final String? email;
  final String? address;
  final Uint8List? logoBytes;
}

/// Renders an invoice to a print-quality A4 PDF: a branded header (logo +
/// business details), bill-to block, an itemized table, the subtotal / discount
/// / tax / total breakdown, notes, and a footer. The bytes can be shared,
/// printed, or saved.
class InvoicePdfService {
  const InvoicePdfService();

  /// Fetch a logo image (e.g. the contractor avatar) for embedding. Returns
  /// null on any failure so PDF generation never blocks on the network.
  static Future<Uint8List?> fetchLogo(String? url) async {
    if (url == null || url.isEmpty) return null;
    try {
      final res = await Dio().get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      final data = res.data;
      if (res.statusCode == 200 && data != null && data.isNotEmpty) {
        return Uint8List.fromList(data);
      }
    } on Object {
      // Ignore — fall back to a monogram badge.
    }
    return null;
  }

  Future<Uint8List> build({
    required AppLocalizations l10n,
    required Invoice invoice,
    required InvoiceBusiness business,
    required Customer? customer,
    String? jobTitle,
    String? scope,
  }) async {
    final doc = pw.Document(
      title: 'Invoice #${invoice.id.toString().padLeft(4, '0')}',
      theme: await pdfTheme(),
    );

    final lines = InvoiceDraft.parseItems(invoice.itemsJson);
    final subtotalCents = lines.fold<double>(0, (s, l) => s + l.totalCents);
    final taxCents =
        (subtotalCents - invoice.discountCents).clamp(0, double.infinity) *
        invoice.taxRate;

    const teal = PdfColor.fromInt(0xFF0E7C6B);
    const ink = PdfColor.fromInt(0xFF1A2330);
    const muted = PdfColor.fromInt(0xFF6B7682);
    const hair = PdfColor.fromInt(0xFFE2E6EA);

    pw.Widget money(double cents, {bool bold = false, PdfColor? color}) =>
        pw.Text(
          Fmt.moneyCents(cents / 100),
          style: pw.TextStyle(
            fontSize: bold ? 12 : 10,
            color: color ?? ink,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        );

    final customerName = customer == null
        ? null
        : [
            customer.firstName,
            customer.lastName,
          ].whereType<String>().where((s) => s.isNotEmpty).join(' ');

    // MultiPage, not Page: a single page drops whatever does not fit, and a
    // long scope with a few lines pushed the total off an invoice without a
    // word. The footer rides on every page.
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        footer: (context) => pw.Column(
          children: [
            pw.SizedBox(height: 8),
            pw.Divider(color: hair, height: 1),
            pw.SizedBox(height: 8),
            pw.Center(
              child: pw.Text(
                l10n.invoicePdfFooterThankYou(business.name),
                style: const pw.TextStyle(fontSize: 8, color: muted),
              ),
            ),
          ],
        ),
        build: (context) => [
          // ---- Header: brand + INVOICE meta ----
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Row(
                children: [
                  _logo(business, teal),
                  pw.SizedBox(width: 12),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        business.name,
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                          color: ink,
                        ),
                      ),
                      if (business.phone != null)
                        pw.Text(
                          Fmt.phone(business.phone!),
                          style: const pw.TextStyle(
                            fontSize: 9,
                            color: muted,
                          ),
                        ),
                      if (business.email != null)
                        pw.Text(
                          business.email!,
                          style: const pw.TextStyle(
                            fontSize: 9,
                            color: muted,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    l10n.invoicePdfTitle,
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                      color: teal,
                      letterSpacing: 2,
                    ),
                  ),
                  pw.Text(
                    '#${invoice.id.toString().padLeft(4, '0')}',
                    style: const pw.TextStyle(fontSize: 12, color: muted),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 24),
          pw.Divider(color: hair, height: 1),
          pw.SizedBox(height: 16),
          // ---- Bill to + dates ----
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              // Only when there is someone to bill; see the estimate.
              if (customerName != null && customerName.isNotEmpty)
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      l10n.invoicePdfBillTo,
                      style: pw.TextStyle(
                        fontSize: 8,
                        color: muted,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      customerName,
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                        color: ink,
                      ),
                    ),
                    if (customer?.phone != null)
                      pw.Text(
                        Fmt.phone(customer!.phone!),
                        style: const pw.TextStyle(
                          fontSize: 9,
                          color: muted,
                        ),
                      ),
                    if (customer?.email != null)
                      pw.Text(
                        customer!.email!,
                        style: const pw.TextStyle(
                          fontSize: 9,
                          color: muted,
                        ),
                      ),
                    if (customer?.address != null)
                      pw.Text(
                        customer!.address!,
                        style: const pw.TextStyle(
                          fontSize: 9,
                          color: muted,
                        ),
                      ),
                  ],
                ),
              if (customerName == null || customerName.isEmpty) pw.SizedBox(),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  _metaRow(
                    l10n.invoicePdfIssued,
                    Fmt.dayMonth(invoice.createdAt),
                    muted,
                    ink,
                  ),
                  if (invoice.dueAt != null)
                    _metaRow(
                      l10n.invoicePdfDue,
                      Fmt.dayMonth(invoice.dueAt!),
                      muted,
                      ink,
                    ),
                  _metaRow(
                    l10n.invoicePdfStatus,
                    invoice.status.name.toUpperCase(),
                    muted,
                    teal,
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 22),
          // ---- Scope of work, as on the estimate ----
          // Jason, 26-sep: contractors want the job turned into a PDF
          // invoice "so it looks like this", holding up the estimate.
          if (jobTitle != null && jobTitle.isNotEmpty) ...[
            pw.Text(
              l10n.estimatePdfScopeOfWork,
              style: pw.TextStyle(
                fontSize: 8,
                color: muted,
                fontWeight: pw.FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              jobTitle,
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: ink,
              ),
            ),
            if (scope != null && scope.isNotEmpty) ...[
              pw.SizedBox(height: 4),
              pw.Text(
                scope,
                style: const pw.TextStyle(fontSize: 10, color: ink),
              ),
            ],
            pw.SizedBox(height: 18),
          ],
          // ---- Items table ----
          _itemsTable(lines, ink, muted, teal, hair, jobTitle, l10n),
          pw.SizedBox(height: 16),
          // ---- Totals ----
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.SizedBox(
                width: 220,
                child: pw.Column(
                  children: [
                    _totalRow(
                      l10n.invoicePdfSubtotal,
                      money(subtotalCents),
                      muted,
                    ),
                    if (invoice.discountCents > 0)
                      _totalRow(
                        l10n.invoicePdfDiscount,
                        money(-invoice.discountCents),
                        muted,
                      ),
                    if (taxCents > 0)
                      _totalRow(l10n.invoicePdfTax, money(taxCents), muted),
                    pw.Divider(color: hair, height: 12),
                    _totalRow(
                      l10n.invoicePdfTotal,
                      money(invoice.totalCents, bold: true, color: teal),
                      ink,
                      bold: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (invoice.notes != null && invoice.notes!.isNotEmpty) ...[
            pw.SizedBox(height: 24),
            pw.Text(
              l10n.invoicePdfNotes,
              style: pw.TextStyle(
                fontSize: 8,
                color: muted,
                fontWeight: pw.FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              invoice.notes!,
              style: const pw.TextStyle(fontSize: 10, color: ink),
            ),
          ],
        ],
      ),
    );

    return doc.save();
  }

  pw.Widget _logo(InvoiceBusiness business, PdfColor teal) {
    if (business.logoBytes != null) {
      return pw.Container(
        width: 48,
        height: 48,
        decoration: pw.BoxDecoration(
          borderRadius: pw.BorderRadius.circular(8),
          image: pw.DecorationImage(
            image: pw.MemoryImage(business.logoBytes!),
          ),
        ),
      );
    }
    // Monogram badge fallback.
    final initial = business.name.isNotEmpty
        ? business.name.substring(0, 1).toUpperCase()
        : 'H';
    return pw.Container(
      width: 48,
      height: 48,
      alignment: pw.Alignment.center,
      decoration: pw.BoxDecoration(
        color: teal,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Text(
        initial,
        style: pw.TextStyle(
          fontSize: 22,
          color: PdfColors.white,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  pw.Widget _metaRow(String label, String value, PdfColor muted, PdfColor v) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 2),
      child: pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Text('$label  ', style: pw.TextStyle(fontSize: 9, color: muted)),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 9,
              color: v,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _itemsTable(
    List<InvoiceLine> lines,
    PdfColor ink,
    PdfColor muted,
    PdfColor teal,
    PdfColor hair,
    String? jobTitle,
    AppLocalizations l10n,
  ) {
    pw.Widget cell(
      String text, {
      pw.TextAlign align = pw.TextAlign.left,
      bool header = false,
      PdfColor? color,
    }) => pw.Text(
      text,
      textAlign: align,
      style: pw.TextStyle(
        fontSize: header ? 8 : 10,
        color: color ?? (header ? muted : ink),
        fontWeight: header ? pw.FontWeight.bold : pw.FontWeight.normal,
        letterSpacing: header ? 1 : 0,
      ),
    );

    final rows = <pw.TableRow>[
      pw.TableRow(
        decoration: pw.BoxDecoration(
          border: pw.Border(bottom: pw.BorderSide(color: hair)),
        ),
        children: [
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 6),
            child: cell(
              l10n.invoicePdfColDescription.toUpperCase(),
              header: true,
            ),
          ),
          cell(
            l10n.invoicePdfColQty.toUpperCase(),
            align: pw.TextAlign.center,
            header: true,
          ),
          cell(
            l10n.invoicePdfColUnit.toUpperCase(),
            align: pw.TextAlign.right,
            header: true,
          ),
          cell(
            l10n.invoicePdfColAmount.toUpperCase(),
            align: pw.TextAlign.right,
            header: true,
          ),
        ],
      ),
    ];

    final effective = lines.isEmpty
        ? [
            InvoiceLine(description: jobTitle ?? l10n.invoiceServiceRendered),
          ]
        : lines;

    for (final l in effective) {
      rows.add(
        pw.TableRow(
          decoration: pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: hair)),
          ),
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 8),
              child: cell(l.description),
            ),
            cell(_qty(l.quantity), align: pw.TextAlign.center),
            cell(
              Fmt.moneyCents(l.unitPriceCents / 100),
              align: pw.TextAlign.right,
            ),
            cell(Fmt.moneyCents(l.totalCents / 100), align: pw.TextAlign.right),
          ],
        ),
      );
    }

    return pw.Table(
      columnWidths: const {
        0: pw.FlexColumnWidth(5),
        1: pw.FlexColumnWidth(),
        2: pw.FlexColumnWidth(2),
        3: pw.FlexColumnWidth(2),
      },
      children: rows,
    );
  }

  pw.Widget _totalRow(
    String label,
    pw.Widget value,
    PdfColor labelColor, {
    bool bold = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: bold ? 12 : 10,
              color: labelColor,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
          value,
        ],
      ),
    );
  }

  static String _qty(double q) =>
      q == q.roundToDouble() ? q.toInt().toString() : q.toString();
}
