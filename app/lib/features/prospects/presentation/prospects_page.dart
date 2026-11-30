import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/app_text_field.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/core/widgets/status_pill.dart';
import 'package:hometown_workforce/features/prospects/data/prospects_repository.dart';
import 'package:hometown_workforce/features/prospects/domain/prospect.dart';
import 'package:hometown_workforce/features/store/domain/tool_rights.dart';
import 'package:url_launcher/url_launcher.dart';

/// Find local contractors to sign up, then work the list.
///
/// Two tabs: a live Google Places search, and the saved list with each
/// prospect's status and dated notes. The business details are never stored on
/// our side (Maps Platform terms §3.2.3) - the server re-reads them on every
/// request, which also means a phone number here is never stale.
class ProspectsPage extends ConsumerStatefulWidget {
  const ProspectsPage({super.key});

  @override
  ConsumerState<ProspectsPage> createState() => _ProspectsPageState();
}

class _ProspectsPageState extends ConsumerState<ProspectsPage>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 2, vsync: this);
  final _trade = TextEditingController();
  final _location = TextEditingController();

  List<Prospect>? _results;
  bool _searching = false;
  String? _searchError;
  ProspectStatus? _filter;

  @override
  void dispose() {
    _tabs.dispose();
    _trade.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final trade = _trade.text.trim();
    final location = _location.text.trim();
    if (trade.isEmpty || location.isEmpty) return;

    setState(() {
      _searching = true;
      _searchError = null;
    });
    final result = await ref
        .read(prospectsRepositoryProvider)
        .search(trade: trade, location: location);
    if (!mounted) return;
    // Search is the AI of Prospects on the server: a pro who bought the tool
    // goes to the store for its AI, anyone else to the plans, instead of an
    // error with no way forward.
    if (result case Fail(failure: ForbiddenFailure())) {
      setState(() => _searching = false);
      unawaited(context.push(unlockPathFor(ref, 'prospects')));
      return;
    }
    setState(() {
      _searching = false;
      switch (result) {
        case Success(:final value):
          _results = value;
        case Fail(:final failure):
          _searchError = failure.localized(context.l10n);
      }
    });
  }

  Future<void> _save(Prospect p) async {
    final result = await ref
        .read(prospectsRepositoryProvider)
        .save(p, trade: _trade.text);
    if (!mounted) return;
    switch (result) {
      case Success():
        setState(() {
          _results = [
            for (final r in _results ?? const <Prospect>[])
              if (r.placeId == p.placeId) r.copyWith(alreadySaved: true) else r,
          ];
        });
        ref.invalidate(savedProspectsProvider);
        AppSnackBar.success(context, context.l10n.prospectSaved);
      case Fail(:final failure):
        AppSnackBar.show(
          context,
          failure.localized(context.l10n),
          isError: true,
        );
    }
  }

  Future<void> _setStatus(Prospect p, ProspectStatus status) async {
    final id = p.id;
    if (id == null) return;
    final result = await ref
        .read(prospectsRepositoryProvider)
        .setStatus(id, status);
    if (!mounted) return;
    if (result case Fail(:final failure)) {
      AppSnackBar.show(context, failure.localized(context.l10n), isError: true);
      return;
    }
    ref.invalidate(savedProspectsProvider);
  }

  Future<void> _addNote(Prospect p) async {
    final id = p.id;
    if (id == null) return;
    final body = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _NoteSheet(),
    );
    if (body == null || body.trim().isEmpty || !mounted) return;

    final result = await ref
        .read(prospectsRepositoryProvider)
        .addNote(id, body);
    if (!mounted) return;
    if (result case Fail(:final failure)) {
      AppSnackBar.show(context, failure.localized(context.l10n), isError: true);
      return;
    }
    ref.invalidate(savedProspectsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppPageScaffold(
      title: l10n.prospectsTitle,
      scrollable: false,
      padding: EdgeInsets.zero,
      body: Column(
        children: [
          TabBar(
            controller: _tabs,
            tabs: [
              Tab(text: l10n.prospectsFind),
              Tab(text: l10n.prospectsMyList),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [_findTab(context), _listTab(context)],
            ),
          ),
        ],
      ),
    );
  }

  Widget _findTab(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(Sp.s16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _trade,
                      label: l10n.prospectsTrade,
                      hint: l10n.prospectsTradeHint,
                    ),
                  ),
                  const SizedBox(width: Sp.s10),
                  Expanded(
                    child: AppTextField(
                      controller: _location,
                      label: l10n.prospectsWhere,
                      hint: l10n.prospectsWhereHint,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => unawaited(_search()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Sp.s12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _searching ? null : () => unawaited(_search()),
                  icon: _searching
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(AppIcons.search, size: 18),
                  label: Text(l10n.prospectsSearch),
                ),
              ),
            ],
          ),
        ),
        Expanded(child: _results == null ? _findIntro(context) : _resultList()),
      ],
    );
  }

  Widget _findIntro(BuildContext context) {
    final l10n = context.l10n;
    if (_searchError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(Sp.s24),
          child: BodyText.m(_searchError!, align: TextAlign.center),
        ),
      );
    }
    return EmptyStateView(
      icon: AppIcons.search,
      title: l10n.prospectsIntroTitle,
      message: l10n.prospectsIntroBody,
    );
  }

  Widget _resultList() {
    final rows = _results ?? const <Prospect>[];
    if (_searchError != null) return _findIntro(context);
    if (rows.isEmpty) {
      return EmptyStateView(
        icon: AppIcons.search,
        title: context.l10n.prospectsNoResults,
        message: context.l10n.prospectsNoResultsBody,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(Sp.s16, 0, Sp.s16, Sp.s24),
      itemCount: rows.length,
      itemBuilder: (_, i) => _ProspectCard(
        prospect: rows[i],
        onSave: () => unawaited(_save(rows[i])),
      ),
    );
  }

  Widget _listTab(BuildContext context) {
    final l10n = context.l10n;
    final saved = ref.watch(savedProspectsProvider(_filter));
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s10, Sp.s16, Sp.s4),
          child: Row(
            children: [
              ChoiceChip(
                label: Text(l10n.prospectsAll),
                selected: _filter == null,
                onSelected: (_) => setState(() => _filter = null),
              ),
              for (final s in ProspectStatus.values) ...[
                const SizedBox(width: Sp.s8),
                ChoiceChip(
                  label: Text(_statusLabel(context, s)),
                  selected: _filter == s,
                  onSelected: (_) => setState(() => _filter = s),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: saved.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(Sp.s24),
                child: BodyText.m('$e', align: TextAlign.center),
              ),
            ),
            data: (rows) {
              if (rows.isEmpty) {
                return EmptyStateView(
                  icon: AppIcons.user,
                  title: l10n.prospectsEmptyTitle,
                  message: l10n.prospectsEmptyBody,
                  actionLabel: l10n.prospectsFind,
                  onAction: () => _tabs.animateTo(0),
                );
              }
              return RefreshIndicator(
                onRefresh: () async => ref.invalidate(savedProspectsProvider),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    Sp.s16,
                    Sp.s8,
                    Sp.s16,
                    Sp.s24,
                  ),
                  itemCount: rows.length,
                  itemBuilder: (_, i) => _ProspectCard(
                    prospect: rows[i],
                    onStatus: (s) => unawaited(_setStatus(rows[i], s)),
                    onNote: () => unawaited(_addNote(rows[i])),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

String _statusLabel(BuildContext context, ProspectStatus s) => switch (s) {
  ProspectStatus.toContact => context.l10n.prospectStatusToContact,
  ProspectStatus.contacted => context.l10n.prospectStatusContacted,
  ProspectStatus.yes => context.l10n.prospectStatusYes,
  ProspectStatus.no => context.l10n.prospectStatusNo,
};

/// "4.6 (88)" - the star rating with how many reviews back it up.
String _ratingText(Prospect p) {
  final count = p.reviewCount;
  return '${p.rating!.toStringAsFixed(1)}${count != null ? ' ($count)' : ''}';
}

PillTone _statusTone(ProspectStatus s) => switch (s) {
  ProspectStatus.toContact => PillTone.neutral,
  ProspectStatus.contacted => PillTone.accent,
  ProspectStatus.yes => PillTone.success,
  ProspectStatus.no => PillTone.danger,
};

/// One business, in either tab. In search it offers Save; on the list it offers
/// the status buttons and notes.
class _ProspectCard extends StatelessWidget {
  const _ProspectCard({
    required this.prospect,
    this.onSave,
    this.onStatus,
    this.onNote,
  });

  final Prospect prospect;
  final VoidCallback? onSave;
  final void Function(ProspectStatus)? onStatus;
  final VoidCallback? onNote;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final phone = prospect.phone;
    return Padding(
      padding: const EdgeInsets.only(bottom: Sp.s10),
      child: SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: TitleText.s(prospect.name, maxLines: 2)),
                if (onStatus != null) ...[
                  const SizedBox(width: Sp.s8),
                  StatusPill(
                    _statusLabel(context, prospect.status),
                    tone: _statusTone(prospect.status),
                  ),
                ],
              ],
            ),
            if (prospect.category != null || prospect.rating != null) ...[
              const SizedBox(height: 2),
              BodyText.s(
                [
                  if (prospect.category != null) prospect.category!,
                  if (prospect.rating != null) _ratingText(prospect),
                ].join(' · '),
                muted: true,
                maxLines: 1,
              ),
            ],
            if (prospect.address != null) ...[
              const SizedBox(height: 2),
              BodyText.s(prospect.address!, muted: true, maxLines: 2),
            ],
            if (prospect.alreadyACustomer) ...[
              const SizedBox(height: Sp.s6),
              StatusPill(l10n.prospectAlreadyKnown, tone: PillTone.accent),
            ],
            const SizedBox(height: Sp.s10),
            Wrap(
              spacing: Sp.s8,
              runSpacing: Sp.s4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (phone != null)
                  TextButton.icon(
                    onPressed: () => unawaited(
                      launchUrl(Uri.parse('tel:${phone.replaceAll(' ', '')}')),
                    ),
                    icon: const Icon(AppIcons.phone, size: 16),
                    label: Text(phone),
                  ),
                if (prospect.website != null)
                  TextButton.icon(
                    onPressed: () => unawaited(
                      launchUrl(
                        Uri.parse(prospect.website!),
                        mode: LaunchMode.externalApplication,
                      ),
                    ),
                    icon: const Icon(AppIcons.social, size: 16),
                    label: Text(l10n.prospectWebsite),
                  ),
                if (onSave != null)
                  FilledButton.tonalIcon(
                    onPressed: prospect.alreadySaved ? null : onSave,
                    icon: Icon(
                      prospect.alreadySaved ? AppIcons.check : AppIcons.add,
                      size: 16,
                    ),
                    label: Text(
                      prospect.alreadySaved
                          ? l10n.prospectOnList
                          : l10n.prospectAddToList,
                    ),
                  ),
                if (onNote != null)
                  TextButton.icon(
                    onPressed: onNote,
                    icon: const Icon(AppIcons.edit, size: 16),
                    label: Text(l10n.prospectAddNote),
                  ),
              ],
            ),
            if (onStatus != null) ...[
              const Divider(height: Sp.s20),
              Wrap(
                spacing: Sp.s6,
                runSpacing: Sp.s4,
                children: [
                  for (final s in ProspectStatus.values)
                    ChoiceChip(
                      label: Text(_statusLabel(context, s)),
                      selected: prospect.status == s,
                      onSelected: (_) => onStatus!(s),
                    ),
                ],
              ),
            ],
            if (prospect.notes.isNotEmpty) ...[
              const SizedBox(height: Sp.s10),
              for (final n in prospect.notes.take(4))
                Padding(
                  padding: const EdgeInsets.only(bottom: Sp.s4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 62,
                        child: LabelText.s(
                          n.createdAt == null ? '' : Fmt.dayMonth(n.createdAt!),
                        ),
                      ),
                      Expanded(child: BodyText.s(n.body, maxLines: 3)),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NoteSheet extends StatefulWidget {
  const _NoteSheet();

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  final _body = TextEditingController();

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: Sp.s16,
          right: Sp.s16,
          top: Sp.s16,
          bottom: MediaQuery.viewInsetsOf(context).bottom + Sp.s16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TitleText.m(l10n.prospectAddNote),
            const SizedBox(height: Sp.s12),
            AppTextField(
              controller: _body,
              label: l10n.prospectNoteLabel,
              hint: l10n.prospectNoteHint,
              maxLines: 3,
            ),
            const SizedBox(height: Sp.s12),
            FilledButton(
              onPressed: () => Navigator.pop(context, _body.text),
              child: Text(l10n.commonSave),
            ),
          ],
        ),
      ),
    );
  }
}
