import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/forms/fields/app_email_field.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/app_text_field.dart';
import 'package:hometown_workforce/features/auth/data/auth_controller.dart';
import 'package:hometown_workforce/features/auth/presentation/auth_divider.dart';
import 'package:hometown_workforce/features/auth/presentation/social_auth_buttons.dart';

/// Email + password sign-in, plus Google/Apple. Reachable only when signed out
/// (the router guards it). On success the router redirects home.
class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_busy) return;
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || password.isEmpty) return;

    setState(() => _busy = true);
    final result = await ref.read(authProvider.notifier).login(email, password);
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold(
      (_) => context.go(
        ref.read(activeSurfaceProvider) == UserRole.contractor
            ? AppRoutes.dash.path
            : AppRoutes.home.path,
      ),
      (f) => AppSnackBar.show(
        context,
        f is UnauthorizedFailure
            ? context.l10n.authInvalidCredentials
            : f.localized(context.l10n),
        isError: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.authSignIn)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Sp.s24, Sp.s16, Sp.s24, Sp.s24),
          children: [
            DisplayText.s(l10n.authWelcomeBack),
            const SizedBox(height: Sp.s24),
            AppEmailField(
              label: l10n.authEmail,
              controller: _email,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: Sp.s14),
            AppTextField(
              label: l10n.authPassword,
              controller: _password,
              textCapitalization: TextCapitalization.none,
              textInputAction: TextInputAction.done,
              obscureText: true,
              onSubmitted: (_) => _signIn(),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () =>
                    unawaited(context.push(AppRoutes.forgotPassword.path)),
                child: Text(l10n.authForgot),
              ),
            ),
            const SizedBox(height: Sp.s8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _busy ? null : _signIn,
                child: _busy
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.authSignIn),
              ),
            ),
            const SizedBox(height: Sp.s20),
            const AuthDivider(),
            const SizedBox(height: Sp.s16),
            const SocialAuthButtons(),
            const SizedBox(height: Sp.s24),
            Center(
              child: TextButton(
                onPressed: () => context.push(AppRoutes.signUp.path),
                child: Text(l10n.authNoAccount),
              ),
            ),
            const SizedBox(height: Sp.s8),
            BodyText.s(
              l10n.authWhyAccount,
              muted: true,
              align: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
