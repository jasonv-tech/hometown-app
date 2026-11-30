import 'package:hometown_workforce/core/db/database.dart';

/// The number an invoice is known by on its page and in the job's list.
String invoiceNumber(Invoice invoice) =>
    '#${invoice.id.toString().padLeft(4, '0')}';
