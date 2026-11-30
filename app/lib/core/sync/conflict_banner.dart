import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/sync/sync_conflicts.dart';
import 'package:hometown_workforce/core/sync/sync_coordinator.dart';
import 'package:hometown_workforce/core/sync/sync_operation.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// A slim banner shown above content when the server overwrote a local edit
/// (409). It lets the user reapply their change on top of the latest, or
/// discard it — no more silent data loss. Renders nothing when there are no
/// conflicts. Drop it at the top of a screen's body.
class ConflictBanner extends ConsumerWidget {
  const ConflictBanner({super.key});

  Future<void> _reapply(
    BuildContext context,
    WidgetRef ref,
    SyncConflict c,
  ) async {
    final op = SyncOperation.fromWire(c.operation);
    final store = ref.read(syncConflictsProvider);
    if (op == null) {
      store.discard(c);
      return;
    }
    final payload = (jsonDecode(c.payloadJson) as Map).cast<String, dynamic>();
    await ref.read(outboxProvider).enqueue(op, payload);
    store.discard(c);
    unawaited(ref.read(syncCoordinatorProvider.notifier).syncNow());
    if (context.mounted) {
      AppSnackBar.success(context, context.l10n.conflictReapplied);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conflicts = ref.watch(syncConflictsProvider);
    return ListenableBuilder(
      listenable: conflicts,
      builder: (context, _) {
        final c = conflicts.latest;
        if (c == null) return const SizedBox.shrink();
        final l10n = context.l10n;
        final colors = context.colors;
        return Material(
          color: colors.tertiaryContainer,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s10, Sp.s12, Sp.s10),
            child: Row(
              children: [
                Icon(AppIcons.wifiOff, size: 18, color: colors.onTertiaryContainer),
                const SizedBox(width: Sp.s10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TitleText.s(
                        l10n.conflictTitle,
                        color: colors.onTertiaryContainer,
                      ),
                      const SizedBox(height: Sp.s2),
                      BodyText.s(
                        l10n.conflictBody,
                        color: colors.onTertiaryContainer.withValues(alpha: 0.8),
                      ),
                      const SizedBox(height: Sp.s8),
                      Row(
                        children: [
                          FilledButton(
                            onPressed: () =>
                                unawaited(_reapply(context, ref, c)),
                            child: Text(l10n.conflictReapply),
                          ),
                          const SizedBox(width: Sp.s8),
                          TextButton(
                            onPressed: () => conflicts.discard(c),
                            child: Text(l10n.conflictDiscard),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
