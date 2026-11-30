import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/premium_gate.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/features/ai_estimator/domain/estimate_draft.dart';
import 'package:hometown_workforce/features/auth/data/auth_controller.dart';
import 'package:hometown_workforce/features/auth/domain/auth_user.dart';
import 'package:hometown_workforce/features/customers/data/customers_repository.dart';
import 'package:hometown_workforce/features/estimates/data/estimate_pdf_service.dart';
import 'package:hometown_workforce/features/estimates/data/estimate_price.dart';
import 'package:hometown_workforce/features/estimates/data/estimates_repository.dart';
import 'package:hometown_workforce/features/estimates/presentation/estimate_status_pill.dart';
import 'package:hometown_workforce/features/estimates/presentation/widgets/cost_breakdown_card.dart';
import 'package:hometown_workforce/features/estimates/presentation/widgets/edit_amount_sheet.dart';
import 'package:hometown_workforce/features/estimates/presentation/widgets/estimate_materials_card.dart';
import 'package:hometown_workforce/features/invoices/data/invoice_pdf_service.dart'
    show InvoiceBusiness, InvoicePdfService;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

/// Estimate detail (S-02 in read mode): breakdown, status, share / send /
/// convert / delete. Convert is idempotent — once linked, it offers the job.
class EstimateDetailPage extends ConsumerWidget {
  const EstimateDetailPage({required this.id, super.key});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estimate = ref.watch(estimateByIdProvider(id));
    return AppPageScaffold(
      title: context.l10n.estimatesTitle,
      body: estimate.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => EmptyStateView(
          icon: AppIcons.quote,
          title: context.l10n.estimateNotFound,
        ),
        data: (row) => row == null
            ? EmptyStateView(
                icon: AppIcons.quote,
                title: context.l10n.estimateNotFound,
              )
            : _Body(estimate: row),
      ),
    );
  }
}

class _Body extends ConsumerStatefulWidget {
  const _Body({required this.estimate});
  final Estimate estimate;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  Estimate get estimate => widget.estimate;

  /// Working copy of the material line-items, parsed from the stored JSON.
  /// Edits here are persisted (with recomputed totals) via the repository.
  late List<MaterialLine> _materials = _parseMaterials(estimate);

  /// Working copies of the two numbers the pro can type over on a draft.
  late double _labor = estimate.laborTotal;
  late double _markupPct = estimate.markupPct;

  static List<MaterialLine> _parseMaterials(Estimate e) {
    final raw = e.materialsJson;
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(MaterialLine.fromJson)
          .toList();
    } on FormatException {
      return [];
    }
  }

  @override
  void didUpdateWidget(_Body old) {
    super.didUpdateWidget(old);
    // Re-sync the working copy when a fresh row streams in (e.g. after a pull).
    if (old.estimate.materialsJson != estimate.materialsJson) {
      _materials = _parseMaterials(estimate);
    }
    if (old.estimate.laborTotal != estimate.laborTotal) _labor = estimate.laborTotal;
    if (old.estimate.markupPct != estimate.markupPct) _markupPct = estimate.markupPct;
  }

  /// The materials' sum once the estimate has a material list (none left is
  /// zero); an estimate saved without one keeps its stored total.
  double get _materialsTotal => (estimate.materialsJson ?? '').isEmpty
      ? estimate.materialsTotal
      : _materials.fold<double>(0, (s, m) => s + m.lineTotal);

  /// What the client is quoted, by the one rule the PDF and the invoice use:
  /// labor plus the materials with their markup.
  double get _total => EstimateMath.total(
    labor: _labor,
    materials: _materialsTotal,
    markupPct: _markupPct,
  );

  /// Persist the current labor, markup and material list. An edited estimate
  /// is quoted at one exact total, so both ends of the stored price are it.
  Future<void> _persist() async {
    final total = _total;
    await ref
        .read(estimatesRepositoryProvider)
        .updatePricing(
          estimate: estimate,
          laborTotal: _labor,
          materialsTotal: _materialsTotal,
          markupPct: _markupPct,
          materials: _materials.map((m) => m.toJson()).toList(),
          priceMin: total,
          priceMax: total,
        );
  }

  Future<void> _editLabor() async {
    final l10n = context.l10n;
    final value = await EditAmountSheet.show(
      context,
      title: l10n.estimateEditLabor,
      label: l10n.estimateLaborAmount,
      initial: _labor,
    );
    if (value == null) return;
    setState(() => _labor = value);
    await _persist();
  }

  Future<void> _editMarkup() async {
    final l10n = context.l10n;
    final value = await EditAmountSheet.show(
      context,
      title: l10n.estimateEditMarkup,
      label: l10n.estimateMarkupOnMaterials,
      initial: _markupPct,
      percent: true,
    );
    if (value == null) return;
    setState(() => _markupPct = value);
    await _persist();
  }

  Future<void> _editMaterial(int index) async {
    final edited = await EditMaterialSheet.show(context, _materials[index]);
    if (edited == null) return;
    setState(() => _materials[index] = edited);
    await _persist();
  }

  Future<void> _removeMaterial(int index) async {
    setState(() => _materials.removeAt(index));
    await _persist();
  }

  String get _pdfFilename =>
      'estimate-${estimate.id.toString().padLeft(4, '0')}.pdf';

  /// Build the client-facing PDF bytes, pulling the contractor's logo (avatar).
  Future<Uint8List> _buildPdf(
    AppLocalizations l10n,
    AuthUser? me,
    Customer? customer,
  ) async {
    final logo = await InvoicePdfService.fetchLogo(me?.avatarUrl);
    return const EstimatePdfService().build(
      l10n: l10n,
      estimate: estimate,
      business: InvoiceBusiness.fromUser(me, logoBytes: logo),
      customer: customer,
    );
  }

  Future<void> _sharePdf(
    BuildContext context,
    AuthUser? me,
    Customer? customer,
  ) async {
    final bytes = await _buildPdf(context.l10n, me, customer);
    await Printing.sharePdf(bytes: bytes, filename: _pdfFilename);
  }

  Future<void> _previewPdf(
    BuildContext context,
    AuthUser? me,
    Customer? customer,
  ) async {
    final l10n = context.l10n;
    await Printing.layoutPdf(
      onLayout: (_) => _buildPdf(l10n, me, customer),
      name: _pdfFilename,
    );
  }

  /// Mark the estimate sent and share the client-facing PDF (combined total
  /// only — never per-material prices). The PDF is the thing the client opens;
  /// it carries the contractor's branding and the fair total. (The photo
  /// magic-link is a separate flow used to collect job photos, not to view a
  /// quote, so it isn't reused here.)
  Future<void> _sendToClient(
    BuildContext context,
    AuthUser? me,
    Customer? customer,
  ) async {
    final l10n = context.l10n;
    await ref.read(estimatesRepositoryProvider).send(estimate);
    final bytes = await _buildPdf(l10n, me, customer);
    await Printing.sharePdf(bytes: bytes, filename: _pdfFilename);
    if (context.mounted) AppSnackBar.success(context, l10n.estimateSent);
  }

  Future<void> _share(BuildContext context) async {
    final l10n = context.l10n;
    final range = estimate.priceLabel;
    final lines = [
      estimate.serviceTitle,
      if (estimate.serviceDescription?.isNotEmpty ?? false)
        estimate.serviceDescription!,
      if (range != null) '${l10n.estimateRange}: $range',
      '${l10n.estimateLabor}: ${Fmt.money(estimate.laborTotal)}',
      '${l10n.estimateMaterials}: ${Fmt.money(estimate.materialsTotal)}',
    ];
    await SharePlus.instance.share(ShareParams(text: lines.join('\n')));
  }

  Future<void> _delete(BuildContext context) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.estimateDelete),
        content: Text(l10n.estimateDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.estimateDelete),
          ),
        ],
      ),
    );
    if (!(ok ?? false) || !context.mounted) return;
    final result = await ref.read(estimatesRepositoryProvider).delete(estimate);
    if (!context.mounted) return;
    result.fold(
      (_) {
        AppSnackBar.success(context, l10n.estimateDeleted);
        context.pop();
      },
      (f) => AppSnackBar.show(context, f.localized(l10n), isError: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final repo = ref.read(estimatesRepositoryProvider);
    final converted = estimate.jobId != null;
    final me = ref.watch(authProvider);
    final customer = estimate.customerId == null
        ? null
        : ref.watch(customerByIdProvider(estimate.customerId!)).value;
    // Pro sharing (PDF + client magic link) requires Tier 1 (Productivity).
    final proUnlocked =
        gateReasonFor(ref, GateTier.tier1) == GateReason.unlocked;
    final draft = estimate.status == EstimateStatus.draft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: TitleText.l(estimate.serviceTitle)),
            const SizedBox(width: Sp.s8),
            EstimateStatusPill(estimate.status),
          ],
        ),
        if (estimate.serviceDescription != null) ...[
          const SizedBox(height: Sp.s8),
          BodyText.m(estimate.serviceDescription!, muted: true),
        ],
        if (customer != null) ...[
          const SizedBox(height: Sp.s16),
          SectionCard(
            onTap: () => context.push('/customer/${estimate.customerId}'),
            child: Row(
              children: [
                Icon(AppIcons.user, size: 20, color: context.portal.accent),
                const SizedBox(width: Sp.s12),
                Expanded(
                  child: TitleText.s(
                    [
                      customer.firstName,
                      customer.lastName,
                    ].whereType<String>().join(' ').trim(),
                  ),
                ),
                Icon(
                  AppIcons.chevronRight,
                  size: 16,
                  color: context.colors.onSurface.withValues(alpha: 0.4),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: Sp.s16),
        CostBreakdownCard(
          laborTotal: _labor,
          materialsTotal: _materialsTotal,
          markupPct: _markupPct,
          priceMin: estimate.priceMin,
          priceMax: estimate.priceMax,
          total: _total,
          onEditLabor: draft ? () => unawaited(_editLabor()) : null,
          onEditMarkup: draft ? () => unawaited(_editMarkup()) : null,
        ),
        // Organized material list (contractor-only). Editable while the
        // estimate is still a draft; locked once sent/accepted.
        if (_materials.isNotEmpty) ...[
          const SizedBox(height: Sp.s16),
          EstimateMaterialsCard(
            materials: _materials,
            editable: estimate.status == EstimateStatus.draft,
            onEdit: estimate.status == EstimateStatus.draft
                ? (i) => unawaited(_editMaterial(i))
                : null,
            onRemove: estimate.status == EstimateStatus.draft
                ? (i) => unawaited(_removeMaterial(i))
                : null,
          ),
        ],
        const SizedBox(height: Sp.s24),
        // Pro sharing (PDF + send-to-client magic link) is a Tier 1 feature.
        // When locked, the buttons route to the paywall instead of acting.
        if (proUnlocked) ...[
          if (estimate.status == EstimateStatus.draft) ...[
            FilledButton.icon(
              onPressed: () => unawaited(_sendToClient(context, me, customer)),
              icon: const Icon(AppIcons.share, size: 18),
              label: Text(l10n.estimateSend),
            ),
            const SizedBox(height: Sp.s10),
          ],
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => unawaited(_sharePdf(context, me, customer)),
                  icon: const Icon(AppIcons.share, size: 18),
                  label: Text(l10n.estimateSharePdf),
                ),
              ),
              const SizedBox(width: Sp.s12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      unawaited(_previewPdf(context, me, customer)),
                  icon: const Icon(AppIcons.receipt, size: 18),
                  label: Text(l10n.estimatePrint),
                ),
              ),
            ],
          ),
          const SizedBox(height: Sp.s16),
        ] else ...[
          const PremiumGate(
            tier: GateTier.tier1,
            child: SizedBox.shrink(),
          ),
          const SizedBox(height: Sp.s16),
        ],
        if (converted)
          OutlinedButton.icon(
            onPressed: () => unawaited(context.push('/job/${estimate.jobId}')),
            icon: const Icon(AppIcons.job, size: 18),
            label: Text(l10n.estimateViewJob),
          )
        else
          OutlinedButton.icon(
            onPressed: () async {
              final r = await repo.convertToJob(estimate);
              if (context.mounted && r.isSuccess) {
                AppSnackBar.success(context, l10n.estimateConverted);
              }
            },
            icon: const Icon(AppIcons.job, size: 18),
            label: Text(l10n.estimateConvert),
          ),
        const SizedBox(height: Sp.s10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => unawaited(_share(context)),
                icon: const Icon(AppIcons.share, size: 18),
                label: Text(l10n.commonShare),
              ),
            ),
            const SizedBox(width: Sp.s12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => unawaited(_delete(context)),
                icon: const Icon(AppIcons.close, size: 18),
                label: Text(l10n.estimateDelete),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
