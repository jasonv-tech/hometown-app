import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/features/jobs/data/job_photo_sync.dart';
import 'package:hometown_workforce/features/jobs/data/job_showcase_repository.dart';

/// One tap to put a finished job on the public page.
///
/// Jason, hours before a meeting he wanted to demo at: "Is there a way to put
/// final price on thr jobs with before and after pics? And text somewhere
/// telling the state the work took place."
///
/// Three states and no forms. It is already up, it can go up, or one thing is
/// missing and this says which — never a list, because a contractor told four
/// things are wrong closes the screen while one thing is something they can go
/// and do.
///
/// It only appears on finished work. A job still in progress has nothing to
/// show and a nudge on it is noise.
class ShowcaseCard extends ConsumerStatefulWidget {
  const ShowcaseCard({required this.job, super.key});

  final Job job;

  @override
  ConsumerState<ShowcaseCard> createState() => _ShowcaseCardState();
}

class _ShowcaseCardState extends ConsumerState<ShowcaseCard> {
  bool _busy = false;

  String? get _clientId => widget.job.remoteId;

  /// The job as the server would compute it: a new key whenever the row
  /// changes, so the preview can never be older than what publish would use.
  ShowcaseKey? get _key => _clientId == null
      ? null
      : (
          clientId: _clientId!,
          version: widget.job.updatedAt.millisecondsSinceEpoch,
        );

  Future<void> _run(Future<void> Function(String id) action) async {
    final id = _clientId;
    if (id == null || _busy) return;
    setState(() => _busy = true);
    await action(id);
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _publish() => _run((id) async {
    final result = await ref.read(jobShowcaseRepositoryProvider).publish(id);
    if (!mounted) return;
    result.fold(
      (_) {
        ref.invalidate(jobShowcaseProvider(_key!));
        AppSnackBar.success(context, context.l10n.showcasePublished);
      },
      // The server rechecks the job before publishing, so its refusal is the
      // reason — "Add a before photo." — and not an outage to hide.
      (f) => AppSnackBar.show(
        context,
        f.localized(context.l10n),
        isError: true,
      ),
    );
  });

  Future<void> _withdraw() => _run((id) async {
    final result = await ref.read(jobShowcaseRepositoryProvider).withdraw(id);
    if (!mounted) return;
    result.fold(
      (_) {
        ref.invalidate(jobShowcaseProvider(_key!));
        AppSnackBar.success(context, context.l10n.showcaseWithdrawn);
      },
      (f) => AppSnackBar.show(
        context,
        f.localized(context.l10n),
        isError: true,
      ),
    );
  });

  @override
  Widget build(BuildContext context) {
    final id = _clientId;

    // Nothing to offer until the work is done and the job exists on the
    // server. A job that has never synced has no public identity to publish.
    if (id == null || widget.job.status != JobStatus.completed) {
      return const SizedBox.shrink();
    }

    final async = ref.watch(jobShowcaseProvider(_key!));

    return async.when(
      // Silent while it asks and silent if it cannot. This is an offer, not a
      // feature the contractor came here for, so it never explains itself with
      // a spinner or an error over a job they are trying to read.
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (state) => Padding(
        padding: const EdgeInsets.only(top: Sp.s12),
        child: state.showcased
            ? _Live(busy: _busy, onWithdraw: _withdraw)
            : state.canShow
            ? _Offer(
                busy: _busy,
                price: state.finalPrice,
                state: state.state,
                photos: decodePhotoEntries(widget.job.photoPathsJson),
                onPublish: _publish,
              )
            : _Missing(reason: state.blockedBecause),
      ),
    );
  }
}

/// Already public. Quiet on purpose: it is a status, not a call to action.
class _Live extends StatelessWidget {
  const _Live({required this.busy, required this.onWithdraw});

  final bool busy;
  final VoidCallback onWithdraw;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = context.portal.accent;

    return SectionCard(
      child: Row(
        children: [
          Icon(AppIcons.socialFill, size: 18, color: accent),
          const SizedBox(width: Sp.s10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                LabelText.m(l10n.showcaseLive, color: accent),
                BodyText.s(l10n.showcaseLiveBody, muted: true),
              ],
            ),
          ),
          TextButton(
            onPressed: busy ? null : onWithdraw,
            child: Text(l10n.showcaseWithdraw),
          ),
        ],
      ),
    );
  }
}

/// It qualifies. Show them what a stranger would see, then one button.
class _Offer extends StatelessWidget {
  const _Offer({
    required this.busy,
    required this.price,
    required this.state,
    required this.photos,
    required this.onPublish,
  });

  final bool busy;
  final double? price;
  final String? state;
  final List<JobPhoto> photos;
  final VoidCallback onPublish;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final accent = context.portal.accent;

    final before = photos.where((p) => p.kind == 'before').firstOrNull;
    final after = photos.where((p) => p.kind == 'after').firstOrNull;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.sparkleFill, size: 18, color: accent),
              const SizedBox(width: Sp.s8),
              Expanded(child: TitleText.s(l10n.showcaseTitle)),
            ],
          ),
          const SizedBox(height: Sp.s6),
          BodyText.s(l10n.showcaseBody, muted: true),

          // The preview is the consent. A contractor deciding whether their
          // customer's house goes on the internet should be looking at what
          // goes up, not at a description of it.
          if (before != null && after != null) ...[
            const SizedBox(height: Sp.s12),
            Row(
              children: [
                Expanded(
                  child: _Thumb(photo: before, label: 'Before'),
                ),
                const SizedBox(width: Sp.s8),
                Expanded(
                  child: _Thumb(photo: after, label: 'After'),
                ),
              ],
            ),
          ],

          const SizedBox(height: Sp.s12),
          Row(
            children: [
              if (price != null) TitleText.m(Fmt.money(price!), color: accent),
              if (state != null) ...[
                const SizedBox(width: Sp.s8),
                Icon(
                  AppIcons.mapPin,
                  size: 14,
                  color: c.onSurface.withValues(alpha: 0.5),
                ),
                const SizedBox(width: Sp.s2),
                LabelText.s(state!, color: c.onSurfaceVariant),
              ],
              const Spacer(),
              FilledButton(
                onPressed: busy ? null : onPublish,
                child: busy
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.showcasePublish),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One thing is missing. Say which, and nothing else.
class _Missing extends StatelessWidget {
  const _Missing({required this.reason});

  final String? reason;

  @override
  Widget build(BuildContext context) {
    if (reason == null) return const SizedBox.shrink();
    final c = context.colors;

    return SectionCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            AppIcons.warning,
            size: 16,
            color: c.onSurface.withValues(alpha: 0.45),
          ),
          const SizedBox(width: Sp.s10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                LabelText.s(
                  context.l10n.showcaseNeeds.toUpperCase(),
                  color: c.onSurfaceVariant,
                ),
                const SizedBox(height: Sp.s2),
                BodyText.s(reason!, muted: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.photo, required this.label});

  final JobPhoto photo;
  final String label;

  @override
  Widget build(BuildContext context) {
    final hosted = isHostedPhoto(photo.path);

    return ClipRRect(
      borderRadius: BorderRadius.circular(Rd.medium),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: context.colors.surfaceContainerHighest),
            if (hosted)
              Image.network(photo.path, fit: BoxFit.cover)
            else
              // Still on the phone: it previews from the file the camera left,
              // which is exactly what will be uploaded.
              Image.asset(photo.path, fit: BoxFit.cover, errorBuilder: _blank),
            Positioned(
              left: 6,
              top: 6,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(Rd.pill),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Sp.s6,
                    vertical: 2,
                  ),
                  child: LabelText.s(label, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _blank(BuildContext context, Object error, StackTrace? stack) =>
      const SizedBox.shrink();
}
