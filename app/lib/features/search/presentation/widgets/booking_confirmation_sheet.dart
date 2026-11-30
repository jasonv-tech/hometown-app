import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/features/schedule/data/appointments_api.dart';

/// Booking confirmation: shown when the AI concierge books an appointment
/// inside the chat. Confirms the outcome and offers the appointment detail.
Future<void> showBookingConfirmationSheet(
  BuildContext context, {
  ConsumerAppointment? appointment,
  String? appointmentId,
}) {
  unawaited(HapticFeedback.heavyImpact());
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    // Scroll-controlled + scrollable body so the sheet never clips its button
    // on short screens or with large text.
    isScrollControlled: true,
    builder: (sheetContext) => _BookingConfirmation(
      appointment: appointment,
      appointmentId: appointmentId ?? appointment?.id,
    ),
  );
}

class _BookingConfirmation extends StatelessWidget {
  const _BookingConfirmation({
    required this.appointment,
    required this.appointmentId,
  });

  final ConsumerAppointment? appointment;
  final String? appointmentId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final portal = context.portal;
    final appt = appointment;
    final startsAt = appt?.startsAt;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Sp.s24, Sp.s8, Sp.s24, Sp.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(AppIcons.calendarCheck, size: 48, color: portal.accent),
            const SizedBox(height: Sp.s16),
            Center(child: TitleText.l(l10n.bookingConfirmedTitle)),
            const SizedBox(height: Sp.s8),
            Center(
              child: BodyText.m(
                appt != null && appt.contractorName.isNotEmpty
                    ? l10n.bookingConfirmedWith(appt.contractorName)
                    : l10n.bookingConfirmedBody,
                muted: true,
                align: TextAlign.center,
              ),
            ),
            if (startsAt != null) ...[
              const SizedBox(height: Sp.s12),
              Center(child: TitleText.s(Fmt.dayMonthTime(startsAt))),
            ],
            if (appt?.priceLabel != null && appt!.priceLabel!.isNotEmpty) ...[
              const SizedBox(height: Sp.s4),
              Center(
                child: BodyText.m(appt.priceLabel!, color: portal.accentStrong),
              ),
            ],
            const SizedBox(height: Sp.s24),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop();
                final id = appointmentId;
                unawaited(
                  GoRouter.of(
                    context,
                  ).push(id == null ? '/schedule' : '/schedule/$id'),
                );
              },
              child: Text(l10n.bookingViewAppointment),
            ),
            const SizedBox(height: Sp.s8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.bookingKeepChatting),
            ),
          ],
        ),
      ),
    );
  }
}
