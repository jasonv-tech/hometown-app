import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';

/// The feed screen said "Your neighborhood feed" and it never was one.
///
/// Every post goes to everyone in the country, newest first, with no location
/// filter anywhere in the query — `discover()` runs at national scope and the
/// app asks for exactly that tab. The owner read the title, assumed the feed
/// was local, and wrote asking for it to be made national: "each before and
/// after post needs to be visible to everyone in the country... a person on the
/// other side of the country could order any service they see from a local
/// contractor."
///
/// It already worked that way. The only thing saying otherwise was the label,
/// which is the kind of bug that costs a round of email instead of a crash.
void main() {
  group('the feed title', () {
    for (final locale in const [Locale('en'), Locale('es')]) {
      test('promises nothing local in ${locale.languageCode}', () async {
        final l10n = await AppLocalizations.delegate.load(locale);

        for (final word in const ['neighborhood', 'zona', 'local', 'cerca']) {
          expect(
            l10n.feedTitle.toLowerCase(),
            isNot(contains(word)),
            reason: 'the feed is national; the title says otherwise',
          );
        }

        expect(l10n.feedTitle, isNotEmpty);
      });

      test(
        'is separate from the empty state in ${locale.languageCode}',
        () async {
          final l10n = await AppLocalizations.delegate.load(locale);

          // They shared one string, so the screen was permanently titled with a
          // sentence written for an empty list.
          expect(l10n.feedTitle, isNot(equals(l10n.feedEmptyTitle)));
        },
      );
    }

    test('the empty state does not promise local work either', () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));

      expect(l10n.feedEmptyBody.toLowerCase(), isNot(contains('local pros')));
    });
  });
}
