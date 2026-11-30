import 'dart:typed_data';

import 'package:hometown_workforce/features/estimates/data/estimate_price.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/pdf/pdf_theme.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/features/invoices/data/invoice_pdf_service.dart'
    show InvoiceBusiness;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Renders an estimate to a print-quality A4 PDF for the CLIENT: a branded
/// header (logo + contractor details), a prepared-for block, the service
/// description, and a single combined price block — Materials & supplies,
/// Labor, and Total — with the markup already folded in. It deliberately NEVER
/// lists individual material prices: the client cares only that the total is
/// fair (the contractor keeps the itemized list in-app). Bytes can be shared,
/// printed, or saved. Reuses [InvoiceBusiness] so the from-block matches the
/// invoice PDF exactly.
class EstimatePdfService {
  const EstimatePdfService();

  Future<Uint8List> build({
    required AppLocalizations l10n,
    required Estimate estimate,
    required InvoiceBusiness business,
    required Customer? customer,
  }) async {
    final doc = pw.Document(
      title: 'Estimate #${estimate.id.toString().padLeft(4, '0')}',
      theme: await pdfTheme(),
    );

    const teal = PdfColor.fromInt(0xFF0E7C6B);
    const ink = PdfColor.fromInt(0xFF1A2330);
    const muted = PdfColor.fromInt(0xFF6B7682);
    const hair = PdfColor.fromInt(0xFFE2E6EA);

    // The markup (15%) applies to MATERIALS only — same rule as the in-app
    // cost breakdown (CostBreakdownCard: markup = materialsTotal * markupPct).
    // Fold that markup into the materials line so the client sees one fair
    // number per line and a total that matches the app, never per-item prices.
    final materialsShown = estimate.materialsTotal * (1 + estimate.markupPct);
    final laborShown = estimate.laborTotal;
    final total = EstimateMath.total(
      labor: laborShown,
      materials: estimate.materialsTotal,
      markupPct: estimate.markupPct,
    );

    pw.Widget money(double value, {bool bold = false, PdfColor? color}) =>
        pw.Text(
          Fmt.moneyCents(value),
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
                l10n.estimatePdfFooterPreparedBy(business.name),
                style: const pw.TextStyle(fontSize: 8, color: muted),
              ),
            ),
          ],
        ),
        build: (context) => [
          // ---- Header: brand + ESTIMATE meta ----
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
                    l10n.estimatePdfTitle,
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                      color: teal,
                      letterSpacing: 2,
                    ),
                  ),
                  pw.Text(
                    '#${estimate.id.toString().padLeft(4, '0')}',
                    style: const pw.TextStyle(fontSize: 12, color: muted),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 24),
          pw.Divider(color: hair, height: 1),
          pw.SizedBox(height: 16),
          // ---- Prepared for + date ----
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              // Only when there is someone to name. With no customer
              // linked it printed a placeholder dash, which Helvetica
              // could not draw: "PREPARED FOR ☒".
              if (customerName != null && customerName.isNotEmpty)
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      l10n.estimatePdfPreparedFor,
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
                    l10n.estimatePdfIssued,
                    Fmt.dayMonth(estimate.createdAt),
                    muted,
                    ink,
                  ),
                  _metaRow(
                    l10n.estimatePdfStatus,
                    _statusLabel(l10n, estimate.status).toUpperCase(),
                    muted,
                    teal,
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 22),
          // ---- Scope of work ----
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
            estimate.serviceTitle,
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: ink,
            ),
          ),
          if (estimate.serviceDescription != null &&
              estimate.serviceDescription!.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(
              estimate.serviceDescription!,
              style: const pw.TextStyle(fontSize: 10, color: ink),
            ),
          ],
          pw.SizedBox(height: 22),
          pw.Divider(color: hair, height: 1),
          pw.SizedBox(height: 12),
          // ---- Combined price block (NO per-material prices) ----
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.SizedBox(
                width: 240,
                child: pw.Column(
                  children: [
                    _totalRow(
                      l10n.estimatePdfMaterials,
                      money(materialsShown),
                      muted,
                    ),
                    _totalRow(
                      l10n.estimatePdfLabor,
                      money(laborShown),
                      muted,
                    ),
                    pw.Divider(color: hair, height: 12),
                    _totalRow(
                      l10n.estimatePdfEstimatedTotal,
                      money(total, bold: true, color: teal),
                      ink,
                      bold: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            l10n.estimatePdfDisclaimer,
            style: const pw.TextStyle(fontSize: 8, color: muted),
          ),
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
          image: pw.DecorationImage(image: pw.MemoryImage(business.logoBytes!)),
        ),
      );
    }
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

  /// Localized status label so the PDF never prints the raw enum name.
  String _statusLabel(AppLocalizations l10n, EstimateStatus s) => switch (s) {
    EstimateStatus.draft => l10n.estimateStatusDraft,
    EstimateStatus.sent => l10n.estimateStatusSent,
    EstimateStatus.accepted => l10n.estimateStatusAccepted,
    EstimateStatus.expired => l10n.estimateStatusExpired,
  };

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
}
