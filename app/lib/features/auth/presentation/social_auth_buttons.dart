import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/app_text_field.dart';
import 'package:hometown_workforce/features/auth/data/auth_controller.dart';
import 'package:hometown_workforce/features/auth/data/social_auth_service.dart';
import 'package:hometown_workforce/features/auth/domain/auth_user.dart';

/// What to do after a social sign-in, comparing the surface the user chose
/// with the role the backend actually returned — never pretend a consumer
/// account is a contractor.
enum SocialPostAuthAction { enterContractor, enterConsumer, completeProProfile }

/// Resolves the post-auth step: a consumer surface always lands on the
/// consumer home (a contractor account may act as consumer — dual profile),
/// while a contractor surface with a consumer account must first convert via
/// the pro-profile step instead of faking a contractor session.
SocialPostAuthAction socialPostAuthAction(UserRole surface, AuthUser user) {
  if (surface != UserRole.contractor) return SocialPostAuthAction.enterConsumer;
  return user.isContractor
      ? SocialPostAuthAction.enterContractor
      : SocialPostAuthAction.completeProProfile;
}

/// Google + Apple sign-in buttons, shared by sign-in and sign-up. Apple only
/// shows on iOS. A user cancel is silent; a real failure shows a toast.
class SocialAuthButtons extends ConsumerStatefulWidget {
  const SocialAuthButtons({super.key});

  @override
  ConsumerState<SocialAuthButtons> createState() => _SocialAuthButtonsState();
}

class _SocialAuthButtonsState extends ConsumerState<SocialAuthButtons> {
  bool _busy = false;

  Future<void> _google() async {
    if (_busy) return;
    setState(() => _busy = true);
    final res = await ref.read(socialAuthServiceProvider).google();
    if (!mounted) return;
    switch (res) {
      case Success(:final value):
        final role = ref.read(activeSurfaceProvider);
        final auth = await ref
            .read(authProvider.notifier)
            .google(value.idToken, role: role);
        await _handleAuth(auth, role);
      case Fail(:final failure):
        _showIfNotCanceled(failure.localized(context.l10n));
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _apple() async {
    if (_busy) return;
    setState(() => _busy = true);
    final res = await ref.read(socialAuthServiceProvider).apple();
    if (!mounted) return;
    switch (res) {
      case Success(:final value):
        final role = ref.read(activeSurfaceProvider);
        final auth = await ref
            .read(authProvider.notifier)
            .apple(
              identityToken: value.identityToken,
              role: role,
              authorizationCode: value.authorizationCode,
              firstName: value.firstName,
              lastName: value.lastName,
              email: value.email,
            );
        await _handleAuth(auth, role);
      case Fail(:final failure):
        _showIfNotCanceled(failure.localized(context.l10n));
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _handleAuth(Result<AuthUser> auth, UserRole surface) async {
    if (!mounted) return;
    switch (auth) {
      case Fail(:final failure):
        AppSnackBar.show(
          context,
          failure.localized(context.l10n),
          isError: true,
        );
      case Success(:final value):
        switch (socialPostAuthAction(surface, value)) {
          case SocialPostAuthAction.enterContractor:
            context.go(AppRoutes.dash.path);
          case SocialPostAuthAction.enterConsumer:
            context.go(AppRoutes.home.path);
          case SocialPostAuthAction.completeProProfile:
            await _completeProProfile();
        }
    }
  }

  Future<void> _completeProProfile() async {
    final businessName = await _BusinessNameSheet.show(context);
    if (!mounted) return;
    if (businessName == null) {
      await _fallBackToConsumer();
      return;
    }
    final result = await ref
        .read(authProvider.notifier)
        .becomeContractor(businessName);
    if (!mounted) return;
    switch (result) {
      case Success():
        context.go(AppRoutes.dash.path);
      case Fail(:final failure):
        AppSnackBar.show(
          context,
          failure.localized(context.l10n),
          isError: true,
        );
        await _fallBackToConsumer();
    }
  }

  Future<void> _fallBackToConsumer() async {
    await ref.read(activeSurfaceProvider.notifier).switchTo(UserRole.consumer);
    if (mounted) context.go(AppRoutes.home.path);
  }

  void _showIfNotCanceled(String message) {
    if (message == '__canceled__') return;
    AppSnackBar.show(context, message, isError: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _busy ? null : _google,
            // Official multicolor G per Google's sign-in branding guidelines.
            icon: Image.asset(
              'assets/images/google_g.png',
              width: 20,
              height: 20,
            ),
            label: Text(
              l10n.authContinueGoogle,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        if (Platform.isIOS) ...[
          const SizedBox(height: Sp.s10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _busy ? null : _apple,
              icon: const Icon(Icons.apple, size: 22),
              label: Text(
                l10n.authContinueApple,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Asks the business name the backend requires to convert the account into a
/// contractor. Pops the trimmed name, or null when dismissed/skipped.
class _BusinessNameSheet extends StatefulWidget {
  const _BusinessNameSheet();

  static Future<String?> show(BuildContext context) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _BusinessNameSheet(),
    );
  }

  @override
  State<_BusinessNameSheet> createState() => _BusinessNameSheetState();
}

class _BusinessNameSheetState extends State<_BusinessNameSheet> {
  final _business = TextEditingController();

  @override
  void dispose() {
    _business.dispose();
    super.dispose();
  }

  bool get _valid => _business.text.trim().length >= 2;

  void _confirm() {
    if (!_valid) return;
    Navigator.of(context).pop(_business.text.trim());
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
          TitleText.s(l10n.authProProfileTitle),
          const SizedBox(height: Sp.s6),
          BodyText.m(l10n.authProProfileBody, muted: true),
          const SizedBox(height: Sp.s16),
          AppTextField(
            label: l10n.authBusinessName,
            controller: _business,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            autofocus: true,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _confirm(),
          ),
          const SizedBox(height: Sp.s16),
          FilledButton(
            onPressed: _valid ? _confirm : null,
            child: Text(l10n.authProProfileConfirm),
          ),
          const SizedBox(height: Sp.s6),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.authProProfileSkip),
          ),
        ],
      ),
    );
  }
}
