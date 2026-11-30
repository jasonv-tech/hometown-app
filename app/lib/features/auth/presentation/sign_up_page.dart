import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/config/app_links.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/forms/fields/app_email_field.dart';
import 'package:hometown_workforce/core/forms/fields/app_phone_field.dart';
import 'package:hometown_workforce/core/forms/fields/country_codes.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/app_text_field.dart';
import 'package:hometown_workforce/features/auth/data/auth_controller.dart';
import 'package:hometown_workforce/features/auth/presentation/auth_divider.dart';
import 'package:hometown_workforce/features/auth/presentation/social_auth_buttons.dart';
import 'package:url_launcher/url_launcher.dart';

/// Email sign-up. The role comes from the active surface, so a contractor also
/// supplies a business name (required by the backend). On success the router
/// redirects home.
class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key});

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _business = TextEditingController();
  Country _country = Countries.us;
  bool _busy = false;

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _business.dispose();
    super.dispose();
  }

  /// Whether the required fields are filled and the password is long enough,
  /// so the submit button reflects readiness instead of silently doing nothing.
  bool _canSubmit(UserRole role) =>
      _first.text.trim().isNotEmpty &&
      _email.text.trim().isNotEmpty &&
      _phone.text.trim().isNotEmpty &&
      _password.text.length >= 8 &&
      (role != UserRole.contractor || _business.text.trim().isNotEmpty);

  Future<void> _submit(UserRole role) async {
    if (_busy || !_canSubmit(role)) return;

    setState(() => _busy = true);
    final result = await ref
        .read(authProvider.notifier)
        .register(
          firstName: _first.text.trim(),
          lastName: _last.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
          phone: PhoneValue.e164(_country, _phone.text),
          role: role,
          businessName: role == UserRole.contractor
              ? _business.text.trim()
              : null,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold(
      (_) => context.go(
        role == UserRole.contractor ? AppRoutes.dash.path : AppRoutes.home.path,
      ),
      (f) => AppSnackBar.show(context, f.localized(context.l10n), isError: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final role = ref.watch(activeSurfaceProvider);
    final isContractor = role == UserRole.contractor;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.authCreateAccount)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Sp.s24, Sp.s16, Sp.s24, Sp.s24),
          children: [
            DisplayText.s(l10n.authCreateAccountTitle),
            const SizedBox(height: Sp.s6),
            BodyText.m(l10n.authCreateAccountSub, muted: true),
            const SizedBox(height: Sp.s24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    label: l10n.authFirstName,
                    controller: _first,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: Sp.s12),
                Expanded(
                  child: AppTextField(
                    label: l10n.authLastName,
                    controller: _last,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Sp.s14),
            if (isContractor) ...[
              AppTextField(
                label: l10n.authBusinessName,
                controller: _business,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: Sp.s14),
            ],
            AppEmailField(
              label: l10n.authEmail,
              controller: _email,
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: Sp.s14),
            AppPhoneField(
              label: l10n.authPhone,
              controller: _phone,
              onCountryChanged: (c) => _country = c,
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: Sp.s14),
            AppTextField(
              label: l10n.authPassword,
              controller: _password,
              hint: l10n.authPasswordHint,
              textCapitalization: TextCapitalization.none,
              textInputAction: TextInputAction.done,
              obscureText: true,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(role),
            ),
            const SizedBox(height: Sp.s6),
            BodyText.s(l10n.authPasswordRule, muted: true),
            const SizedBox(height: Sp.s16),
            const _LegalConsentNotice(),
            const SizedBox(height: Sp.s16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed:
                    (_busy || !_canSubmit(role)) ? null : () => _submit(role),
                child: _busy
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.authCreateAccount),
              ),
            ),
            const SizedBox(height: Sp.s20),
            const AuthDivider(),
            const SizedBox(height: Sp.s16),
            const SocialAuthButtons(),
            const SizedBox(height: Sp.s16),
            Center(
              child: TextButton(
                onPressed: () => context.pop(),
                child: Text(l10n.authHaveAccount),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Store-required consent caption: agreeing to Terms + Privacy by signing up.
class _LegalConsentNotice extends StatelessWidget {
  const _LegalConsentNotice();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = context.colors.onSurface.withValues(alpha: 0.6);
    final linkStyle = context.textStyles.bodySmall?.copyWith(
      color: context.portal.accent,
      decoration: TextDecoration.underline,
      decorationColor: context.portal.accent,
    );
    return Text.rich(
      TextSpan(
        style: context.textStyles.bodySmall?.copyWith(color: muted),
        children: [
          TextSpan(text: '${l10n.authAgreeNotice} '),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: GestureDetector(
              onTap: () =>
                  unawaited(launchUrl(Uri.parse(AppLinks.termsOfService))),
              child: Text(
                l10n.legalTerms,
                style: context.textStyles.bodySmall?.merge(linkStyle),
              ),
            ),
          ),
          const TextSpan(text: ' · '),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: GestureDetector(
              onTap: () =>
                  unawaited(launchUrl(Uri.parse(AppLinks.privacyPolicy))),
              child: Text(
                l10n.legalPrivacy,
                style: context.textStyles.bodySmall?.merge(linkStyle),
              ),
            ),
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
