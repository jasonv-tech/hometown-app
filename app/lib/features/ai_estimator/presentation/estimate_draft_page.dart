import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/utils/contact_actions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/features/ai_estimator/data/estimator_repository.dart';
import 'package:hometown_workforce/features/ai_estimator/domain/estimate_draft.dart';
import 'package:hometown_workforce/features/ai_estimator/presentation/widgets/confidence_badge.dart';
import 'package:hometown_workforce/features/estimates/data/estimates_repository.dart';
import 'package:hometown_workforce/features/estimates/presentation/widgets/cost_breakdown_card.dart';
import 'package:hometown_workforce/features/estimates/presentation/widgets/customer_price_card.dart';

/// What the estimator saved, so the page that opened it can show it.
class EstimateSaved {
  const EstimateSaved({required this.estimateId, this.jobId});
  final int estimateId;

  /// Set when it was converted to a job: the job is what to open then.
  final int? jobId;
}

/// S-02: the AI estimate draft. Shows the cost breakdown + confidence, lets
/// the contractor tune the materials markup live (Jason's spec), save it, or
/// convert it straight to a job. When the AI is unsure it surfaces editable
/// clarification questions that re-run the estimate with the answers.
class EstimateDraftPage extends ConsumerStatefulWidget {
  const EstimateDraftPage({
    required this.draft,
    this.forJobSheet = false,
    super.key,
  });
  final EstimateDraft draft;

  /// Opened from the job form ("Quote + materials"). The job is being made
  /// right there, so the primary button hands the price back to it instead of
  /// making a job of its own: "Convert to job" here made a second job, and an
  /// estimate tied to neither job nor customer, which is why "Import from
  /// estimate" on the job's invoice had nothing to import (26-sep).
  final bool forJobSheet;

  @override
  ConsumerState<EstimateDraftPage> createState() => _EstimateDraftPageState();
}

class _EstimateDraftPageState extends ConsumerState<EstimateDraftPage> {
  late EstimateDraft _draft = widget.draft;
  late double _markup = widget.draft.markupPct;
  // Whether materials are billed in this quote. Off → a labor-only price the
  // contractor can show a customer who buys their own materials.
  bool _includeMaterials = true;
  bool _busy = false;

  /// Effective materials cost in the quote — zero when materials are excluded.
  double get _materialsBilled => _includeMaterials ? _draft.materialsTotal : 0;

  /// Live base before the ±range spread, recomputed as the markup changes or
  /// materials are toggled in/out.
  double get _base => _draft.laborTotal + _materialsBilled * (1 + _markup);
  double get _min => (_base * 0.9).roundToDouble();
  double get _max => (_base * 1.15).roundToDouble();

  // The two prices a customer chooses between: buy the materials themselves,
  // or have them picked up. Both are derived from the same labor and the same
  // material lines the contractor is looking at above, so a markup change or
  // an edited unit price moves them together — two views of one calculation,
  // which is what Jason asked for and what stops them drifting apart.
  double get _laborOnlyMin => (_draft.laborTotal * 0.9).roundToDouble();
  double get _laborOnlyMax => (_draft.laborTotal * 1.15).roundToDouble();
  double get _withMaterialsBase =>
      _draft.laborTotal + _draft.materialsTotal * (1 + _markup);
  double get _withMaterialsMin => (_withMaterialsBase * 0.9).roundToDouble();
  double get _withMaterialsMax => (_withMaterialsBase * 1.15).roundToDouble();

  /// Back to the job form with this quote; the form saves it with the job.
  void _useInJob() {
    Navigator.of(context).pop(
      EstimateForJob(
        draft: _draft,
        laborTotal: _draft.laborTotal,
        materialsTotal: _materialsBilled,
        markupPct: _markup,
        priceMin: _min,
        priceMax: _max,
      ),
    );
  }

  /// Save the estimate, and with [asJob] make its job too, linked to it.
  ///
  /// Then the page that opened the estimator shows what was made (see
  /// [EstimateSaved]). Both buttons used to land back on the estimator's own
  /// form, and the new estimate or job had to be found through Home; "Convert
  /// to job" also made a job the estimate knew nothing about, so the job's
  /// page had no estimate on it.
  Future<void> _save({required bool asJob}) async {
    setState(() => _busy = true);
    final repo = ref.read(estimatesRepositoryProvider);
    final result = await repo.create(
      serviceTitle: _draft.serviceTitle,
      serviceDescription: _draft.serviceDescription,
      laborTotal: _draft.laborTotal,
      materialsTotal: _materialsBilled,
      markupPct: _markup,
      priceMin: _min,
      priceMax: _max,
      confidence: _draft.confidence,
      // Persist the lines for reference even when excluded from the price.
      materials: _draft.materialsJson,
    );
    if (result case Fail(failure: final f)) {
      if (!mounted) return;
      setState(() => _busy = false);
      AppSnackBar.show(context, f.localized(context.l10n), isError: true);
      return;
    }
    final estimateId = (result as Success<int>).value;
    int? jobId;
    if (asJob) {
      final saved = await repo.watchById(estimateId).first;
      if (saved != null) {
        final job = await repo.convertToJob(saved);
        if (job case Success(value: final id)) jobId = id;
      }
    }
    if (!mounted) return;
    setState(() => _busy = false);
    AppSnackBar.success(
      context,
      jobId != null
          ? context.l10n.estimatorConvertedToJob
          : context.l10n.estimateSaved,
    );
    Navigator.of(
      context,
    ).pop(EstimateSaved(estimateId: estimateId, jobId: jobId));
  }

  /// Apply a contractor edit to one material line (qty / unit price). The
  /// draft's materials total — and therefore the live price range — recompute.
  void _editMaterial(int index, MaterialLine edited) {
    final next = [..._draft.materials];
    next[index] = edited;
    setState(() => _draft = _draft.withMaterials(next));
  }

  /// Re-run the estimate with the contractor's answers to the clarification
  /// questions appended to the original description.
  Future<void> _refine(String answers) async {
    setState(() => _busy = true);
    final result = await ref
        .read(estimatorRepositoryProvider)
        .analyzeText(
          description:
              '${_draft.serviceDescription}\n\nAdditional details: $answers',
        );
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold(
      (next) => setState(() {
        _draft = next;
        _markup = next.markupPct;
      }),
      (f) =>
          AppSnackBar.show(context, f.localized(context.l10n), isError: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppPageScaffold(
      title: l10n.estimatorTitle,
      body: Stack(
        children: [
          _content(l10n),
          if (_busy)
            Positioned.fill(
              child: _BusyOverlay(
                label: _draft.needsClarification
                    ? l10n.estimatorAnalyzing
                    : l10n.commonSaving,
              ),
            ),
        ],
      ),
    );
  }

  Widget _content(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DisplayText.s(_draft.serviceTitle),
        const SizedBox(height: Sp.s8),
        Align(
          alignment: Alignment.centerLeft,
          child: ConfidenceBadge(_draft.confidence),
        ),
        const SizedBox(height: Sp.s10),
        BodyText.m(_draft.serviceDescription, muted: true),
        const SizedBox(height: Sp.s16),
        if (_draft.needsClarification)
          _Clarifications(
            items: _draft.clarifications,
            busy: _busy,
            onRefine: _refine,
          )
        else ...[
          CostBreakdownCard(
            laborTotal: _draft.laborTotal,
            materialsTotal: _materialsBilled,
            markupPct: _markup,
            priceMin: _min,
            priceMax: _max,
          ),
          // Only show the markup tuner when materials are actually billed —
          // a labor-only quote has nothing to mark up.
          if (_includeMaterials && _draft.materialsTotal > 0) ...[
            const SizedBox(height: Sp.s12),
            _MarkupTuner(
              markup: _markup,
              onChanged: (v) => setState(() => _markup = v),
            ),
          ],
          // What the customer is shown, once there is a materials decision for
          // them to make. Below the contractor's own breakdown on purpose:
          // they read the arithmetic first, then hand this over.
          if (_draft.materialsTotal > 0) ...[
            const SizedBox(height: Sp.s12),
            CustomerPriceCard(
              laborOnlyMin: _laborOnlyMin,
              laborOnlyMax: _laborOnlyMax,
              withMaterialsMin: _withMaterialsMin,
              withMaterialsMax: _withMaterialsMax,
              markupPct: _markup,
            ),
          ],
          if (_draft.materials.isNotEmpty) ...[
            const SizedBox(height: Sp.s12),
            _MaterialsCard(
              materials: _draft.materials,
              included: _includeMaterials,
              onToggleIncluded: (v) => setState(() => _includeMaterials = v),
              onEdit: _editMaterial,
            ),
            if (_includeMaterials &&
                !_draft.materials.every((m) => m.isLivePriced)) ...[
              const SizedBox(height: Sp.s8),
              _ApproxPriceNote(),
            ],
          ] else if (_draft.materialsTotal == 0) ...[
            const SizedBox(height: Sp.s12),
            _LaborOnlyNote(),
          ],
          const SizedBox(height: Sp.s24),
          // Convert-to-job is the high-value conversion this flow exists for
          // — it's the solid primary; saving a draft is the secondary path.
          FilledButton.icon(
            onPressed: _busy
                ? null
                : widget.forJobSheet
                ? _useInJob
                : () => _save(asJob: true),
            icon: const Icon(AppIcons.job, size: 18),
            label: Text(
              widget.forJobSheet
                  ? l10n.estimatorUseInJob
                  : l10n.estimatorConvertToJob,
            ),
          ),
          const SizedBox(height: Sp.s10),
          OutlinedButton(
            onPressed: _busy ? null : () => _save(asJob: false),
            child: Text(l10n.estimatorSaveDraft),
          ),
        ],
      ],
    );
  }
}

/// Live materials-markup stepper (Jason's spec: contractor adjusts the pickup
/// fee per estimate). 0–40% in 5-point steps; the range above recomputes.
class _MarkupTuner extends StatelessWidget {
  const _MarkupTuner({required this.markup, required this.onChanged});
  final double markup;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final pct = (markup * 100).round();
    return SectionCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LabelText.s(context.l10n.estimateMarkup, uppercase: true),
                const SizedBox(height: Sp.s2),
                BodyText.s(
                  context.l10n.estimatorMarkupHint,
                  muted: true,
                ),
              ],
            ),
          ),
          _StepButton(
            icon: AppIcons.minus,
            onTap: pct <= 0
                ? null
                : () => onChanged(((pct - 5) / 100).clamp(0, 0.4)),
          ),
          SizedBox(
            width: 52,
            child: Text(
              '$pct%',
              textAlign: TextAlign.center,
              style: context.textStyles.titleMedium?.copyWith(
                color: context.portal.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          _StepButton(
            icon: AppIcons.add,
            onTap: pct >= 40
                ? null
                : () => onChanged(((pct + 5) / 100).clamp(0, 0.4)),
          ),
        ],
      ),
    );
  }
}

/// A round tonal +/- button for the markup stepper. Disabled state dims to the
/// outline so the bounds (0–40%) read clearly.
class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: enabled
          ? context.portal.accentSoft
          : context.colors.onSurface.withValues(alpha: 0.05),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            icon,
            size: 16,
            color: enabled
                ? context.portal.accentStrong
                : context.colors.onSurface.withValues(alpha: 0.3),
          ),
        ),
      ),
    );
  }
}

/// Itemized materials in a collapsible panel: the header shows the count +
/// total and a live-prices badge; tapping expands (animated) the full list
/// with product thumbnails. Starts expanded so the breakdown is visible, but
/// the contractor can fold it away.
class _MaterialsCard extends StatefulWidget {
  const _MaterialsCard({
    required this.materials,
    required this.included,
    required this.onToggleIncluded,
    required this.onEdit,
  });
  final List<MaterialLine> materials;

  /// Whether materials are billed in the quote. When false the list is shown
  /// for reference but dimmed, and the price excludes it.
  final bool included;
  final ValueChanged<bool> onToggleIncluded;
  final void Function(int index, MaterialLine edited) onEdit;

  @override
  State<_MaterialsCard> createState() => _MaterialsCardState();
}

class _MaterialsCardState extends State<_MaterialsCard> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final materials = widget.materials;
    final anyLive = materials.any((m) => m.isLivePriced);

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tappable header that folds the list away.
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(Rd.medium),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Sp.s2),
              child: Row(
                children: [
                  Expanded(
                    child: LabelText.s(
                      '${l10n.estimateMaterials} · ${materials.length}',
                      uppercase: true,
                    ),
                  ),
                  if (anyLive) ...[
                    Icon(
                      AppIcons.verified,
                      size: 13,
                      color: context.portal.accent,
                    ),
                    const SizedBox(width: Sp.s4),
                    LabelText.s(
                      l10n.estimateLivePrices,
                      color: context.portal.accent,
                    ),
                    const SizedBox(width: Sp.s8),
                  ],
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      AppIcons.chevronDown,
                      size: 18,
                      color: context.colors.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Bill-or-not switch: turn materials off for a labor-only quote.
          Row(
            children: [
              Expanded(
                child: BodyText.s(
                  l10n.estimateIncludeMaterials,
                  muted: !widget.included,
                ),
              ),
              Switch(
                value: widget.included,
                onChanged: widget.onToggleIncluded,
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _expanded
                ? AnimatedOpacity(
                    opacity: widget.included ? 1 : 0.4,
                    duration: const Duration(milliseconds: 200),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: Sp.s4),
                        for (var k = 0; k < materials.length; k++) ...[
                          if (k > 0)
                            Divider(
                              height: Sp.s16,
                              color: context.colors.onSurface.withValues(
                                alpha: 0.06,
                              ),
                            ),
                          _MaterialRow(
                            line: materials[k],
                            onEdit: (edited) => widget.onEdit(k, edited),
                          ),
                        ],
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// One material: product thumbnail (live) or a category icon bubble, the name
/// with quantity, the store/source tag, and the price. Tapping the row opens
/// the retailer's product page when priced live; the edit affordance lets the
/// contractor override the quantity or unit price in place.
class _MaterialRow extends StatelessWidget {
  const _MaterialRow({required this.line, required this.onEdit});
  final MaterialLine line;
  final ValueChanged<MaterialLine> onEdit;

  static String fmtQty(double q) => q == q.roundToDouble()
      ? '${q.round()}'
      : q.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');

  Future<void> _edit(BuildContext context) async {
    final result = await _EditMaterialSheet.show(context, line);
    if (result != null) onEdit(result);
  }

  /// Generic counting "units" the AI sometimes emits ("each", "pack") add no
  /// information next to a number — drop them so the qty reads "1", not
  /// "1 each". Real measures (gal, qt, lb, ft) are kept.
  static const _genericUnits = {
    'each',
    'ea',
    'unit',
    'units',
    'pack',
    'pc',
    'pcs',
    'piece',
    'pieces',
    'count',
    'ct',
  };

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    final unit = line.unit?.trim();
    final keepUnit =
        unit != null &&
        unit.isNotEmpty &&
        !_genericUnits.contains(
          unit.toLowerCase(),
        );
    final qty = line.quantity == null
        ? null
        : '${fmtQty(line.quantity!)}${keepUnit ? ' $unit' : ''}';

    final thumb = Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Rd.medium),
        border: Border.all(
          color: context.colors.onSurface.withValues(alpha: 0.08),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: (line.thumbnail != null && line.thumbnail!.isNotEmpty)
          ? Image.network(
              line.thumbnail!,
              fit: BoxFit.cover,
              loadingBuilder: (_, child, progress) => progress == null
                  ? child
                  : ColoredBox(
                      color: context.portal.accentSoft,
                      child: const Center(
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
              errorBuilder: (_, _, _) => _IconThumb(name: line.name),
            )
          : _IconThumb(name: line.name),
    );

    final row = Row(
      children: [
        thumb,
        const SizedBox(width: Sp.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BodyText.m(line.name, maxLines: 2),
              const SizedBox(height: Sp.s2),
              Row(
                children: [
                  if (qty != null) ...[
                    LabelText.s(qty, color: portal.accent),
                    const SizedBox(width: Sp.s6),
                    Text(
                      '·',
                      style: TextStyle(
                        color: context.colors.onSurface.withValues(alpha: 0.3),
                      ),
                    ),
                    const SizedBox(width: Sp.s6),
                  ],
                  Flexible(child: _SourceTag(line: line)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: Sp.s8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Line total (qty × unit) is the headline number — that's what the
              // material actually costs on this job.
              TitleText.s(
                line.lineTotal > 0
                    ? Fmt.moneyCents(line.lineTotal)
                    : (line.unitPrice == null
                          ? '—'
                          : Fmt.moneyCents(line.unitPrice!)),
                maxLines: 1,
              ),
              // Show the per-unit price underneath only when buying more than one,
              // labelled so it never reads as a struck-through "before" price.
              if (line.lineTotal > 0 &&
                  line.unitPrice != null &&
                  (line.quantity ?? 1) != 1)
                BodyText.s(
                  '${Fmt.moneyCents(line.unitPrice!)} ${context.l10n.estimateEach}',
                  muted: true,
                  maxLines: 1,
                ),
            ],
          ),
        ),
        const SizedBox(width: Sp.s2),
        // Inline edit affordance — override qty / unit price in place.
        IconButton(
          onPressed: () => unawaited(_edit(context)),
          icon: Icon(
            AppIcons.edit,
            size: 16,
            color: context.colors.onSurface.withValues(alpha: 0.5),
          ),
          visualDensity: VisualDensity.compact,
          tooltip: context.l10n.commonEdit,
        ),
      ],
    );

    final url = line.productUrl;
    if (url == null) return row;
    return InkWell(
      borderRadius: BorderRadius.circular(Rd.medium),
      onTap: () => unawaited(ContactActions.openUrl(url)),
      child: row,
    );
  }
}

/// Bottom sheet to override a material's quantity and unit price. Returns the
/// edited [MaterialLine] (or null if dismissed). The price field is prefilled
/// from the live/AI value so the contractor tweaks rather than retypes.
class _EditMaterialSheet extends StatefulWidget {
  const _EditMaterialSheet({required this.line});
  final MaterialLine line;

  static Future<MaterialLine?> show(BuildContext context, MaterialLine line) {
    return showModalBottomSheet<MaterialLine>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _EditMaterialSheet(line: line),
    );
  }

  @override
  State<_EditMaterialSheet> createState() => _EditMaterialSheetState();
}

class _EditMaterialSheetState extends State<_EditMaterialSheet> {
  late final TextEditingController _qty = TextEditingController(
    text: widget.line.quantity == null
        ? ''
        : _MaterialRow.fmtQty(widget.line.quantity!),
  );
  late final TextEditingController _price = TextEditingController(
    text: widget.line.unitPrice == null
        ? ''
        : widget.line.unitPrice!.toStringAsFixed(2),
  );

  @override
  void dispose() {
    _qty.dispose();
    _price.dispose();
    super.dispose();
  }

  void _save() {
    final qty = double.tryParse(_qty.text.trim().replaceAll(',', '.'));
    final price = double.tryParse(_price.text.trim().replaceAll(',', '.'));
    Navigator.of(context).pop(
      widget.line.copyWith(quantity: qty, unitPrice: price),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(Sp.s20, Sp.s20, Sp.s20, Sp.s20 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabelText.s(l10n.estimateEditMaterial, uppercase: true),
          const SizedBox(height: Sp.s4),
          TitleText.s(widget.line.name),
          const SizedBox(height: Sp.s16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _qty,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.estimateQuantity,
                    suffixText: widget.line.unit,
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: Sp.s12),
              Expanded(
                child: TextField(
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.estimateUnitPrice,
                    prefixText: r'$ ',
                    isDense: true,
                  ),
                  onSubmitted: (_) => _save(),
                ),
              ),
            ],
          ),
          const SizedBox(height: Sp.s20),
          FilledButton(
            onPressed: _save,
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
  }
}

/// Fallback thumbnail when no product image: a per-material category icon
/// (derived from the material name) on accent-soft — so each row reads as a
/// distinct item, never a flat repeated placeholder.
class _IconThumb extends StatelessWidget {
  const _IconThumb({required this.name});
  final String name;

  static IconData _iconFor(String raw) {
    final n = raw.toLowerCase();
    bool has(List<String> ws) => ws.any(n.contains);
    if (has(['paint', 'primer', 'roller', 'brush', 'stain', 'caulk', 'tape'])) {
      return AppIcons.matPaint;
    }
    if (has([
      'pipe',
      'faucet',
      'valve',
      'supply line',
      'putty',
      'plumb',
      'drain',
      'fitting',
      'hose',
      'seal',
      'ptfe',
      'teflon',
    ])) {
      return AppIcons.matPlumbing;
    }
    if (has([
      'wire',
      'electric',
      'outlet',
      'switch',
      'breaker',
      'conduit',
      'bulb',
      'fixture',
      'voltage',
      'connector',
      'nut',
    ])) {
      return AppIcons.matElectrical;
    }
    if (has(['lumber', 'board', 'plywood', 'stud', '2x4', 'beam', 'wood'])) {
      return AppIcons.matLumber;
    }
    if (has([
      'screw',
      'nail',
      'bolt',
      'anchor',
      'bracket',
      'fastener',
      'hinge',
    ])) {
      return AppIcons.matFasteners;
    }
    if (has(['clean', 'rag', 'sponge', 'soap', 'degreaser', 'cloth'])) {
      return AppIcons.matCleaning;
    }
    if (has(['saw', 'drill', 'hammer', 'blade', 'tool', 'bit'])) {
      return AppIcons.matWood;
    }
    return AppIcons.matGeneric;
  }

  @override
  Widget build(BuildContext context) => Container(
    color: context.portal.accentSoft,
    alignment: Alignment.center,
    child: Icon(
      _iconFor(name),
      size: 22,
      color: context.portal.accentStrong,
    ),
  );
}

class _SourceTag extends StatelessWidget {
  const _SourceTag({required this.line});
  final MaterialLine line;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final store = line.storeLabel;
    final label = line.isLivePriced && store != null
        ? store
        : l10n.estimateApproxPrice;
    final color = line.isLivePriced
        ? context.portal.accentStrong
        : context.colors.onSurface.withValues(alpha: 0.45);
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.textStyles.labelSmall?.copyWith(color: color),
      ),
    );
  }
}

/// A soft hint under the materials list when prices are AI-estimated rather
/// than pulled live — sets the contractor's expectation to verify at supply.
class _ApproxPriceNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final muted = context.colors.onSurface.withValues(alpha: 0.55);
    return Row(
      children: [
        Icon(AppIcons.sparkle, size: 13, color: muted),
        const SizedBox(width: Sp.s6),
        Expanded(
          child: Text(
            context.l10n.estimateApproxNote,
            style: context.textStyles.labelSmall?.copyWith(color: muted),
          ),
        ),
      ],
    );
  }
}

/// Shown in place of the materials list when the AI itemized no materials —
/// a labor-only job. Keeps the breakdown honest instead of leaving a gap.
class _LaborOnlyNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SectionCard(
      tonal: true,
      child: Row(
        children: [
          Icon(AppIcons.timer, size: 18, color: context.portal.accent),
          const SizedBox(width: Sp.s10),
          Expanded(child: BodyText.s(context.l10n.estimatorLaborOnly)),
        ],
      ),
    );
  }
}

/// A dimmed, blurred-feel overlay with a spinner shown while the estimate is
/// being refined or saved — so the screen never reads as frozen.
class _BusyOverlay extends StatelessWidget {
  const _BusyOverlay({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.surface.withValues(alpha: 0.72),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: context.portal.accent,
              ),
            ),
            const SizedBox(height: Sp.s12),
            LabelText.s(label, uppercase: true),
          ],
        ),
      ),
    );
  }
}

/// Interactive clarifications: the AI's questions, each with an answer field.
/// Answering and tapping "Refine estimate" re-runs the estimator with the
/// combined answers so the contractor converges to a priced estimate in place.
class _Clarifications extends StatefulWidget {
  const _Clarifications({
    required this.items,
    required this.busy,
    required this.onRefine,
  });
  final List<String> items;
  final bool busy;
  final ValueChanged<String> onRefine;

  @override
  State<_Clarifications> createState() => _ClarificationsState();
}

class _ClarificationsState extends State<_Clarifications> {
  late final List<TextEditingController> _answers = [
    for (final _ in widget.items) TextEditingController(),
  ];

  @override
  void dispose() {
    for (final c in _answers) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    final combined = [
      for (var i = 0; i < widget.items.length; i++)
        if (_answers[i].text.trim().isNotEmpty)
          '${widget.items[i]} ${_answers[i].text.trim()}',
    ].join(' • ');
    if (combined.isNotEmpty) widget.onRefine(combined);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(AppIcons.sparkleFill, size: 16, color: context.portal.accent),
            const SizedBox(width: Sp.s6),
            LabelText.s(l10n.estimatorClarifyTitle, uppercase: true),
          ],
        ),
        const SizedBox(height: Sp.s12),
        for (var i = 0; i < widget.items.length; i++) ...[
          BodyText.m(widget.items[i]),
          const SizedBox(height: Sp.s6),
          TextField(
            controller: _answers[i],
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              isDense: true,
              hintText: l10n.estimatorYourAnswer,
            ),
          ),
          const SizedBox(height: Sp.s14),
        ],
        const SizedBox(height: Sp.s4),
        FilledButton.icon(
          onPressed: widget.busy ? null : _submit,
          icon: widget.busy
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(AppIcons.sparkle, size: 18),
          label: Text(l10n.estimatorRefine),
        ),
      ],
    );
  }
}

/// A quote taken back into the job form, to be saved as that job's estimate
/// when the job is saved.
class EstimateForJob {
  const EstimateForJob({
    required this.draft,
    required this.laborTotal,
    required this.materialsTotal,
    required this.markupPct,
    required this.priceMin,
    required this.priceMax,
  });

  final EstimateDraft draft;
  final double laborTotal;
  final double materialsTotal;
  final double markupPct;
  final double priceMin;
  final double priceMax;
}
