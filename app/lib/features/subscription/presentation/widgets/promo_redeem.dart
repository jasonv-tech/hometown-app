import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/features/subscription/data/entitlements_controller.dart';

/// Shared promo-code redemption flow, used from both Settings and the paywall.
///
/// Redeeming hits an authenticated backend endpoint, so it requires a session.
/// The paywall is reachable while signed out (the subscription card links to it
/// before an account exists), so this guards on sign-in first and routes there
/// instead of firing a request that would 401.
Future<void> showPromoRedeemFlow(BuildContext context, WidgetRef ref) async {
  if (!ref.read(isSignedInProvider)) {
    AppSnackBar.show(context, context.l10n.promoRedeemSignInFirst);
    await context.push(AppRoutes.signIn.path);
    return;
  }
  final code = await PromoRedeemSheet.show(context);
  if (code == null || code.trim().isEmpty || !context.mounted) return;
  try {
    final days = await ref
        .read(entitlementsControllerProvider.notifier)
        .redeemPromo(code);
    if (context.mounted) {
      AppSnackBar.success(context, context.l10n.promoRedeemSuccess(days));
    }
  } on PromoRedeemException catch (e) {
    if (context.mounted) {
      AppSnackBar.show(context, e.message, isError: true);
    }
  }
}

/// Bottom sheet that collects a promo code and returns it (or null on cancel).
class PromoRedeemSheet extends StatefulWidget {
  const PromoRedeemSheet({super.key});

  static Future<String?> show(BuildContext context) =>
      showModalBottomSheet<String>(
        context: context,
        showDragHandle: true,
        useSafeArea: true,
        isScrollControlled: true,
        builder: (_) => const PromoRedeemSheet(),
      );

  @override
  State<PromoRedeemSheet> createState() => _PromoRedeemSheetState();
}

class _PromoRedeemSheetState extends State<PromoRedeemSheet> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _submit() => Navigator.of(context).pop(_code.text);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Sp.s20,
        Sp.s4,
        Sp.s20,
        Sp.s20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TitleText.m(l10n.promoRedeemTitle),
          const SizedBox(height: Sp.s16),
          TextField(
            controller: _code,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(hintText: l10n.promoRedeemHint),
          ),
          const SizedBox(height: Sp.s16),
          FilledButton(
            onPressed: _submit,
            child: Text(l10n.promoRedeemAction),
          ),
        ],
      ),
    );
  }
}
