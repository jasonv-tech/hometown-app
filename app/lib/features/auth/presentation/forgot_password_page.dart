import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/forms/fields/app_email_field.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/app_text_field.dart';
import 'package:hometown_workforce/features/account/data/account_repository.dart';

/// Two-step password reset. Expects route '/auth/forgot-password'. Step 1 sends
/// a code to the email; step 2 verifies the code with a new password, then pops
/// back to the sign-in screen.
class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();

  bool _busy = false;
  bool _codeSent = false;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final email = _email.text.trim();
    if (email.isEmpty) return;
    setState(() => _busy = true);
    final result = await ref
        .read(accountRepositoryProvider)
        .sendResetCode(email);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Success():
        setState(() => _codeSent = true);
        AppSnackBar.show(context, context.l10n.forgotCodeSent);
      case Fail(:final failure):
        AppSnackBar.show(context, failure.localized(context.l10n), isError: true);
    }
  }

  Future<void> _reset() async {
    final code = _code.text.trim();
    final password = _password.text.trim();
    if (code.isEmpty || password.isEmpty) return;
    setState(() => _busy = true);
    final result = await ref
        .read(accountRepositoryProvider)
        .verifyResetCode(
          email: _email.text.trim(),
          code: code,
          password: password,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Success():
        AppSnackBar.success(context, context.l10n.forgotSuccess);
        Navigator.of(context).pop();
      case Fail(:final failure):
        AppSnackBar.show(context, failure.localized(context.l10n), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppPageScaffold(
      title: l10n.forgotTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BodyText.m(l10n.forgotIntro, muted: true),
          const SizedBox(height: Sp.s20),
          AppEmailField(
            label: l10n.forgotEmail,
            controller: _email,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _sendCode(),
          ),
          const SizedBox(height: Sp.s16),
          FilledButton(
            onPressed: _busy ? null : _sendCode,
            child: Text(l10n.forgotSendCode),
          ),
          if (_codeSent) ...[
            const SizedBox(height: Sp.s32),
            AppTextField(
              label: l10n.forgotCode,
              controller: _code,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: Sp.s16),
            AppTextField(
              label: l10n.forgotNewPassword,
              controller: _password,
              obscureText: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _reset(),
            ),
            const SizedBox(height: Sp.s24),
            FilledButton(
              onPressed: _busy ? null : _reset,
              child: Text(l10n.forgotReset),
            ),
          ],
        ],
      ),
    );
  }
}
