import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/theme/app_colors.dart';
import 'package:hometown_workforce/core/theme/app_theme.dart';
import 'package:hometown_workforce/core/theme/portal_theme.dart';
import 'package:hometown_workforce/features/messenger/presentation/widgets/messenger_job_card.dart';
import 'package:intl/intl.dart';

/// Jason's ask: every conversation reads as an organized card, and the status
/// is obvious at a glance — grey while a job has no time set, green once it's a
/// real appointment, with price/date blank until they're known.
void main() {
  setUpAll(() => Intl.defaultLocale = 'en_US');

  Job job({
    JobStatus status = JobStatus.pending,
    DateTime? scheduledAt,
    double? priceMin,
    double? priceMax,
  }) => Job(
    id: 0,
    ownerUserId: 'u1',
    status: status,
    serviceTitle: 'Blinds Installation',
    scheduledAt: scheduledAt,
    priceMin: priceMin,
    priceMax: priceMax,
    materialsMarkupPct: 0.15,
    createdAt: DateTime(2026, 7, 15),
    updatedAt: DateTime(2026, 7, 15),
  );

  Future<void> pump(WidgetTester tester, Job j) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(PortalTheme.contractor),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: MessengerJobCard(
          customerName: 'Krystof Novak',
          job: j,
          preview: 'Got the measurements',
          time: '2m',
          unread: false,
          lastMessageMine: false,
          onTap: () {},
        ),
      ),
    ),
  );

  Color cardColor(WidgetTester tester) {
    final material = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(MessengerJobCard),
            matching: find.byType(Material),
          )
          .first,
    );
    return material.color!;
  }

  testWidgets('a lead with no time reads as Pending with blank price and date', (
    tester,
  ) async {
    await pump(tester, job());

    expect(find.text('Krystof Novak'), findsOneWidget);
    expect(find.text('Blinds Installation'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    // Price, Travel Time and Start Time all stay put with a dash instead of
    // disappearing (no address here, so travel time is a dash too).
    expect(find.text('—'), findsNWidgets(3));
  });

  testWidgets('a lead card stays grey', (tester) async {
    await pump(tester, job());

    final base = AppTheme.light(
      PortalTheme.contractor,
    ).colorScheme.surfaceContainerHigh;
    expect(cardColor(tester), base);
  });

  testWidgets('a job with a time turns green and shows its price', (
    tester,
  ) async {
    await pump(
      tester,
      job(
        status: JobStatus.scheduled,
        scheduledAt: DateTime(2026, 7, 17, 9),
        priceMin: 280,
        priceMax: 336,
      ),
    );

    final base = AppTheme.light(
      PortalTheme.contractor,
    ).colorScheme.surfaceContainerHigh;
    expect(
      cardColor(tester),
      Color.alphaBlend(AppColors.success.withValues(alpha: 0.10), base),
      reason: 'a booked job is tinted green',
    );
    expect(find.text('Scheduled'), findsOneWidget);
    // Price and time are filled; only Travel Time dashes (this job has no
    // address in the test), so exactly one dash remains.
    expect(find.text('—'), findsOneWidget);
  });

  testWidgets('a cancelled job keeps the neutral card even with a time', (
    tester,
  ) async {
    await pump(
      tester,
      job(status: JobStatus.cancelled, scheduledAt: DateTime(2026, 7, 17, 9)),
    );

    final base = AppTheme.light(
      PortalTheme.contractor,
    ).colorScheme.surfaceContainerHigh;
    expect(cardColor(tester), base);
  });
}
