import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/maps/map_preview.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/utils/contact_actions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/premium_gate.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/features/chat/data/chat_repository.dart';
import 'package:hometown_workforce/features/schedule/data/appointments_api.dart';
import 'package:hometown_workforce/features/schedule/presentation/appointment_status.dart';

/// The detail for a single consumer appointment, read from the cached snapshot
/// so it is available offline. Cancel writes through the outbox (Rule 5).
class AppointmentDetailPage extends ConsumerStatefulWidget {
  const AppointmentDetailPage({required this.id, super.key});

  final String id;

  @override
  ConsumerState<AppointmentDetailPage> createState() =>
      _AppointmentDetailPageState();
}

class _AppointmentDetailPageState extends ConsumerState<AppointmentDetailPage> {
  bool _cancelling = false;
  bool _openingThread = false;

  Future<void> _openThread() async {
    if (_openingThread) return;
    _openingThread = true;
    try {
      final remoteId = await ref
          .read(appointmentsApiProvider)
          .threadRemoteId(widget.id);
      if (!mounted) return;
      if (remoteId != null) {
        final db = ref.read(appDatabaseProvider);
        var thread = await db.threadByRemoteId(remoteId);
        if (thread == null) {
          await ref.read(chatRepositoryProvider).refreshThreads();
          thread = await db.threadByRemoteId(remoteId);
        }
        if (!mounted) return;
        if (thread != null) {
          unawaited(context.push('/messages/${thread.id}'));
          return;
        }
      }
      AppSnackBar.show(context, context.l10n.apptMessageNoThread);
      context.go(AppRoutes.inbox.path);
    } finally {
      _openingThread = false;
    }
  }

  Future<void> _confirmCancel() async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.apptCancelConfirmTitle),
        content: Text(l10n.apptCancelConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.apptCancelKeep),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: Text(l10n.apptCancel),
          ),
        ],
      ),
    );
    if ((ok ?? false) && mounted) await _cancel();
  }

  Future<void> _cancel() async {
    if (_cancelling) return;
    setState(() => _cancelling = true);
    final result = await ref.read(appointmentsApiProvider).cancel(widget.id);
    if (!mounted) return;
    ref.invalidate(consumerAppointmentsProvider);
    result.fold(
      (_) {
        AppSnackBar.show(context, context.l10n.apptStatusCancelled);
        if (context.canPop()) context.pop();
      },
      (f) {
        setState(() => _cancelling = false);
        AppSnackBar.show(context, f.localized(context.l10n), isError: true);
      },
    );
  }

  Future<void> _reschedule() async {
    final l10n = context.l10n;
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );
    if (time == null || !mounted) return;
    final startsAt = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    final result = await ref
        .read(appointmentsApiProvider)
        .reschedule(widget.id, startsAt);
    if (!mounted) return;
    ref.invalidate(consumerAppointmentsProvider);
    result.fold(
      (_) => AppSnackBar.show(context, l10n.apptRescheduled),
      (f) => AppSnackBar.show(
        context,
        f.localizedForScheduling(context.l10n),
        isError: true,
      ),
    );
  }

  Future<void> _rate() async {
    final result = await _RateSheet.show(context);
    if (result == null || !mounted) return;
    final r = await ref
        .read(appointmentsApiProvider)
        .rate(widget.id, result.$1, result.$2);
    if (!mounted) return;
    r.fold(
      (_) => AppSnackBar.show(context, context.l10n.apptRated),
      (f) => AppSnackBar.show(
        context,
        f.localized(context.l10n),
        isError: true,
      ),
    );
  }

  ConsumerAppointment? _byId(List<ConsumerAppointment> list) {
    for (final a in list) {
      if (a.id == widget.id) return a;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // An anon viewer has no appointments at all — show the sign-in teaser
    // rather than a "not found" that conflates "no account" with "missing".
    final needsSignIn =
        gateReasonFor(ref, GateTier.signedIn) != GateReason.unlocked;
    // Cloud-as-truth: the appointment comes from the watched provider (network
    // + recache), so a reschedule or a cold-cache deep link renders the server
    // state. The Hive snapshot is only the offline/loading fallback.
    ConsumerAppointment? appointment;
    var loading = false;
    if (!needsSignIn) {
      final async = ref.watch(consumerAppointmentsProvider);
      appointment = switch (async) {
        AsyncData(:final value) => _byId(value),
        _ => ref.read(appointmentsApiProvider).cachedById(widget.id),
      };
      loading = appointment == null && async.isLoading;
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.scheduleTitle)),
      body: SafeArea(
        top: false,
        child: needsSignIn
            ? const Padding(
                padding: EdgeInsets.all(Sp.s16),
                child: PremiumTeaser(reason: GateReason.needsSignIn),
              )
            : appointment != null
            ? _Body(
                appointment: appointment,
                cancelling: _cancelling,
                onCancel: () => unawaited(_confirmCancel()),
                onReschedule: () => unawaited(_reschedule()),
                onRate: () => unawaited(_rate()),
                onMessage: () => unawaited(_openThread()),
              )
            : loading
            ? const Center(child: CircularProgressIndicator())
            : EmptyStateView(icon: AppIcons.schedule, title: l10n.apptNotFound),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.appointment,
    required this.cancelling,
    required this.onCancel,
    required this.onReschedule,
    required this.onRate,
    required this.onMessage,
  });

  final ConsumerAppointment appointment;
  final bool cancelling;
  final VoidCallback onCancel;
  final VoidCallback onReschedule;
  final VoidCallback onRate;
  final VoidCallback onMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = appointment;
    final isCancelled = a.status == 'cancelled' || a.status == 'canceled';
    return ListView(
      padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s16, Sp.s16, Sp.s24),
      children: [
        Row(
          children: [
            Expanded(child: TitleText.l(a.serviceTitle)),
            const SizedBox(width: Sp.s8),
            apptStatusPill(context, a.status),
          ],
        ),
        const SizedBox(height: Sp.s16),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailRow(
                icon: AppIcons.user,
                label: a.contractorName.isEmpty
                    ? l10n.scheduleYourPro
                    : a.contractorName,
              ),
              if (a.startsAt != null) ...[
                const SizedBox(height: Sp.s12),
                _DetailRow(
                  icon: AppIcons.schedule,
                  label: Fmt.dayMonthTime(a.startsAt!),
                ),
              ],
              if (a.address != null && a.address!.isNotEmpty) ...[
                const SizedBox(height: Sp.s12),
                InkWell(
                  onTap: () => unawaited(ContactActions.map(a.address!)),
                  child: _DetailRow(icon: AppIcons.mapPin, label: a.address!),
                ),
                const SizedBox(height: Sp.s12),
                MapPreview(address: a.address, height: 150),
                if (apptIsTrackable(a.status)) ...[
                  const SizedBox(height: Sp.s12),
                  FilledButton.icon(
                    onPressed: () => unawaited(context.push('/track/${a.id}')),
                    icon: const Icon(AppIcons.mapPin, size: 18),
                    label: Text(l10n.trackProOnTheWay),
                  ),
                ],
              ],
              if (a.priceLabel != null && a.priceLabel!.isNotEmpty) ...[
                const SizedBox(height: Sp.s12),
                _DetailRow(icon: AppIcons.price, label: a.priceLabel!),
              ],
            ],
          ),
        ),
        const SizedBox(height: Sp.s24),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onMessage,
                icon: const Icon(AppIcons.messages, size: 18),
                label: Text(l10n.apptMessage),
              ),
            ),
            const SizedBox(width: Sp.s12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: isCancelled ? null : onReschedule,
                icon: const Icon(AppIcons.schedule, size: 18),
                label: Text(l10n.apptReschedule),
              ),
            ),
          ],
        ),
        if (a.status == 'completed') ...[
          const SizedBox(height: Sp.s12),
          if (a.isRated)
            _RatingGiven(stars: a.rating!)
          else
            FilledButton.icon(
              onPressed: onRate,
              icon: const Icon(AppIcons.star, size: 18),
              label: Text(context.l10n.apptRate),
            ),
        ],
        if (!isCancelled) ...[
          const SizedBox(height: Sp.s12),
          OutlinedButton.icon(
            onPressed: cancelling ? null : onCancel,
            icon: const Icon(AppIcons.close, size: 18),
            style: OutlinedButton.styleFrom(
              foregroundColor: context.colors.error,
            ),
            label: Text(l10n.apptCancel),
          ),
        ],
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: context.colors.onSurface.withValues(alpha: 0.6),
        ),
        const SizedBox(width: Sp.s12),
        Expanded(child: BodyText.m(label)),
      ],
    );
  }
}

/// Read-only summary of the rating a client already gave, shown in place of
/// the Rate button so a completed-and-rated appointment can't be re-rated.
class _RatingGiven extends StatelessWidget {
  const _RatingGiven({required this.stars});

  final int stars;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        BodyText.m(context.l10n.apptYourRating),
        const SizedBox(width: Sp.s8),
        for (var i = 1; i <= 5; i++)
          Icon(
            AppIcons.star,
            size: 18,
            color: i <= stars
                ? context.portal.accent
                : context.colors.onSurface.withValues(alpha: 0.25),
          ),
      ],
    );
  }
}

/// 5-star rating + optional comment for a completed appointment.
class _RateSheet extends StatefulWidget {
  const _RateSheet();

  static Future<(int, String?)?> show(BuildContext context) =>
      showModalBottomSheet<(int, String?)>(
        context: context,
        showDragHandle: true,
        useSafeArea: true,
        isScrollControlled: true,
        builder: (_) => const _RateSheet(),
      );

  @override
  State<_RateSheet> createState() => _RateSheetState();
}

class _RateSheetState extends State<_RateSheet> {
  int _stars = 5;
  final _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Sp.s20,
        Sp.s4,
        Sp.s20,
        Sp.s20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TitleText.m(l10n.apptRateTitle),
          const SizedBox(height: Sp.s12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  iconSize: 34,
                  icon: Icon(
                    AppIcons.star,
                    color: i <= _stars
                        ? context.portal.accent
                        : context.colors.onSurface.withValues(alpha: 0.25),
                  ),
                  onPressed: () => setState(() => _stars = i),
                ),
            ],
          ),
          const SizedBox(height: Sp.s12),
          TextField(
            controller: _comment,
            maxLines: 3,
            decoration: InputDecoration(hintText: l10n.apptRateComment),
          ),
          const SizedBox(height: Sp.s16),
          FilledButton(
            onPressed: () {
              final text = _comment.text.trim();
              Navigator.of(context).pop((_stars, text.isEmpty ? null : text));
            },
            child: Text(l10n.apptRateSubmit),
          ),
        ],
      ),
    );
  }
}
