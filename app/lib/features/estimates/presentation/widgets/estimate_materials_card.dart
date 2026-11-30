import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/features/ai_estimator/domain/estimate_draft.dart';

/// The organized material list a contractor sees on a saved estimate. Mirrors
/// the estimator draft's materials card (same qty/source-tag/price layout) so
/// the experience is identical at generation time and on reopen. When
/// [editable] is true each row can be edited (quantity / unit price) or removed
/// — the parent recomputes totals and persists. This list is contractor-only:
/// the client-facing PDF / web view never shows individual material prices,
/// only the combined total.
class EstimateMaterialsCard extends StatelessWidget {
  const EstimateMaterialsCard({
    required this.materials,
    this.editable = false,
    this.onEdit,
    this.onRemove,
    super.key,
  });

  final List<MaterialLine> materials;
  final bool editable;

  /// Called with the row index when the contractor taps to edit a row.
  final void Function(int index)? onEdit;

  /// Called with the row index when the contractor removes a row.
  final void Function(int index)? onRemove;

  @override
  Widget build(BuildContext context) {
    if (materials.isEmpty) return const SizedBox.shrink();
    final muted = context.colors.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.all(Sp.s16),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(Rd.large),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(AppIcons.quote, size: 18),
              const SizedBox(width: Sp.s8),
              Expanded(child: LabelText.m(context.l10n.estimateMaterials)),
              LabelText.s('${materials.length}', color: muted),
            ],
          ),
          const SizedBox(height: Sp.s12),
          for (var i = 0; i < materials.length; i++)
            _MaterialRow(
              line: materials[i],
              editable: editable,
              onEdit: onEdit == null ? null : () => onEdit!(i),
              onRemove: onRemove == null ? null : () => onRemove!(i),
            ),
        ],
      ),
    );
  }
}

class _MaterialRow extends StatelessWidget {
  const _MaterialRow({
    required this.line,
    required this.editable,
    this.onEdit,
    this.onRemove,
  });

  final MaterialLine line;
  final bool editable;
  final VoidCallback? onEdit;
  final VoidCallback? onRemove;

  static String fmtQty(double q) => q == q.roundToDouble()
      ? '${q.round()}'
      : q.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');

  // Generic counting "units" add no information next to a number ("1 each").
  static const _genericUnits = {
    'each', 'ea', 'unit', 'units', 'pack', 'pc', 'pcs', 'piece', 'pieces',
    'count', 'ct',
  };

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    final muted = context.colors.onSurfaceVariant;
    final unit = line.unit?.trim();
    final keepUnit = unit != null &&
        unit.isNotEmpty &&
        !_genericUnits.contains(unit.toLowerCase());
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
              errorBuilder: (_, _, _) => _iconThumb(context),
            )
          : _iconThumb(context),
    );

    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: Sp.s6),
      child: Row(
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
                          color:
                              context.colors.onSurface.withValues(alpha: 0.3),
                        ),
                      ),
                      const SizedBox(width: Sp.s6),
                    ],
                    Flexible(child: _sourceTag(context)),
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
                TitleText.s(
                  line.lineTotal > 0
                      ? Fmt.moneyCents(line.lineTotal)
                      : (line.unitPrice == null
                          ? '—'
                          : Fmt.moneyCents(line.unitPrice!)),
                  maxLines: 1,
                ),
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
          if (editable) ...[
            const SizedBox(width: Sp.s2),
            if (onEdit != null)
              IconButton(
                onPressed: onEdit,
                icon: Icon(AppIcons.edit, size: 16, color: muted),
                visualDensity: VisualDensity.compact,
                tooltip: context.l10n.commonEdit,
              ),
            if (onRemove != null)
              IconButton(
                onPressed: onRemove,
                icon: Icon(AppIcons.close, size: 16, color: muted),
                visualDensity: VisualDensity.compact,
                tooltip: context.l10n.commonDelete,
              ),
          ],
        ],
      ),
    );
    return row;
  }

  Widget _iconThumb(BuildContext context) => ColoredBox(
        color: context.portal.accentSoft,
        child: Icon(
          AppIcons.quote,
          size: 20,
          color: context.portal.accent,
        ),
      );

  Widget _sourceTag(BuildContext context) {
    final store = line.storeLabel;
    final label = store ?? context.l10n.estimateApproxPrice;
    final live = line.isLivePriced && store != null;
    final color =
        live ? context.portal.accent : context.colors.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Sp.s6, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(Rd.small),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.textStyles.labelSmall?.copyWith(color: color),
      ),
    );
  }
}

/// Bottom sheet to override a saved material's quantity and unit price. Returns
/// the edited [MaterialLine] (or null if dismissed). Mirrors the estimator
/// draft's edit sheet so editing feels identical at generation and on reopen.
class EditMaterialSheet extends StatefulWidget {
  const EditMaterialSheet({required this.line, super.key});
  final MaterialLine line;

  static Future<MaterialLine?> show(BuildContext context, MaterialLine line) {
    return showModalBottomSheet<MaterialLine>(
      context: context,
      isScrollControlled: true,
      builder: (_) => EditMaterialSheet(line: line),
    );
  }

  @override
  State<EditMaterialSheet> createState() => _EditMaterialSheetState();
}

class _EditMaterialSheetState extends State<EditMaterialSheet> {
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
    Navigator.of(context).pop(widget.line.copyWith(quantity: qty, unitPrice: price));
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
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: l10n.estimateQuantity,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: Sp.s12),
              Expanded(
                child: TextField(
                  controller: _price,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: l10n.estimateUnitPrice,
                    prefixText: r'$',
                    border: const OutlineInputBorder(),
                  ),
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
