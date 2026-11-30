import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_form_sheet.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text_field.dart';
import 'package:hometown_workforce/features/account/data/account_repository.dart';

/// Change-password form, presented as an [AppFormSheet]. Pops `true` on
/// success so the caller can react (e.g. show a confirmation).
class ChangePasswordSheet extends ConsumerStatefulWidget {
  const ChangePasswordSheet({super.key});

  static Future<bool?> show(BuildContext context) {
    return AppFormSheet.show<bool>(
      context,
      title: context.l10n.changePasswordTitle,
      child: const ChangePasswordSheet(),
    );
  }

  @override
  ConsumerState<ChangePasswordSheet> createState() =>
      _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends ConsumerState<ChangePasswordSheet> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final current = _current.text.trim();
    final next = _next.text.trim();
    if (current.isEmpty || next.isEmpty) return;
    setState(() => _saving = true);
    final result = await ref
        .read(accountRepositoryProvider)
        .changePassword(current, next);
    if (!mounted) return;
    setState(() => _saving = false);
    switch (result) {
      case Success():
        Navigator.of(context).pop(true);
      case Fail(:final failure):
        AppSnackBar.show(context, failure.localized(context.l10n), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: l10n.changePasswordCurrent,
          controller: _current,
          obscureText: true,
          textInputAction: TextInputAction.next,
          autofocus: true,
        ),
        const SizedBox(height: Sp.s16),
        AppTextField(
          label: l10n.changePasswordNew,
          controller: _next,
          obscureText: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: Sp.s24),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}
