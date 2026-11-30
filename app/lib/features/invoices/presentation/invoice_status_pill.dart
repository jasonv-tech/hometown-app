import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/status_pill.dart';

/// Renders an [InvoiceStatus] as a localized, color-toned [StatusPill].
class InvoiceStatusPill extends StatelessWidget {
  const InvoiceStatusPill(this.status, {super.key});

  final InvoiceStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, tone) = switch (status) {
      InvoiceStatus.draft => (l10n.invoiceStatusDraft, PillTone.neutral),
      InvoiceStatus.sent => (l10n.invoiceStatusSent, PillTone.accent),
      InvoiceStatus.paid => (l10n.invoiceStatusPaid, PillTone.success),
      InvoiceStatus.overdue => (l10n.invoiceStatusOverdue, PillTone.danger),
    };
    return StatusPill(label, tone: tone);
  }
}
