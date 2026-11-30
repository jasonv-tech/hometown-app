import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/assistant/assistant_gateway.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/assistant_unavailable.dart';
import 'package:hometown_workforce/features/subscription/data/entitlements_controller.dart';

/// Shows [child] when the server opened [feature]. A feature that needs the
/// assistant shows [AssistantUnavailable] on an install without one; a locked
/// feature shows [fallback], or a card that leads to the Add-ons.
class FeatureGate extends ConsumerWidget {
  const FeatureGate({
    required this.feature,
    required this.child,
    super.key,
    this.fallback,
    this.needsAssistant = false,
  });

  final String feature;
  final Widget child;
  final Widget? fallback;
  final bool needsAssistant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (needsAssistant && !ref.watch(assistantAvailableProvider)) {
      return const AssistantUnavailable(compact: true);
    }
    if (ref.watch(hasFeatureProvider(feature))) return child;
    return fallback ?? const _Locked();
  }
}

class _Locked extends StatelessWidget {
  const _Locked();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(Sp.s16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(AppIcons.lock, size: 18),
              const SizedBox(width: Sp.s8),
              Expanded(child: TitleText.s(l10n.featureLockedTitle)),
            ],
          ),
          const SizedBox(height: Sp.s8),
          BodyText.s(l10n.featureLockedBody, muted: true),
          const SizedBox(height: Sp.s12),
          OutlinedButton(
            onPressed: () => context.push(AppRoutes.storeOver.path),
            child: Text(l10n.featureLockedAction),
          ),
        ],
      ),
    );
  }
}
