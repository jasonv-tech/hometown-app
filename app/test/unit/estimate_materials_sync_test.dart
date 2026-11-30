import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/sync/outbox_bodies.dart';
import 'package:hometown_workforce/features/jobs/data/job_text_parser_repository.dart';

void main() {
  group('OutboxBodies.estimate', () {
    test('carries the full material line-items to the wire body', () {
      // Regression: materials were dropped on sync, so a reopened estimate
      // lost its itemized list. The body must include them now.
      final materials = [
        {
          'name': '2x4 Lumber',
          'quantity': 10,
          'unit': 'ft',
          'unit_price': 3.5,
          'store': 'homedepot',
          'price_source': 'live',
        },
      ];
      final body = OutboxBodies.estimate({
        'client_id': 'abc',
        'status': 'draft',
        'service_title': 'Fence repair',
        'labor_total': 120.0,
        'materials_total': 35.0,
        'markup_pct': 0.15,
        'materials': materials,
        'updated_at_ms': 1,
      });

      expect(body['materials'], isNotNull);
      expect(body['materials'], hasLength(1));
      expect((body['materials'] as List).first, containsPair('name', '2x4 Lumber'));
      // Totals still travel too.
      expect(body['materials_total'], 35.0);
    });

    test('tolerates a null materials list', () {
      final body = OutboxBodies.estimate({
        'client_id': 'abc',
        'status': 'draft',
        'service_title': 'X',
        'updated_at_ms': 1,
      });
      expect(body.containsKey('materials'), isTrue);
      expect(body['materials'], isNull);
    });
  });

  group('ParsedJob.fromJson', () {
    test('maps the backend parse-text response into typed fields', () {
      final p = ParsedJob.fromJson({
        'service_title': 'Roof repair',
        'service_description': 'Patch a leak over the kitchen',
        'address': '1295 Warwick',
        'contact_name': 'John',
        'contact_phone': '555-1234',
        'scheduled_at_iso': '2026-06-19T12:00:00',
        'confidence': 0.9,
      });

      expect(p.serviceTitle, 'Roof repair');
      expect(p.address, '1295 Warwick');
      expect(p.contactName, 'John');
      expect(p.contactPhone, '555-1234');
      expect(p.scheduledAt, DateTime.parse('2026-06-19T12:00:00'));
      expect(p.confidence, 0.9);
      expect(p.hasContent, isTrue);
    });

    test('blank / missing fields become null and hasContent is false', () {
      final p = ParsedJob.fromJson({
        'service_title': '   ',
        'scheduled_at_iso': 'not-a-date',
      });
      expect(p.serviceTitle, isNull);
      expect(p.scheduledAt, isNull);
      expect(p.hasContent, isFalse);
    });
  });
}
