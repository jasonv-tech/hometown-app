import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/app_text_field.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/core/widgets/skeleton_loader.dart';
import 'package:hometown_workforce/features/settings/data/service_requests_repository.dart';

/// "Propose a service": a pro asks Hometown to price a service it does not
/// list yet, by name, trade, how it is counted and where, and sees the answers
/// to the ones asked before.
class ProposeServicePage extends ConsumerWidget {
  const ProposeServicePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final form = ref.watch(serviceRequestFormProvider);
    return AppPageScaffold(
      title: l10n.proposeServiceTitle,
      body: form.when(
        loading: () => const Column(children: [SkeletonCard(), SkeletonCard()]),
        error: (e, _) => BodyText.m(l10n.proposeServiceLoadFailed, muted: true),
        data: (data) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BodyText.m(l10n.proposeServiceIntro, muted: true),
            const SizedBox(height: Sp.s16),
            _ProposalForm(form: data),
            if (data.mine.isNotEmpty) ...[
              const SizedBox(height: Sp.s24),
              _Mine(requests: data.mine),
            ],
          ],
        ),
      ),
    );
  }
}

/// How a service can be counted, as the server names it.
const _units = ['job', 'hour', 'each', 'room', 'sq_ft', 'linear_foot'];

String _unitLabel(AppLocalizations l10n, String unit) => switch (unit) {
  'hour' => l10n.proposeServiceUnitHour,
  'each' => l10n.proposeServiceUnitEach,
  'room' => l10n.proposeServiceUnitRoom,
  'sq_ft' => l10n.proposeServiceUnitSqFt,
  'linear_foot' => l10n.proposeServiceUnitLinearFoot,
  _ => l10n.proposeServiceUnitJob,
};

class _ProposalForm extends ConsumerStatefulWidget {
  const _ProposalForm({required this.form});
  final ServiceRequestForm form;

  @override
  ConsumerState<_ProposalForm> createState() => _ProposalFormState();
}

class _ProposalFormState extends ConsumerState<_ProposalForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  String? _specialty;
  String _unit = 'job';
  late final Set<String> _regions = {
    ?(widget.form.home ??
        (widget.form.regions.length == 1 ? widget.form.regions.first : null)),
  };
  bool _sending = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = context.l10n;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_regions.isEmpty) {
      AppSnackBar.show(
        context,
        l10n.proposeServiceRegionsRequired,
        isError: true,
      );
      return;
    }
    setState(() => _sending = true);
    final result = await ref
        .read(serviceRequestsRepositoryProvider)
        .propose(
          name: _name.text.trim(),
          specialtySlug: _specialty!,
          pricedBy: _unit,
          regions: _regions.toList(),
        );
    if (!mounted) return;
    setState(() => _sending = false);
    switch (result) {
      case Success():
        AppSnackBar.success(context, l10n.proposeServiceSent);
        _name.clear();
        ref.invalidate(serviceRequestFormProvider);
      case Fail(failure: final f):
        AppSnackBar.show(context, f.localized(l10n), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            label: l10n.proposeServiceName,
            hint: l10n.proposeServiceNameHint,
            controller: _name,
            textInputAction: TextInputAction.next,
            validator: (v) => (v ?? '').trim().length < 3
                ? l10n.proposeServiceNameRequired
                : null,
          ),
          const SizedBox(height: Sp.s16),
          DropdownButtonFormField<String>(
            initialValue: _specialty,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.proposeServiceTrade),
            items: [
              for (final s in widget.form.specialties)
                DropdownMenuItem(value: s.slug, child: Text(s.name)),
            ],
            onChanged: (v) => setState(() => _specialty = v),
            validator: (v) =>
                v == null ? l10n.proposeServiceTradeRequired : null,
          ),
          const SizedBox(height: Sp.s16),
          DropdownButtonFormField<String>(
            initialValue: _unit,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.proposeServiceUnit),
            items: [
              for (final u in _units)
                DropdownMenuItem(value: u, child: Text(_unitLabel(l10n, u))),
            ],
            onChanged: (v) => setState(() => _unit = v ?? 'job'),
          ),
          if (widget.form.regions.length > 1) ...[
            const SizedBox(height: Sp.s16),
            LabelText.s(l10n.proposeServiceRegions, uppercase: true),
            const SizedBox(height: Sp.s8),
            Wrap(
              spacing: Sp.s8,
              runSpacing: Sp.s8,
              children: [
                for (final r in widget.form.regions)
                  FilterChip(
                    label: Text(r),
                    selected: _regions.contains(r),
                    onSelected: (on) => setState(
                      () => on ? _regions.add(r) : _regions.remove(r),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: Sp.s24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _sending ? null : () => unawaited(_send()),
              child: _sending
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.proposeServiceSend),
            ),
          ),
        ],
      ),
    );
  }
}

class _Mine extends StatelessWidget {
  const _Mine({required this.requests});
  final List<OwnServiceRequest> requests;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TitleText.s(l10n.proposeServiceMine),
          const SizedBox(height: Sp.s8),
          for (final r in requests)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Sp.s6),
              child: Row(
                children: [
                  Expanded(child: BodyText.m(r.name)),
                  BodyText.s(
                    switch (r.status) {
                      'approved' => l10n.proposeServiceApproved,
                      'rejected' => l10n.proposeServiceDeclined,
                      _ => l10n.proposeServicePending,
                    },
                    muted: true,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
