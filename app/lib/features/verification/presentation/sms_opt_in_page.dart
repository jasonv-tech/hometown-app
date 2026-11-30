import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/config/app_links.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/features/verification/data/verification_repository.dart';
import 'package:url_launcher/url_launcher.dart';

/// The standalone SMS opt-in form for 10DLC campaign verification.
///
/// It deliberately shows all three things Telnyx requires ON ONE SCREEN:
///   1. a phone number field,
///   2. a consent checkbox that is UNCHECKED by default and optional, and
///   3. the full SMS opt-in disclosure (brand, message types, frequency,
///      "Message and Data Rates may apply", STOP/HELP, no third-party sharing),
///   plus links to the Terms of Service and Privacy Policy.
///
/// This is the screen captured for the carrier opt-in workflow evidence.
class SmsOptInPage extends ConsumerStatefulWidget {
  const SmsOptInPage({super.key, this.demo = false});

  /// When true, pre-fills a sample number + ticks consent so the completed form
  /// can be captured as carrier (10DLC) opt-in evidence. Off in normal use.
  final bool demo;

  @override
  ConsumerState<SmsOptInPage> createState() => _SmsOptInPageState();
}

class _SmsOptInPageState extends ConsumerState<SmsOptInPage> {
  final _phone = TextEditingController();
  // Unchecked by default — consent must be an explicit, opt-in action.
  bool _consent = false;
  bool _submitted = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.demo) {
      _phone.text = '(312) 555-0142';
      _consent = true;
    }
  }

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  bool get _canSubmit => _consent && _phone.text.trim().length >= 10;

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (widget.demo) {
      // Evidence-capture mode: never persist the sample number as consent.
      setState(() => _submitted = true);
      AppSnackBar.success(context, context.l10n.smsOptInDone);
      return;
    }
    setState(() => _loading = true);
    final result = await ref
        .read(verificationRepositoryProvider)
        .smsOptIn(phone: _phone.text.trim(), consent: true);
    if (!mounted) return;
    setState(() => _loading = false);
    switch (result) {
      case Success():
        setState(() => _submitted = true);
        AppSnackBar.success(context, context.l10n.smsOptInDone);
      case Fail():
        AppSnackBar.show(context, context.l10n.smsOptInError, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = context.colors.onSurfaceVariant;
    return AppPageScaffold(
      title: l10n.smsOptInTitle,
      // Explicit back/close: this screen is OPTIONAL and reached on demand, so
      // the user can always leave. Pops normally, or falls back to settings
      // when opened directly with no back-stack.
      leading: IconButton(
        icon: const Icon(AppIcons.back),
        tooltip: l10n.commonBack,
        onPressed: () => Navigator.of(context).canPop()
            ? Navigator.of(context).pop()
            : context.go(AppRoutes.settings.path),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BodyText.m(l10n.smsOptInIntro, muted: true),
          const SizedBox(height: Sp.s24),

          // 1) Phone number field.
          LabelText.s(l10n.smsOptInPhoneLabel, uppercase: true),
          const SizedBox(height: Sp.s6),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9()+\-\s]')),
            ],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: l10n.smsOptInPhoneHint,
              prefixIcon: const Icon(Icons.phone_outlined),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: Sp.s20),

          // 2) Consent checkbox (unchecked by default) + 3) full disclosure,
          // shown in full right next to the box — never hidden behind a modal,
          // per carrier (10DLC) opt-in requirements.
          InkWell(
            onTap: () => setState(() => _consent = !_consent),
            borderRadius: BorderRadius.circular(Rd.large),
            child: Container(
              padding: const EdgeInsets.fromLTRB(Sp.s8, Sp.s12, Sp.s16, Sp.s16),
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(Rd.large),
                border: Border.all(
                  color: _consent
                      ? context.portal.accent
                      : context.colors.outline,
                  width: _consent ? 1.5 : 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: _consent,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    onChanged: (v) => setState(() => _consent = v ?? false),
                  ),
                  const SizedBox(width: Sp.s10),
                  Expanded(
                    child: Text(
                      l10n.smsOptInConsent,
                      style: context.textStyles.bodyMedium?.copyWith(
                        height: 1.45,
                        color: context.colors.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Sp.s16),

          // Terms / Privacy links (not buried in T&Cs — shown right here).
          Wrap(
            spacing: Sp.s4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              GestureDetector(
                onTap: () => unawaited(_open(AppLinks.termsOfService)),
                child: BodyText.s(l10n.smsOptInTerms,
                    color: context.portal.accent),
              ),
              const BodyText.s('·', muted: true),
              GestureDetector(
                onTap: () => unawaited(_open(AppLinks.privacyPolicy)),
                child: BodyText.s(l10n.smsOptInPrivacy,
                    color: context.portal.accent),
              ),
            ],
          ),
          const SizedBox(height: Sp.s32),

          if (_submitted)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(Sp.s14),
              decoration: BoxDecoration(
                color: context.portal.accentSoft,
                borderRadius: BorderRadius.circular(Rd.large),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle,
                      color: context.portal.accentStrong, size: 22),
                  const SizedBox(width: Sp.s10),
                  Expanded(
                    child: BodyText.m(l10n.smsOptInDone,
                        color: context.portal.accentStrong),
                  ),
                ],
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _canSubmit && !_loading ? _submit : null,
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.smsOptInSubmit),
              ),
            ),
          const SizedBox(height: Sp.s12),
          Center(
            child: BodyText.s(
              'Hometown Workforce',
              color: muted,
            ),
          ),
        ],
      ),
    );
  }
}
