import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/theme/app_colors.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/features/notifications/data/notification_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notifications_off_banner.g.dart';

/// Whether this device may show notifications. Re-read on resume, so coming
/// back from the OS settings updates the UI instead of showing a stale state.
@riverpod
class NotificationPermission extends _$NotificationPermission {
  @override
  Future<bool> build() =>
      ref.watch(notificationServiceProvider).permissionGranted();

  Future<void> refresh() async {
    state = AsyncData(
      await ref.read(notificationServiceProvider).permissionGranted(),
    );
  }
}

/// Says out loud that notifications are off and offers the way back.
///
/// Silence here reads as "the app is quiet", not "the OS is blocking it" — a
/// contractor with notifications off misses every new job and never learns why.
/// The prompt at first launch only fires once and the OS never asks again, so
/// without this the only fix is knowing to dig through system settings.
class NotificationsOffBanner extends ConsumerStatefulWidget {
  const NotificationsOffBanner({super.key});

  @override
  ConsumerState<NotificationsOffBanner> createState() =>
      _NotificationsOffBannerState();
}

class _NotificationsOffBannerState extends ConsumerState<NotificationsOffBanner>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(ref.read(notificationPermissionProvider.notifier).refresh());
    }
  }

  Future<void> _turnOn() async {
    final service = ref.read(notificationServiceProvider);
    // Ask first: on a fresh install this shows the OS prompt. Once denied the
    // prompt is a no-op, so fall through to the settings page.
    await service.requestPermission();
    if (await service.permissionGranted()) {
      await ref.read(notificationPermissionProvider.notifier).refresh();
      return;
    }
    await service.openSystemSettings();
  }

  @override
  Widget build(BuildContext context) {
    final granted = ref.watch(notificationPermissionProvider).value;
    // Unknown yet: say nothing rather than flash a warning that may be wrong.
    if (granted == null || granted) return const SizedBox.shrink();

    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      color: AppColors.warning.withValues(alpha: 0.15),
      padding: const EdgeInsets.symmetric(
        horizontal: Sp.s16,
        vertical: Sp.s10,
      ),
      child: Row(
        children: [
          const Icon(AppIcons.mute, size: 16, color: Color(0xFFB45309)),
          const SizedBox(width: Sp.s8),
          Expanded(
            child: Text(
              l10n.notifPermissionOffBanner,
              style: context.textStyles.labelMedium?.copyWith(
                color: const Color(0xFF92400E),
              ),
            ),
          ),
          const SizedBox(width: Sp.s8),
          TextButton(
            onPressed: () => unawaited(_turnOn()),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: Sp.s10),
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              foregroundColor: const Color(0xFF92400E),
            ),
            child: Text(l10n.notifPermissionOffAction),
          ),
        ],
      ),
    );
  }
}
