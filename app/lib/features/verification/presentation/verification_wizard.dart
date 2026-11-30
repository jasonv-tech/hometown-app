import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/premium_gate.dart';
import 'package:hometown_workforce/features/verification/data/verification_repository.dart';
import 'package:hometown_workforce/features/verification/presentation/steps/agreement_step.dart';
import 'package:hometown_workforce/features/verification/presentation/steps/business_info_step.dart';
import 'package:hometown_workforce/features/verification/presentation/steps/identity_step.dart';
import 'package:hometown_workforce/features/verification/presentation/steps/portfolio_step.dart';
import 'package:hometown_workforce/features/verification/presentation/steps/submitted_step.dart';
import 'package:hometown_workforce/features/verification/presentation/steps/verification_draft.dart';

/// The contractor verification (KYC) wizard. Expects route '/verification'.
/// Gated behind Tier 1; a 5-step PageView with progress dots.
class VerificationWizard extends ConsumerStatefulWidget {
  const VerificationWizard({
    super.key,
    @visibleForTesting this.initialDraft,
    @visibleForTesting this.initialIndex = 0,
  });

  final VerificationDraft? initialDraft;
  final int initialIndex;

  @override
  ConsumerState<VerificationWizard> createState() => _VerificationWizardState();
}

class _VerificationWizardState extends ConsumerState<VerificationWizard> {
  static const _stepCount = 5;

  late final VerificationDraft _draft =
      widget.initialDraft ?? VerificationDraft();
  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;
  bool _submitting = false;
  Failure? _submitError;

  @override
  void initState() {
    super.initState();
    _draft.addListener(_onDraftChanged);
  }

  @override
  void dispose() {
    _draft
      ..removeListener(_onDraftChanged)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onDraftChanged() {
    if (mounted) setState(() {});
  }

  void _goTo(int index) {
    setState(() => _index = index);
    unawaited(
      _controller.animateToPage(
        index,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      ),
    );
  }

  bool get _canAdvance => switch (_index) {
    0 => _draft.businessInfoComplete,
    1 => _draft.identityComplete,
    2 => true, // portfolio is optional / skippable
    3 => _draft.agreementComplete,
    _ => false,
  };

  Future<void> _next() async {
    if (_index == 3) {
      await _submit();
      return;
    }
    if (_index < _stepCount - 1) _goTo(_index + 1);
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _submitError = null;
    });
    final result = await ref
        .read(verificationRepositoryProvider)
        .submit(
          businessName: _draft.businessName.trim(),
          ein: _draft.ein.trim().isEmpty ? null : _draft.ein.trim(),
          serviceAreaZip: _draft.serviceAreaZip.trim(),
          serviceRadiusMi: _draft.serviceRadiusMi,
          idFrontPath: _draft.idFrontPath!,
          idBackPath: _draft.idBackPath!,
          selfiePath: _draft.selfiePath!,
          portfolioPaths: _draft.portfolioPaths,
          agreed: _draft.agreementComplete,
        );
    if (!mounted) return;
    switch (result) {
      case Success():
        setState(() => _submitting = false);
        _goTo(_stepCount - 1);
      case Fail(:final failure):
        setState(() {
          _submitting = false;
          _submitError = failure;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Verification only requires a signed-in account — NOT a paid tier. Being
    // trusted/hireable belongs to the free marketplace (the contractor profile,
    // referrals and search are all signedIn-gated too); a pro must never have
    // to pay to become approved/hireable. Paid tiers gate productivity tools
    // (estimator, receipts, mileage) and the business phone line — not trust.
    final gate = gateReasonFor(ref, GateTier.signedIn);
    if (gate != GateReason.unlocked) {
      return _LockedView(title: l10n.verifyTitle, reason: gate);
    }

    final onSubmitted = _index == _stepCount - 1;

    return AppPageScaffold(
      title: l10n.verifyTitle,
      scrollable: false,
      body: Column(
        children: [
          _ProgressDots(count: _stepCount, index: _index),
          const SizedBox(height: Sp.s16),
          Expanded(
            child: PageView(
              controller: _controller,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                BusinessInfoStep(draft: _draft),
                IdentityStep(draft: _draft),
                PortfolioStep(draft: _draft),
                AgreementStep(draft: _draft),
                const SubmittedStep(),
              ],
            ),
          ),
          if (_index == 3 && _submitError != null)
            _SubmitErrorBanner(failure: _submitError!),
          if (!onSubmitted)
            _Footer(
              index: _index,
              canAdvance: _canAdvance && !_submitting,
              isPortfolio: _index == 2,
              isFinal: _index == 3,
              isRetry: _index == 3 && _submitError != null,
              onBack: _index == 0 ? null : () => _goTo(_index - 1),
              onSkip: () => _goTo(_index + 1),
              onNext: _next,
            ),
        ],
      ),
    );
  }
}

class _SubmitErrorBanner extends StatelessWidget {
  const _SubmitErrorBanner({required this.failure});

  final Failure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: Sp.s12),
      padding: const EdgeInsets.all(Sp.s12),
      decoration: BoxDecoration(
        color: context.colors.errorContainer,
        borderRadius: BorderRadius.circular(Rd.medium),
      ),
      child: Row(
        children: [
          Icon(AppIcons.warning, color: context.colors.onErrorContainer),
          const SizedBox(width: Sp.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BodyText.m(
                  l10n.verifySubmitFailed,
                  color: context.colors.onErrorContainer,
                ),
                BodyText.s(
                  failure.localized(l10n),
                  color: context.colors.onErrorContainer,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.index,
    required this.canAdvance,
    required this.isPortfolio,
    required this.isFinal,
    required this.isRetry,
    required this.onBack,
    required this.onSkip,
    required this.onNext,
  });

  final int index;
  final bool canAdvance;
  final bool isPortfolio;
  final bool isFinal;
  final bool isRetry;
  final VoidCallback? onBack;
  final VoidCallback onSkip;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: Sp.s12),
      child: Row(
        children: [
          if (onBack != null)
            Expanded(
              child: OutlinedButton(
                onPressed: onBack,
                child: Text(
                  l10n.commonBack,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          if (onBack != null) const SizedBox(width: Sp.s12),
          if (isPortfolio)
            Expanded(
              child: OutlinedButton(
                onPressed: onSkip,
                child: Text(
                  l10n.commonSkip,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          if (isPortfolio) const SizedBox(width: Sp.s12),
          Expanded(
            child: FilledButton(
              onPressed: canAdvance ? onNext : null,
              child: Text(
                isRetry
                    ? l10n.commonRetry
                    : isFinal
                    ? l10n.verifySubmit
                    : l10n.commonNext,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressDots extends StatelessWidget {
  const _ProgressDots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: Sp.s4),
            width: i == index ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i <= index
                  ? portal.accent
                  : context.colors.onSurface.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(Rd.pill),
            ),
          ),
      ],
    );
  }
}

class _LockedView extends StatelessWidget {
  const _LockedView({required this.title, required this.reason});

  final String title;
  final GateReason reason;

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      title: title,
      body: PremiumTeaser(reason: reason, next: AppRoutes.verification.path),
    );
  }
}
