import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';

/// The notifications bell shown in shell app bars. Pushes the in-app
/// notification center (docs/11 Top app bar actions).
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(AppIcons.bell),
      tooltip: context.l10n.notifTitle,
      onPressed: () => context.push(AppRoutes.notifications.path),
    );
  }
}
