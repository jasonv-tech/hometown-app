import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/theme/app_colors.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/features/notifications/data/notification_channels.dart';
import 'package:hometown_workforce/features/notifications/data/notification_prefs.dart';
import 'package:hometown_workforce/features/notifications/data/notification_service.dart';
import 'package:hometown_workforce/features/notifications/data/quiet_hours_sync.dart';

/// Settings → Notifications (S-14): per-channel toggles + a quiet-hours window.
/// Persists to local prefs; the display path reads them before showing
/// non-critical notifications.
class NotificationSettingsPage extends ConsumerStatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  ConsumerState<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState
    extends ConsumerState<NotificationSettingsPage>
    with WidgetsBindingObserver {
  late final NotificationPrefs _prefs = ref.read(notificationPrefsProvider);
  late Future<bool> _systemPermission = ref
      .read(notificationServiceProvider)
      .permissionGranted();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // The account owns the window now (the server is what actually holds a
    // push until morning), so adopt its values before showing them.
    unawaited(
      ref.read(quietHoursSyncProvider).pull(_prefs).then((_) {
        if (mounted) setState(() {});
      }),
    );
  }

  /// Save locally, then mirror to the account. The server is the enforcer:
  /// Android draws a notification-payload push without ever consulting Dart.
  void _saveQuietHours(VoidCallback change) {
    setState(change);
    final sync = ref.read(quietHoursSyncProvider);
    // Back from the server with the window it worked out from their hours.
    unawaited(
      sync.push(_prefs).then((_) => sync.pull(_prefs)).then((_) {
        if (mounted) setState(() {});
      }),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Coming back from OS Settings must refresh the permission banner.
    if (state == AppLifecycleState.resumed) _refreshPermission();
  }

  void _refreshPermission() {
    if (!mounted) return;
    setState(() {
      _systemPermission = ref
          .read(notificationServiceProvider)
          .permissionGranted();
    });
  }

  ({String key, String Function(BuildContext) label}) _ch(
    String key,
    String Function(BuildContext) label,
  ) => (key: key, label: label);

  Future<void> _enableSystem() async {
    await ref.read(notificationServiceProvider).requestPermission();
    _refreshPermission();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final channels = [
      _ch(NotificationChannels.messages, (c) => c.l10n.notifChMessages),
      _ch(NotificationChannels.appointments, (c) => c.l10n.notifChAppointments),
      _ch(NotificationChannels.alarms, (c) => c.l10n.notifChAlarms),
      _ch(NotificationChannels.aiActions, (c) => c.l10n.notifChAiActions),
      _ch(NotificationChannels.social, (c) => c.l10n.notifChSocial),
      _ch(NotificationChannels.account, (c) => c.l10n.notifChAccount),
      _ch(NotificationChannels.digest, (c) => c.l10n.notifChDigest),
    ];

    return AppPageScaffold(
      title: l10n.notifSettingsTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FutureBuilder<bool>(
            future: _systemPermission,
            builder: (context, snap) {
              if (snap.data != false) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: Sp.s16),
                child: SectionCard(
                  child: Row(
                    children: [
                      const Icon(
                        AppIcons.warning,
                        size: 20,
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: Sp.s10),
                      Expanded(child: BodyText.s(l10n.notifNudgeText)),
                      TextButton(
                        onPressed: () => unawaited(_enableSystem()),
                        child: Text(l10n.notifNudgeEnable),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          LabelText.s(l10n.notifChannels, uppercase: true),
          const SizedBox(height: Sp.s8),
          SectionCard(
            child: Column(
              children: [
                for (final c in channels)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(c.label(context)),
                    value: _prefs.isChannelOn(c.key),
                    onChanged: (v) =>
                        setState(() => _prefs.setChannel(c.key, on: v)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Sp.s20),
          LabelText.s(l10n.notifQuietHours, uppercase: true),
          const SizedBox(height: Sp.s8),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.notifQuietHours),
                  subtitle: Text(l10n.notifQuietHoursBody),
                  value: _prefs.quietHoursOn,
                  onChanged: (v) =>
                      _saveQuietHours(() => _prefs.quietHoursOn = v),
                ),
                if (_prefs.quietHoursOn) ...[
                  const Divider(),
                  // Jason, 25-sep: nothing from an hour after the day ends to
                  // an hour before it starts. On, the times follow the hours
                  // set in Availability; picking a time sets your own.
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.notifQuietFollowsHours),
                    subtitle: Text(l10n.notifQuietFollowsHoursBody),
                    value: _prefs.quietFollowsHours,
                    onChanged: (v) =>
                        _saveQuietHours(() => _prefs.quietFollowsHours = v),
                  ),
                  _TimeRow(
                    label: l10n.notifQuietFrom,
                    minutes: _prefs.quietStart,
                    onPick: (m) => _saveQuietHours(() {
                      _prefs
                        ..quietStart = m
                        ..quietFollowsHours = false;
                    }),
                  ),
                  _TimeRow(
                    label: l10n.notifQuietTo,
                    minutes: _prefs.quietEnd,
                    onPick: (m) => _saveQuietHours(() {
                      _prefs
                        ..quietEnd = m
                        ..quietFollowsHours = false;
                    }),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.label,
    required this.minutes,
    required this.onPick,
  });
  final String label;
  final int minutes;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final tod = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Sp.s4),
      child: Row(
        children: [
          Expanded(child: BodyText.m(label)),
          TextButton(
            onPressed: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: tod,
              );
              if (picked != null) onPick(picked.hour * 60 + picked.minute);
            },
            child: Text(Fmt.time(DateTime(2026, 1, 1, tod.hour, tod.minute))),
          ),
        ],
      ),
    );
  }
}
