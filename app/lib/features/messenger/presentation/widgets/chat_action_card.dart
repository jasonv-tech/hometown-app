import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/contact_actions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/features/messenger/domain/chat_action.dart';

/// Renders an AI [ChatAction] as an inline action card under a message — the
/// "AI books the job for you" surface. Each recognized kind gets an icon, a
/// title, an optional detail line, and a primary CTA that navigates or fires a
/// callback. Unknown kinds render nothing (the bubble shows its text).
///
/// [onAccept] / [onAddPhotos] let the host thread wire kind-specific actions
/// (accept a proposed time, attach photos) back into the chat repository.
class ChatActionCard extends StatelessWidget {
  const ChatActionCard({
    required this.action,
    super.key,
    this.onAccept,
    this.onPickAnother,
    this.onAddPhotos,
  });

  final ChatAction action;
  final VoidCallback? onAccept;
  final VoidCallback? onPickAnother;
  final VoidCallback? onAddPhotos;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final portal = context.portal;

    final spec = switch (action.kind) {
      ChatActionKind.appointmentConfirmed => _Spec(
          icon: AppIcons.calendarCheck,
          title: l10n.chatActionAppointmentConfirmed,
          detail: _confirmedDetail(),
          cta: l10n.chatActionViewAppointment,
          // Show the appointment's details inline in a sheet. We deliberately do
          // NOT navigate to /schedule/:id: that page reads a CONSUMER-only cache
          // (consumer_appointments), so for a contractor viewing an SMS booking
          // it resolves to null and renders a blank page (the "pantalla negra"
          // bug). The action already carries everything we need to show.
          onCta: () => _showAppointmentSheet(context),
        ),
      ChatActionKind.appointmentProposed => _Spec(
          icon: AppIcons.schedule,
          title: l10n.chatActionProposedTime,
          detail: _proposedDetail(),
          cta: l10n.chatActionAccept,
          onCta: onAccept,
          secondaryCta: l10n.chatActionPickAnother,
          onSecondary: onPickAnother,
        ),
      ChatActionKind.quoteReady => _Spec(
          icon: AppIcons.quote,
          title: l10n.chatActionQuoteReady,
          detail: action.priceRange,
          cta: l10n.chatActionViewQuote,
          onCta: action.estimateId == null
              ? null
              : () => context.push('/estimate/${action.estimateId}'),
        ),
      ChatActionKind.photoRequest => _Spec(
          icon: AppIcons.camera,
          title: l10n.chatActionPhotoRequested,
          detail: action.serviceTitle,
          cta: l10n.chatActionAddPhotos,
          onCta: onAddPhotos,
        ),
      ChatActionKind.paymentRequest => _Spec(
          icon: AppIcons.price,
          title: l10n.chatActionPaymentReady,
          detail: action.priceRange,
          cta: l10n.chatActionPayNow,
          onCta: () {
            final url = action.paymentUrl;
            if (url != null) {
              unawaited(ContactActions.openUrl(url));
            } else if (action.invoiceId != null) {
              unawaited(context.push('/invoice/${action.invoiceId}'));
            }
          },
        ),
      ChatActionKind.decisionNeeded => _Spec(
          icon: AppIcons.sparkleFill,
          title: l10n.chatActionDecisionNeeded,
          detail: action.serviceTitle,
        ),
      ChatActionKind.none => null,
    };
    if (spec == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: Sp.s6, bottom: Sp.s2),
      padding: const EdgeInsets.all(Sp.s12),
      decoration: BoxDecoration(
        color: portal.accentSoft,
        borderRadius: BorderRadius.circular(Rd.large),
        border: Border.all(color: portal.accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(spec.icon, size: 18, color: portal.accentStrong),
              const SizedBox(width: Sp.s8),
              Expanded(
                child: TitleText.s(spec.title, color: portal.accentStrong),
              ),
            ],
          ),
          if (spec.detail != null && spec.detail!.isNotEmpty) ...[
            const SizedBox(height: Sp.s4),
            BodyText.s(spec.detail!),
          ],
          if (spec.onCta != null || spec.onSecondary != null) ...[
            const SizedBox(height: Sp.s10),
            Row(
              children: [
                if (spec.onCta != null)
                  Expanded(
                    child: FilledButton(
                      onPressed: spec.onCta,
                      child: Text(spec.cta!),
                    ),
                  ),
                if (spec.onCta != null && spec.onSecondary != null)
                  const SizedBox(width: Sp.s8),
                if (spec.onSecondary != null)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: spec.onSecondary,
                      child: Text(spec.secondaryCta!),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String? _confirmedDetail() {
    final parts = <String>[
      if (action.serviceTitle != null) action.serviceTitle!,
      if (action.proposedTime != null) Fmt.dayMonthTime(action.proposedTime!),
      if (action.providerName != null) action.providerName!,
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  String? _proposedDetail() {
    final t = action.proposedTime;
    return t == null ? action.serviceTitle : Fmt.dayMonthTime(t);
  }

  /// Show the booked appointment's details in a bottom sheet, straight from the
  /// action data — works for both contractor and consumer, no cache lookup.
  void _showAppointmentSheet(BuildContext context) {
    final l10n = context.l10n;
    final rows = <(IconData, String, String)>[
      if (action.serviceTitle != null)
        (AppIcons.job, l10n.jobService, action.serviceTitle!),
      if (action.proposedTime != null)
        (AppIcons.schedule, l10n.jobCardStartTime,
            Fmt.dayMonthTime(action.proposedTime!)),
      if (action.priceRange != null)
        (AppIcons.price, l10n.jobCardEstimatedPrice, action.priceRange!),
      if (action.providerName != null)
        (AppIcons.user, l10n.threadProvider, action.providerName!),
    ];

    unawaited(showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) {
        final portal = sheetCtx.portal;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Sp.s20, 0, Sp.s20, Sp.s24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(AppIcons.calendarCheck,
                        color: portal.accentStrong, size: 22),
                    const SizedBox(width: Sp.s10),
                    Expanded(
                      child: TitleText.m(l10n.chatActionAppointmentConfirmed),
                    ),
                  ],
                ),
                const SizedBox(height: Sp.s16),
                if (rows.isEmpty)
                  BodyText.m(l10n.apptNotFound, muted: true)
                else
                  for (final (icon, label, value) in rows) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(icon, size: 18, color: portal.accentStrong),
                        const SizedBox(width: Sp.s10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LabelText.s(
                                label,
                                color: sheetCtx.colors.onSurface
                                    .withValues(alpha: 0.6),
                              ),
                              const SizedBox(height: 1),
                              BodyText.m(value),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Sp.s14),
                  ],
              ],
            ),
          ),
        );
      },
    ));
  }
}

class _Spec {
  const _Spec({
    required this.icon,
    required this.title,
    this.detail,
    this.cta,
    this.onCta,
    this.secondaryCta,
    this.onSecondary,
  });
  final IconData icon;
  final String title;
  final String? detail;
  final String? cta;
  final VoidCallback? onCta;
  final String? secondaryCta;
  final VoidCallback? onSecondary;
}
