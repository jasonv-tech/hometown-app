import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';

/// What the app tells someone when a request fails.
///
/// A rate-limit must not read as a connection problem — that sent contractors
/// chasing their wifi when the auth throttle just needed a moment.
///
/// Neither must a server fault. Jason sent a photo of the sign-in screen
/// showing "Connection problem. Please try again." on a phone with full
/// signal: the server was returning 500 from a broken Google sign-up, and
/// every status that is not 401/403/409/422 falls into NetworkFailure, which
/// was translated as a connectivity problem. The app blamed his phone for our
/// bug, and the wrong copy pointed the diagnosis away from the real cause.
///
/// Error copy is not decoration — it is the first evidence anyone gets.
Future<AppLocalizations> _en() =>
    AppLocalizations.delegate.load(const Locale('en'));

Future<AppLocalizations> _es() =>
    AppLocalizations.delegate.load(const Locale('es'));

void main() {
  test(
    'a 429 reads as "too many attempts", not a connection problem',
    () async {
      final l10n = await _en();
      const rateLimited = Failure.network(
        message: 'Too Many Attempts',
        statusCode: 429,
      );

      expect(rateLimited.localized(l10n), l10n.errorTooManyRequests);
      expect(rateLimited.localized(l10n), isNot(l10n.errorNetwork));
    },
  );

  test('a 403 stays a forbidden message', () async {
    final l10n = await _en();
    const forbidden = Failure.forbidden(message: 'subscription_required');
    expect(forbidden.localized(l10n), l10n.errorForbidden);
  });

  group('a server fault is never blamed on the connection', () {
    for (final status in [500, 502, 503, 504]) {
      test('$status says the problem is ours', () async {
        final l10n = await _en();
        final copy = Failure.network(
          message: 'Google authentication failed',
          statusCode: status,
        ).localized(l10n);

        expect(copy, l10n.errorServer);
        expect(
          copy,
          isNot(l10n.errorNetwork),
          reason: "a $status is our fault, not the user's signal",
        );
      });
    }

    test('it reads correctly in Spanish too', () async {
      final l10n = await _es();
      expect(
        const Failure.network(message: 'x', statusCode: 500).localized(l10n),
        l10n.errorServer,
      );
    });
  });

  group('everything else keeps the copy it had', () {
    test(
      'a genuinely unreachable server is still a connection problem',
      () async {
        // No status code at all: nothing answered.
        final l10n = await _en();
        expect(
          const Failure.network(message: 'x').localized(l10n),
          l10n.errorNetwork,
        );
      },
    );

    test('being offline is its own message', () async {
      final l10n = await _en();
      expect(const Failure.offline().localized(l10n), l10n.errorOffline);
    });

    test(
      'a 4xx we do not special-case stays generic, not a server fault',
      () async {
        // 400/404 are the caller's problem, not an outage. They must not start
        // claiming our servers are broken.
        final l10n = await _en();
        for (final status in [400, 404, 418, 499]) {
          expect(
            Failure.network(message: 'x', statusCode: status).localized(l10n),
            l10n.errorNetwork,
            reason: 'status $status',
          );
        }
      },
    );

    test('the codes with their own failure type are untouched', () async {
      final l10n = await _en();
      expect(
        const Failure.unauthorized(message: 'x').localized(l10n),
        l10n.errorUnauthorized,
      );
      expect(
        const Failure.conflict(message: 'x').localized(l10n),
        l10n.errorConflict,
      );
    });
  });

  test('the two messages are actually different sentences', () async {
    // Guards against a future translation quietly collapsing them back into
    // one string, which would undo all of the above without failing anything
    // else.
    final en = await _en();
    final es = await _es();
    expect(en.errorServer, isNot(en.errorNetwork));
    expect(es.errorServer, isNot(es.errorNetwork));
  });
}
