import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_fab.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/avatar_tile.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/list_controls.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/core/widgets/skeleton_loader.dart';
import 'package:hometown_workforce/features/customers/data/customers_repository.dart';
import 'package:hometown_workforce/features/customers/presentation/new_customer_sheet.dart';

/// The local customer book (offline CRM). Streams from Drift, so adds appear
/// instantly. Works fully offline and with no account.
class CustomersPage extends ConsumerWidget {
  const CustomersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customers = ref.watch(allCustomersProvider);
    return AppPageScaffold(
      title: context.l10n.customersTitle,
      scrollable: false,
      padding: EdgeInsets.zero,
      floatingActionButton: AppFab(
        icon: AppIcons.add,
        tooltip: context.l10n.customersAdd,
        onPressed: () => NewCustomerSheet.show(context),
      ),
      body: customers.when(
        loading: _LoadingList.new,
        error: (_, _) => EmptyStateView(
          icon: AppIcons.user,
          title: context.l10n.errorGeneric,
        ),
        data: (rows) => rows.isEmpty
            ? _Empty(onAdd: () => NewCustomerSheet.show(context))
            : _SearchableList(rows: rows),
      ),
    );
  }
}

enum _Filter { all, withPhone, withEmail, withAddress }

/// The customer list — search (name / phone / email / address) + contact
/// filters, matching the app-standard list header.
class _SearchableList extends StatefulWidget {
  const _SearchableList({required this.rows});
  final List<Customer> rows;

  @override
  State<_SearchableList> createState() => _SearchableListState();
}

class _SearchableListState extends State<_SearchableList> {
  String _query = '';
  _Filter _filter = _Filter.all;

  bool _hasFilter(Customer c) => switch (_filter) {
    _Filter.all => true,
    _Filter.withPhone => (c.phone ?? '').isNotEmpty,
    _Filter.withEmail => (c.email ?? '').isNotEmpty,
    _Filter.withAddress => (c.address ?? '').isNotEmpty,
  };

  List<Customer> get _filtered => widget.rows
      .where(
        (c) =>
            _hasFilter(c) &&
            listMatch(_query, [
              c.firstName,
              c.lastName,
              c.phone,
              c.email,
              c.address,
            ]),
      )
      .toList();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final filtered = _filtered;
    return Column(
      children: [
        ListControls<_Filter>(
          searchHint: l10n.customersSearchHint,
          query: _query,
          onQuery: (q) => setState(() => _query = q),
          selected: _filter,
          onFilter: (f) => setState(() => _filter = f),
          filters: [
            (_Filter.all, l10n.commonAll),
            (_Filter.withPhone, l10n.customerPhone),
            (_Filter.withEmail, l10n.customerEmail),
            (_Filter.withAddress, l10n.customerAddress),
          ],
        ),
        Expanded(
          child: filtered.isEmpty
              ? EmptyStateView(
                  icon: AppIcons.search,
                  title: l10n.listNoMatches,
                )
              : _List(rows: filtered),
        ),
      ],
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.rows});
  final List<Customer> rows;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s4, Sp.s16, 112),
      itemCount: rows.length,
      separatorBuilder: (_, _) => const SizedBox(height: Sp.s10),
      itemBuilder: (_, i) {
        final c = rows[i];
        final name = [c.firstName, c.lastName].whereType<String>().join(' ');
        final secondary = c.phone ?? c.email ?? c.address;
        return SectionCard(
          onTap: () => context.push('/customer/${c.id}'),
          child: Row(
            children: [
              AvatarTile(label: name, size: 48),
              const SizedBox(width: Sp.s14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TitleText.s(name, maxLines: 1),
                    if (secondary != null) ...[
                      const SizedBox(height: Sp.s4),
                      BodyText.m(secondary, muted: true, maxLines: 1),
                    ],
                  ],
                ),
              ),
              Icon(
                AppIcons.chevronRight,
                size: 16,
                color: context.colors.onSurface.withValues(alpha: 0.4),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => EmptyStateView(
    icon: AppIcons.user,
    title: context.l10n.customersTitle,
    message: context.l10n.customersEmpty,
    actionLabel: context.l10n.customersAdd,
    onAction: onAdd,
  );
}

class _LoadingList extends StatelessWidget {
  const _LoadingList();
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s12, Sp.s16, Sp.s24),
    children: const [
      SkeletonCard(),
      SkeletonCard(),
      SkeletonCard(),
      SkeletonCard(),
      SkeletonCard(),
      SkeletonCard(),
    ],
  );
}
