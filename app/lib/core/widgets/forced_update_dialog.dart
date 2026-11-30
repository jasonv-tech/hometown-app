import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:url_launcher/url_launcher.dart';

/// The one thing an app the server no longer serves can do: go to the store.
/// It cannot be dismissed, because every call would fail behind it.
class ForcedUpdateDialog extends StatelessWidget {
  const ForcedUpdateDialog({required this.storeUrl, super.key});

  final String storeUrl;

  static Future<void> show(BuildContext context, String storeUrl) =>
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => ForcedUpdateDialog(storeUrl: storeUrl),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: false,
      child: AlertDialog(
        icon: const Icon(AppIcons.update),
        title: Text(l10n.forcedUpdateTitle),
        content: Text(l10n.forcedUpdateBody),
        actions: [
          FilledButton(
            onPressed: storeUrl.isEmpty
                ? null
                : () => launchUrl(
                    Uri.parse(storeUrl),
                    mode: LaunchMode.externalApplication,
                  ),
            child: Text(l10n.forcedUpdateAction),
          ),
        ],
      ),
    );
  }
}
