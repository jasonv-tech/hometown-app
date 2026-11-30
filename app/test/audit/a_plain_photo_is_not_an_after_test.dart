import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/features/social/presentation/widgets/feed_post_card.dart';

/// Every photo in the feed wore an "After" badge, the before ones included.
///
/// Jason, 31 Aug: "All images for the social networks before and after images
/// have an 'After' tag in the top corner. Even the before images which is
/// confusing."
///
/// The badge read `isBefore = i < before.length`, and for 92 of the 94 photos
/// posted `before` is empty: they were uploaded without a before/after split,
/// so the repository drops them into `after` — deliberately, so a plain post
/// still shows its photos at all. Two different meanings in one list, and the
/// badge could not tell them apart, so it called everything After.
///
/// A post with both halves keeps its labels. A post with neither gets none,
/// because nobody said which half any of it is.
void main() {
  Widget host(Widget child) => MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );

  testWidgets('a plain post carries no phase label', (tester) async {
    await tester.pumpWidget(
      host(
        const FeedPhotoCarousel(
          before: <String>[],
          after: ['https://example.test/a.jpg', 'https://example.test/b.jpg'],
        ),
      ),
    );
    await tester.pump();

    expect(
      find.text('After'),
      findsNothing,
      reason: 'an untyped photo was called After',
    );
    expect(find.text('Before'), findsNothing);
  });

  testWidgets('a real before/after keeps its labels', (tester) async {
    await tester.pumpWidget(
      host(
        const FeedPhotoCarousel(
          before: ['https://example.test/before.jpg'],
          after: ['https://example.test/after.jpg'],
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Before'), findsOneWidget);
  });
}
