import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/theme/app_colors.dart';
import 'package:hometown_workforce/core/widgets/app_form_sheet.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/avatar_tile.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/core/widgets/skeleton_loader.dart';
import 'package:hometown_workforce/features/jobs/data/job_referrals_repository.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Refer a job to a nearby pro (mockup slide 5). Lists top pros for the job's
/// service + area; tapping "Refer job" hands the job off and notifies them,
/// with the commission set above the list.
class ReferJobSheet extends ConsumerStatefulWidget {
  const ReferJobSheet({required this.appointmentId, super.key});

  final String appointmentId;

  static Future<void> show(BuildContext context, String appointmentId) =>
      AppFormSheet.show<void>(
        context,
        title: context.l10n.referJobTitle,
        child: ReferJobSheet(appointmentId: appointmentId),
      );

  @override
  ConsumerState<ReferJobSheet> createState() => _ReferJobSheetState();
}

class _ReferJobSheetState extends ConsumerState<ReferJobSheet> {
  /// 5 % unless the pro moves it; the referral terms cap it at 20 %.
  int _commissionBps = 500;

  /// Jason: pros outside the job's area who would still travel for it, found
  /// by name; null until the pro types two letters.
  final _search = TextEditingController();
  Timer? _debounce;
  List<NearbyPro>? _found;

  String get appointmentId => widget.appointmentId;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String text) {
    _debounce?.cancel();
    final q = text.trim();
    if (q.length < 2) {
      setState(() => _found = null);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      final result = await ref
          .read(jobReferralsRepositoryProvider)
          .searchPros(q);
      if (!mounted || _search.text.trim() != q) return;
      setState(
        () => _found = switch (result) {
          Success(:final value) => value,
          Fail() => const <NearbyPro>[],
        },
      );
    });
  }

  Widget _rows(List<NearbyPro> list) => Column(
    children: [
      for (final p in list) ...[
        _ProRow(
          key: ValueKey('pro_${p.companyId ?? p.ownerUserId}'),
          appointmentId: appointmentId,
          pro: p,
          commissionBps: _commissionBps,
        ),
        const SizedBox(height: Sp.s10),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pros = ref.watch(nearbyProsProvider(appointmentId));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BodyText.m(l10n.referJobSubtitle, muted: true),
        const SizedBox(height: Sp.s16),
        TextField(
          controller: _search,
          onChanged: _onSearch,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.referJobSearchHint,
            prefixIcon: const Icon(AppIcons.search, size: 20),
          ),
        ),
        const SizedBox(height: Sp.s16),
        if (_found != null)
          _found!.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: Sp.s12),
                  child: BodyText.m(l10n.referJobSearchNone, muted: true),
                )
              : Column(
                  children: [
                    _CommissionPicker(
                      bps: _commissionBps,
                      onChanged: (bps) => setState(() => _commissionBps = bps),
                    ),
                    const SizedBox(height: Sp.s16),
                    _rows(_found!),
                  ],
                )
        else
          pros.when(
            loading: () => const Column(
              children: [SkeletonCard(), SkeletonCard()],
            ),
            error: (_, _) => _empty(context),
            data: (list) {
              if (list.isEmpty) return _empty(context);
              // The commission only rides on a hand-off to a listed pro; the
              // team's own search below carries none.
              return Column(
                children: [
                  _CommissionPicker(
                    bps: _commissionBps,
                    onChanged: (bps) => setState(() => _commissionBps = bps),
                  ),
                  const SizedBox(height: Sp.s16),
                  _rows(list),
                ],
              );
            },
          ),
        // Always offered, list or no list. Jason: "If no contractor is
        // 'signed up' in that service area then it would work like the
        // website. The contractor just pushes a 'Refer' button and our staff
        // will manually find someone."
        const SizedBox(height: Sp.s8),
        _ToStaffButton(appointmentId: appointmentId),
      ],
    );
  }

  Widget _empty(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Sp.s16),
    child: EmptyStateView(
      icon: AppIcons.share,
      title: context.l10n.referJobTitle,
      message: context.l10n.referJobEmpty,
    ),
  );
}

/// What the pro taking the job pays back once their invoice is paid, in whole
/// percents from 0 to 20.
class _CommissionPicker extends StatelessWidget {
  const _CommissionPicker({required this.bps, required this.onChanged});

  final int bps;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final percent = bps ~/ 100;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: TitleText.s(l10n.referJobCommission)),
              TitleText.s(l10n.referJobCommissionValue('$percent')),
            ],
          ),
          Slider(
            value: percent.toDouble(),
            max: 20,
            divisions: 20,
            label: '$percent %',
            semanticFormatterCallback: (v) =>
                l10n.referJobCommissionValue('${v.round()}'),
            onChanged: (v) => onChanged(v.round() * 100),
          ),
          BodyText.s(l10n.referJobCommissionHint, muted: true),
        ],
      ),
    );
  }
}

class _ProRow extends ConsumerStatefulWidget {
  const _ProRow({
    required this.appointmentId,
    required this.pro,
    required this.commissionBps,
    super.key,
  });
  final String appointmentId;
  final NearbyPro pro;
  final int commissionBps;

  @override
  ConsumerState<_ProRow> createState() => _ProRowState();
}

class _ProRowState extends ConsumerState<_ProRow> {
  bool _busy = false;
  late bool _favorite = widget.pro.favorite;

  /// Starred pros come first in every job's list, wherever they work.
  Future<void> _toggleFavorite() async {
    final companyId = widget.pro.companyId;
    if (companyId == null) return;
    final next = !_favorite;
    setState(() => _favorite = next);
    final result = await ref
        .read(jobReferralsRepositoryProvider)
        .setFavorite(companyId, favorite: next);
    if (!mounted) return;
    switch (result) {
      case Success():
        ref.invalidate(nearbyProsProvider(widget.appointmentId));
      case Fail(:final failure):
        setState(() => _favorite = !next);
        AppSnackBar.show(context, failure.displayMessage, isError: true);
    }
  }

  Future<void> _refer() async {
    setState(() => _busy = true);
    final result = await ref
        .read(jobReferralsRepositoryProvider)
        .refer(
          appointmentId: widget.appointmentId,
          toUserId: widget.pro.ownerUserId,
          commissionBps: widget.commissionBps,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Success():
        AppSnackBar.success(
          context,
          context.l10n.referJobDone(widget.pro.companyName),
        );
        Navigator.of(context).pop();
      case Fail(:final failure):
        AppSnackBar.show(context, failure.displayMessage, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pro = widget.pro;
    return SectionCard(
      child: Row(
        children: [
          AvatarTile(label: pro.companyName, size: 40),
          const SizedBox(width: Sp.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TitleText.s(pro.companyName, maxLines: 2),
                if (pro.rating != null) ...[
                  const SizedBox(height: Sp.s2),
                  BodyText.s(
                    l10n.referJobRating(pro.rating!.toStringAsFixed(1)),
                    muted: true,
                  ),
                ],
              ],
            ),
          ),
          if (pro.companyId != null)
            IconButton(
              tooltip: _favorite
                  ? l10n.referJobUnfavorite
                  : l10n.referJobFavorite,
              onPressed: _toggleFavorite,
              icon: Icon(
                _favorite ? AppIcons.star : PhosphorIconsRegular.star,
                size: 22,
                color: _favorite
                    ? AppColors.brandGold
                    : context.colors.onSurface.withValues(alpha: 0.5),
              ),
            ),
          const SizedBox(width: Sp.s4),
          FilledButton.tonal(
            onPressed: _busy ? null : _refer,
            child: _busy
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.referJobButton),
          ),
        ],
      ),
    );
  }
}

/// The way out when the list is empty — which, today, is most areas.
///
/// Without it this sheet was a dead end precisely where a pro needed it: they
/// had already decided they could not do the job, and it stayed on their
/// calendar anyway.
class _ToStaffButton extends ConsumerStatefulWidget {
  const _ToStaffButton({required this.appointmentId});
  final String appointmentId;

  @override
  ConsumerState<_ToStaffButton> createState() => _ToStaffButtonState();
}

class _ToStaffButtonState extends ConsumerState<_ToStaffButton> {
  bool _busy = false;

  Future<void> _send() async {
    setState(() => _busy = true);
    final result = await ref
        .read(jobReferralsRepositoryProvider)
        .referToStaff(appointmentId: widget.appointmentId);

    if (!mounted) return;
    setState(() => _busy = false);

    final l10n = context.l10n;
    switch (result) {
      case Success():
        AppSnackBar.success(context, l10n.referToStaffDone);
        Navigator.of(context).pop();
      case Fail(failure: final f):
        AppSnackBar.show(context, f.localized(l10n), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _busy ? null : () => unawaited(_send()),
        icon: const Icon(AppIcons.share, size: 18),
        label: Text(context.l10n.referToStaff),
      ),
    );
  }
}
