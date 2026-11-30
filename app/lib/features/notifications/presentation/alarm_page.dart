import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/features/customers/data/customers_repository.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';
import 'package:hometown_workforce/features/messenger/presentation/new_sms_sheet.dart';
import 'package:hometown_workforce/features/notifications/data/notification_service.dart';

/// Full-screen pre-job alarm (S-17). Dismissed via its own actions only.
class AlarmPage extends ConsumerWidget {
  const AlarmPage({required this.id, super.key});
  final String id;

  void _dismiss(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.dash.path);
    }
  }

  Future<void> _onMyWay(
    BuildContext context,
    Job? job,
    Customer? customer,
  ) async {
    if (job == null) {
      _dismiss(context);
      return;
    }
    final apptId = job.appointmentRemoteId;
    if (apptId != null && apptId.isNotEmpty) {
      _dismiss(context);
      unawaited(context.push('/track/$apptId?role=pro'));
      return;
    }
    final phone = customer?.phone;
    if (customer != null && phone != null && phone.isNotEmpty) {
      final l10n = context.l10n;
      await NewSmsSheet.show(
        context,
        customer: customer,
        message: l10n.jobOnMyWayMessage(customer.firstName),
      );
      if (context.mounted) _dismiss(context);
      return;
    }
    _dismiss(context);
    unawaited(context.push('/job/${job.id}'));
  }

  void _snooze(BuildContext context, WidgetRef ref, Job? job) {
    if (job != null) {
      unawaited(
        ref.read(notificationServiceProvider).scheduleJobReminder(
              jobId: job.id,
              scheduledAt: DateTime.now().add(const Duration(minutes: 10)),
              title: job.serviceTitle,
              address: job.address,
              lead: Duration.zero,
            ),
      );
    }
    _dismiss(context);
  }

  void _open(BuildContext context, Job? job) {
    _dismiss(context);
    if (job != null) {
      unawaited(context.push('/job/${job.id}'));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final jobId = int.tryParse(id);
    final jobAsync = jobId == null
        ? const AsyncValue<Job?>.data(null)
        : ref.watch(jobByIdProvider(jobId));
    // Never auto-dismiss to home when the job is null. A full-screen alarm
    // fires on a cold-started, just-woken app, so the Drift row often reads
    // null for a frame before it loads (or its local id shifted after a sync);
    // bouncing on that transient null is exactly the "alarm flashes for a
    // second then shows home" bug. The alarm stays up and is dismissed only by
    // its own buttons (see class doc); it renders fine without the job (generic
    // title, and every button handles a null job), and enriches once it loads.
    final job = jobAsync.value;
    final customerId = job?.customerId;
    final customer = customerId == null
        ? null
        : ref.watch(customerByIdProvider(customerId)).value;
    final scheduledAt = job?.scheduledAt;
    final address = job?.address;
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: context.portal.accent,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(Sp.s24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  AppIcons.bellFill,
                  size: 56,
                  color: context.portal.onAccent,
                ),
                const SizedBox(height: Sp.s20),
                DisplayText.m(
                  job?.serviceTitle ?? l10n.appName,
                  align: TextAlign.center,
                  color: context.portal.onAccent,
                ),
                if (scheduledAt != null) ...[
                  const SizedBox(height: Sp.s8),
                  TitleText.m(
                    Fmt.dayMonthTime(scheduledAt),
                    align: TextAlign.center,
                    color: context.portal.onAccent,
                  ),
                ],
                if (address != null && address.isNotEmpty) ...[
                  const SizedBox(height: Sp.s4),
                  BodyText.m(
                    address,
                    align: TextAlign.center,
                    color: context.portal.onAccent,
                  ),
                ],
                const SizedBox(height: Sp.s40),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: context.portal.onAccent,
                    foregroundColor: context.portal.accent,
                  ),
                  onPressed: () => unawaited(_onMyWay(context, job, customer)),
                  child: Text(l10n.alarmOnMyWay),
                ),
                const SizedBox(height: Sp.s10),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.portal.onAccent,
                    side: BorderSide(color: context.portal.onAccent),
                  ),
                  onPressed: () => _snooze(context, ref, job),
                  child: Text(l10n.alarmSnooze),
                ),
                const SizedBox(height: Sp.s10),
                TextButton(
                  onPressed: () => _open(context, job),
                  style: TextButton.styleFrom(
                    foregroundColor: context.portal.onAccent,
                  ),
                  child: Text(l10n.alarmOpen),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
