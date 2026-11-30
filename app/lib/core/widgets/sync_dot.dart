import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/sync/sync_coordinator.dart';
import 'package:hometown_workforce/core/widgets/app_form_sheet.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// Top-bar status dot: green when synced, amber when the outbox has pending
/// writes, red when writes failed after exhausting retries. Tapping opens a
/// sheet that explains what it means and offers "Sync now" / "Retry" actions.
class SyncDot extends ConsumerWidget {
  const SyncDot({super.key});

  static const _green = Color(0xFF16A34A);
  static const _amber = Color(0xFFD97706);
  static const _red = Color(0xFFDC2626);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingSyncCountProvider).value ?? 0;
    final failed = ref.watch(failedSyncCountProvider).value ?? 0;
    final color = failed > 0
        ? _red
        : pending > 0
        ? _amber
        : _green;
    final tooltip = failed > 0
        ? context.l10n.syncFailed(failed)
        : pending > 0
        ? context.l10n.syncPending(pending)
        : context.l10n.syncSynced;

    return IconButton(
      tooltip: tooltip,
      onPressed: () => _SyncSheet.show(context, pending: pending, failed: failed),
      icon: Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 6),
          ],
        ),
      ),
    );
  }
}

/// The explanatory sync sheet behind the status dot.
class _SyncSheet extends ConsumerWidget {
  const _SyncSheet({required this.pending, required this.failed});

  final int pending;
  final int failed;

  static Future<void> show(
    BuildContext context, {
    required int pending,
    required int failed,
  }) => AppFormSheet.show<void>(
    context,
    title: failed > 0
        ? context.l10n.syncSheetTitleFailed
        : pending == 0
        ? context.l10n.syncSynced
        : context.l10n.syncSheetTitlePending,
    child: _SyncSheet(pending: pending, failed: failed),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Re-read live so the sheet reflects writes that land while it's open.
    final livePending = ref.watch(pendingSyncCountProvider).value ?? pending;
    final liveFailed = ref.watch(failedSyncCountProvider).value ?? failed;
    final synced = livePending == 0 && liveFailed == 0;
    final color = liveFailed > 0
        ? SyncDot._red
        : livePending > 0
        ? SyncDot._amber
        : SyncDot._green;
    final body = liveFailed > 0
        ? l10n.syncSheetBodyFailed(liveFailed)
        : livePending > 0
        ? l10n.syncSheetBodyPending(livePending)
        : l10n.syncSheetBodySynced;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              liveFailed > 0
                  ? Icons.cloud_off_rounded
                  : synced
                  ? Icons.cloud_done_rounded
                  : Icons.cloud_upload_rounded,
              color: color,
              size: 28,
            ),
            const SizedBox(width: Sp.s12),
            Expanded(child: BodyText.m(body)),
          ],
        ),
        const SizedBox(height: Sp.s20),
        if (liveFailed > 0) ...[
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                unawaited(
                  ref.read(syncCoordinatorProvider.notifier).retryFailed(),
                );
                Navigator.of(context).pop();
              },
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(l10n.syncSheetRetryFailed),
            ),
          ),
          const SizedBox(height: Sp.s12),
        ],
        SizedBox(
          width: double.infinity,
          child: liveFailed > 0
              ? OutlinedButton.icon(
                  onPressed: livePending == 0
                      ? null
                      : () {
                          unawaited(
                            ref
                                .read(syncCoordinatorProvider.notifier)
                                .syncNow(),
                          );
                          Navigator.of(context).pop();
                        },
                  icon: const Icon(Icons.sync_rounded, size: 18),
                  label: Text(l10n.syncSheetSyncNow),
                )
              : FilledButton.icon(
                  onPressed: synced
                      ? null
                      : () {
                          unawaited(
                            ref
                                .read(syncCoordinatorProvider.notifier)
                                .syncNow(),
                          );
                          Navigator.of(context).pop();
                        },
                  icon: const Icon(Icons.sync_rounded, size: 18),
                  label: Text(l10n.syncSheetSyncNow),
                ),
        ),
      ],
    );
  }
}
