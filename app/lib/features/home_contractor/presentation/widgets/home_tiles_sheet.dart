import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/features/home_contractor/data/home_tiles_repository.dart';
import 'package:hometown_workforce/features/home_contractor/presentation/widgets/bento_action.dart';
import 'package:hometown_workforce/features/subscription/data/entitlements_controller.dart';

/// Arranges the pro's home (Jason, 7 Nov): drag the tools into the order they
/// want, take off what they do not use, and put back what they took off. New
/// job and the store always stay, as the server keeps them.
class HomeTilesSheet extends ConsumerStatefulWidget {
  const HomeTilesSheet({
    required this.shown,
    required this.available,
    required this.actions,
    super.key,
  });

  /// The tiles on the home now, in their order.
  final List<String> shown;

  /// Every tile this server can open, for putting one back.
  final List<String> available;

  /// What each tile looks like, by its name.
  final Map<String, BentoAction> actions;

  static const Set<String> fixed = {'new_job', 'add_ons'};

  static Future<void> show(
    BuildContext context, {
    required List<String> shown,
    required List<String> available,
    required Map<String, BentoAction> actions,
  }) {
    unawaited(HapticFeedback.mediumImpact());
    return showModalBottomSheet<void>(
      context: context,
      // Over the tab bar too: arranging the home is the only thing on screen.
      useRootNavigator: true,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => HomeTilesSheet(
        shown: shown,
        available: available,
        actions: actions,
      ),
    );
  }

  @override
  ConsumerState<HomeTilesSheet> createState() => _HomeTilesSheetState();
}

class _HomeTilesSheetState extends ConsumerState<HomeTilesSheet> {
  late final List<String> _tiles = [
    for (final t in widget.shown)
      if (widget.actions.containsKey(t)) t,
  ];
  bool _saving = false;

  List<String> get _hidden => [
    for (final t in widget.available)
      if (widget.actions.containsKey(t) && !_tiles.contains(t)) t,
  ];

  void _reorder(int from, int to) {
    setState(() {
      final tile = _tiles.removeAt(from);
      _tiles.insert(to > from ? to - 1 : to, tile);
    });
  }

  void _remove(String tile) => setState(() => _tiles.remove(tile));

  // Put back before the store, which closes the home.
  void _add(String tile) => setState(() {
    final store = _tiles.indexOf('add_ons');
    _tiles.insert(store < 0 ? _tiles.length : store, tile);
  });

  Future<void> _save() async {
    final l10n = context.l10n;
    setState(() => _saving = true);
    try {
      await ref.read(homeTilesRepositoryProvider).save(_tiles);
      await ref.read(entitlementsControllerProvider.notifier).refresh();
      if (!mounted) return;
      Navigator.of(context).pop();
      AppSnackBar.success(context, l10n.homeEditSaved);
    } on Object {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnackBar.show(context, l10n.homeEditFailed, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hidden = _hidden;
    final height = MediaQuery.sizeOf(context).height * 0.8;

    return SizedBox(
      height: height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.s20, 0, Sp.s20, Sp.s12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TitleText.m(l10n.homeEditTitle),
                const SizedBox(height: Sp.s4),
                BodyText.s(l10n.homeEditHint, muted: true),
              ],
            ),
          ),
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverReorderableList(
                  itemCount: _tiles.length,
                  onReorder: _reorder,
                  itemBuilder: (context, i) {
                    final tile = _tiles[i];
                    final action = widget.actions[tile]!;
                    final keep = HomeTilesSheet.fixed.contains(tile);
                    return ReorderableDelayedDragStartListener(
                      key: ValueKey(tile),
                      index: i,
                      child: Material(
                        color: Colors.transparent,
                        child: ListTile(
                          leading: Icon(action.icon, color: action.color),
                          title: Text(action.label),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (!keep)
                                IconButton(
                                  tooltip: l10n.homeEditRemove(action.label),
                                  icon: const Icon(AppIcons.minus, size: 18),
                                  onPressed: () => _remove(tile),
                                ),
                              ReorderableDragStartListener(
                                index: i,
                                child: const Padding(
                                  padding: EdgeInsets.all(Sp.s8),
                                  child: Icon(Icons.drag_handle),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                if (hidden.isNotEmpty) ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      Sp.s20,
                      Sp.s20,
                      Sp.s20,
                      Sp.s8,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: LabelText.s(l10n.homeEditAddBack, uppercase: true),
                    ),
                  ),
                  SliverList.builder(
                    itemCount: hidden.length,
                    itemBuilder: (context, i) {
                      final tile = hidden[i];
                      final action = widget.actions[tile]!;
                      return ListTile(
                        leading: Icon(action.icon, color: action.color),
                        title: Text(action.label),
                        trailing: const Icon(AppIcons.add, size: 18),
                        onTap: () => _add(tile),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Sp.s16),
            child: FilledButton(
              onPressed: _saving ? null : () => unawaited(_save()),
              child: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.commonSave),
            ),
          ),
        ],
      ),
    );
  }
}
