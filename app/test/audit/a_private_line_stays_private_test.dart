import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/sync/outbox_bodies.dart';

/// A line meant for the assistant must not become a text to the customer.
///
/// Jason, 2 September: "a way I could communicate with the AI so the customer
/// couldn't see... like my personal secretary having a private conversation."
///
/// The app half of that has one dangerous seam. A message that fails to send
/// is queued in the outbox and replayed on reconnect, and the outbox rebuilds
/// the request body from a stored payload rather than resending the original.
/// A field left out there is silently dropped — so a private instruction typed
/// on bad signal would arrive minutes later as a text to the customer, which is
/// the one outcome this feature exists to prevent.
void main() {
  group('the queued body', () {
    test('carries the private flag', () {
      final body = OutboxBodies.message({
        'content': 'Book it for today so I can pass it to Kyle',
        'language': 'en',
        'internal': true,
      });

      expect(
        body['internal'],
        isTrue,
        reason:
            'a private line queued on bad signal would be texted to the '
            'customer on reconnect',
      );
      expect(body['message'], 'Book it for today so I can pass it to Kyle');
    });

    test('an ordinary message does not claim to be private', () {
      final body = OutboxBodies.message({
        'content': 'On my way',
        'language': 'en',
      });

      expect(
        body.containsKey('internal'),
        isFalse,
        reason: 'a normal reply marked private would never reach the customer',
      );
    });

    test('a false flag is not sent either', () {
      final body = OutboxBodies.message({
        'content': 'On my way',
        'internal': false,
      });

      expect(body.containsKey('internal'), isFalse);
    });

    test('the language still rides along', () {
      final body = OutboxBodies.message({
        'content': 'Book it',
        'language': 'es',
        'internal': true,
      });

      expect(body['language'], 'es');
      expect(body['internal'], isTrue);
    });
  });
}
