import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/features/messenger/domain/chat_action.dart';

void main() {
  group('ChatAction.parse', () {
    test('null / empty / non-json → none', () {
      expect(ChatAction.parse(null).kind, ChatActionKind.none);
      expect(ChatAction.parse('').kind, ChatActionKind.none);
      expect(ChatAction.parse('not json').kind, ChatActionKind.none);
      expect(ChatAction.parse('[1,2,3]').kind, ChatActionKind.none);
    });

    test('appointment_confirmed boolean flag', () {
      final a = ChatAction.parse(
        jsonEncode({'appointment_confirmed': true, 'appointment_id': 42}),
      );
      expect(a.kind, ChatActionKind.appointmentConfirmed);
      expect(a.appointmentId, '42');
    });

    test('explicit type discriminator wins', () {
      expect(
        ChatAction.parse(jsonEncode({'type': 'quote_ready'})).kind,
        ChatActionKind.quoteReady,
      );
      expect(
        ChatAction.parse(jsonEncode({'action': 'request_photos'})).kind,
        ChatActionKind.photoRequest,
      );
    });

    test('inferred from keys when no type', () {
      expect(
        ChatAction.parse(jsonEncode({'payment_url': 'https://x'})).kind,
        ChatActionKind.paymentRequest,
      );
      expect(
        ChatAction.parse(jsonEncode({'estimate_id': 7})).kind,
        ChatActionKind.quoteReady,
      );
    });

    test('proposed time parses to DateTime', () {
      final a = ChatAction.parse(
        jsonEncode({'type': 'propose_time', 'proposed_time': '2026-07-01T15:00:00'}),
      );
      expect(a.kind, ChatActionKind.appointmentProposed);
      expect(a.proposedTime, DateTime(2026, 7, 1, 15));
    });

    test('unknown payload → none (never throws)', () {
      expect(
        ChatAction.parse(jsonEncode({'foo': 'bar', 'baz': 1})).kind,
        ChatActionKind.none,
      );
    });
  });
}
