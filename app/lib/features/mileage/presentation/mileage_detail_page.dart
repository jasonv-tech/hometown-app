import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/confirm_dialog.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/core/widgets/summary_stat_strip.dart';
import 'package:hometown_workforce/features/mileage/data/mileage_repository.dart';
import 'package:hometown_workforce/features/mileage/domain/mileage_deduction.dart';
import 'package:hometown_workforce/features/mileage/presentation/new_mileage_sheet.dart';

/// A single mileage trip: the deductible value up top, then purpose, date,
/// duration, linked job, and notes. Edit / delete from the app bar.
class MileageDetailPage extends ConsumerWidget {
  const MileageDetailPage({required this.id, super.key});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final trip = ref.watch(mileageByIdProvider(id));
    final row = trip.value;
    return AppPageScaffold(
      title: l10n.mileageDetailTitle,
      actions: row == null
          ? null
          : [
              IconButton(
                icon: const Icon(AppIcons.edit),
                tooltip: l10n.commonEdit,
                onPressed: () => NewMileageSheet.show(context, existing: row),
              ),
              IconButton(
                icon: const Icon(AppIcons.delete),
                tooltip: l10n.invoiceActionDelete,
                onPressed: () => unawaited(_confirmDelete(context, ref, row)),
              ),
            ],
      body: trip.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => EmptyStateView(
          icon: AppIcons.mileage,
          title: l10n.errorGeneric,
        ),
        data: (m) => m == null
            ? EmptyStateView(icon: AppIcons.mileage, title: l10n.errorGeneric)
            : _Body(trip: m),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    MileageLog m,
  ) async {
    final l10n = context.l10n;
    final ok = await ConfirmDialog.show(
      context,
      title: l10n.mileageDeleteConfirmTitle,
      message: l10n.mileageDeleteConfirmBody,
      confirmLabel: l10n.commonDelete,
      destructive: true,
    );
    if (ok != true) return;
    await ref.read(mileageRepositoryProvider).delete(m);
    if (context.mounted) {
      AppSnackBar.success(context, l10n.mileageDeleted);
      context.pop();
    }
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.trip});
  final MileageLog trip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final deduction = MileageDeduction.forMiles(trip.miles);
    final duration = _durationLabel(trip);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SummaryStatStrip(
          stats: [
            SummaryStat(
              label: l10n.mileageMiles,
              value: '${trip.miles.toStringAsFixed(1)} mi',
            ),
            SummaryStat(
              label: l10n.mileageDeductionLabel,
              value: Fmt.money(deduction),
            ),
          ],
        ),
        const SizedBox(height: Sp.s16),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailRow(
                icon: AppIcons.schedule,
                label: l10n.mileageDate,
                value: Fmt.dayMonth(trip.startedAt),
              ),
              if (duration != null) ...[
                const SizedBox(height: Sp.s12),
                _DetailRow(
                  icon: AppIcons.schedule,
                  label: l10n.mileageDuration,
                  value: duration,
                ),
              ],
              if (trip.purpose != null && trip.purpose!.isNotEmpty) ...[
                const SizedBox(height: Sp.s12),
                _DetailRow(
                  icon: AppIcons.mileage,
                  label: l10n.mileagePurpose,
                  value: trip.purpose!,
                ),
              ],
            ],
          ),
        ),
        if (trip.notes != null && trip.notes!.isNotEmpty) ...[
          const SizedBox(height: Sp.s16),
          LabelText.s(l10n.mileageNotes, uppercase: true),
          const SizedBox(height: Sp.s4),
          BodyText.m(trip.notes!),
        ],
        if (trip.jobId != null) ...[
          const SizedBox(height: Sp.s16),
          SectionCard(
            onTap: () => unawaited(context.push('/job/${trip.jobId}')),
            child: Row(
              children: [
                Icon(AppIcons.job, size: 20, color: context.portal.accent),
                const SizedBox(width: Sp.s12),
                Expanded(child: TitleText.s(l10n.jobsTitle)),
                Icon(AppIcons.chevronRight,
                    size: 16,
                    color: context.colors.onSurface.withValues(alpha: 0.4)),
              ],
            ),
          ),
        ],
      ],
    );
  }

  static String? _durationLabel(MileageLog m) {
    if (m.endedAt == null) return null;
    final mins = m.endedAt!.difference(m.startedAt).inMinutes;
    if (mins <= 0) return null;
    if (mins < 60) return '$mins min';
    final h = mins ~/ 60;
    final r = mins % 60;
    return r == 0 ? '${h}h' : '${h}h ${r}m';
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: context.portal.accent),
        const SizedBox(width: Sp.s12),
        Expanded(child: BodyText.m(label, muted: true)),
        TitleText.s(value),
      ],
    );
  }
}
