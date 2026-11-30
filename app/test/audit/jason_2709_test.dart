import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/forms/fields/app_phone_field.dart';
import 'package:hometown_workforce/core/forms/fields/country_codes.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations_en.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/features/invoices/data/invoice_pdf_service.dart';
import 'package:hometown_workforce/features/social/data/social_repository.dart';

/// Jason, 26-27 sep: a blank invoice, an estimate PDF reading "PREPARED FOR ☒"
/// under a phone with extra ones, and posts that stayed on his phone only.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'a long invoice runs onto a second page instead of losing its total',
    () async {
      final now = DateTime(2026, 9, 28);
      final invoice = Invoice(
        id: 7,
        ownerUserId: 'user_4',
        status: InvoiceStatus.draft,
        totalCents: 31100,
        createdAt: now,
        updatedAt: now,
        itemsJson: jsonEncode([
          for (var i = 0; i < 12; i++)
            {
              'description': 'Line $i',
              'quantity': 1,
              'unit_price_cents': 1000,
              'kind': 'service',
            },
        ]),
        taxRate: 0,
        discountCents: 0,
        notes: List.filled(
          120,
          'Pay by check or card within 14 days of the work.',
        ).join(' '),
      );

      final bytes = await const InvoicePdfService().build(
        l10n: AppLocalizationsEn(),
        invoice: invoice,
        business: const InvoiceBusiness(
          name: 'Hometown Workforce',
          phone: '+112285550100',
        ),
        customer: null,
        jobTitle: 'Ceiling fan and light installation',
        scope: List.filled(
          40,
          'Install two customer-supplied ceiling fans.',
        ).join(' '),
      );

      final pages = RegExp(
        r'/Type\s*/Page\b',
      ).allMatches(latin1.decode(bytes)).length;
      expect(pages, greaterThanOrEqualTo(2));
    },
  );

  test('a phone saved on the profile does not gain a 1 each time', () {
    const us = Countries.us;
    expect(
      PhoneValue.e164(us, PhoneValue.display(us, '+16625550174')),
      '+16625550174',
    );
    expect(
      PhoneValue.e164(us, PhoneValue.display(us, '+11116625550174')),
      '+16625550174',
    );
    expect(PhoneValue.display(us, '+112285550100'), '(228) 555-0100');
    expect(Fmt.phone('+11116625550174'), '(662) 555-0174');
  });

  test('a post the server has not numbered is only on this phone', () {
    expect(
      SocialRepository.isUnsent('7ef5c079-378a-4e8e-b393-7029ed1836cc'),
      isTrue,
    );
    expect(SocialRepository.isUnsent('local_abc'), isTrue);
    expect(SocialRepository.isUnsent('52'), isFalse);
  });
}
