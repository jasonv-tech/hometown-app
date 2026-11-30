import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/utils/contact_actions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/app_text_field.dart';
import 'package:hometown_workforce/core/widgets/empty_state_view.dart';
import 'package:hometown_workforce/core/widgets/premium_gate.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';

/// A snapshot of the business-line settings as returned by GET phoneSettings.
class PhoneSettings {
  const PhoneSettings({
    this.number,
    this.status = 'provisioning',
    this.calls = 0,
    this.texts = 0,
    this.greeting = '',
    this.greetingDefault = '',
    this.autoReply = true,
    this.vacationMode = false,
    this.forwarding = false,
    this.forwardNumber = '',
    this.companyComplete = true,
    this.missingFields = const [],
  });

  factory PhoneSettings.fromJson(Map<String, dynamic> json) {
    final usage = (json['usage'] as Map<String, dynamic>?) ?? const {};
    return PhoneSettings(
      number: json['number'] as String?,
      status: (json['status'] as String?) ?? 'provisioning',
      calls: (usage['inbound'] as num?)?.toInt() ?? 0,
      texts: (usage['outbound'] as num?)?.toInt() ?? 0,
      greeting: (json['greeting'] as String?) ?? '',
      greetingDefault: (json['greeting_default'] as String?) ?? '',
      // auto_reply defaults on (the line answers texts out of the box).
      autoReply: json['auto_reply'] != false,
      vacationMode: json['vacation_mode'] == true,
      forwarding: json['forward_to_personal'] == true,
      forwardNumber: (json['forward_number'] as String?) ?? '',
      // Older builds of the API don't send this; default to "complete" so we
      // never block a line that's genuinely just provisioning.
      companyComplete: json['company_complete'] != false,
      missingFields:
          (json['missing_fields'] as List?)?.cast<String>() ?? const [],
    );
  }

  final String? number;
  final String status;
  final int calls;
  final int texts;
  final String greeting;

  /// What the assistant opens with when [greeting] is blank.
  ///
  /// Jason: "I never use the default text greeting." He could not have — the
  /// field was empty and the default lived inside a server-side prompt, so
  /// there was nothing on screen to keep or change. Showing it turns editing
  /// the greeting into one keystroke.
  final String greetingDefault;
  final bool autoReply;
  final bool vacationMode;
  final bool forwarding;
  final String forwardNumber;
  final bool companyComplete;
  final List<String> missingFields;

  bool get isActive => number != null && status != 'provisioning';

  /// The line can't be bought yet because we don't know where the contractor
  /// works — the app should ask for the service ZIP, not spin.
  bool get needsProfile => number == null && !companyComplete;
}

/// Fetches the current phone settings. Manual [FutureProvider] (no codegen).
final phoneSettingsProvider = FutureProvider.autoDispose<PhoneSettings>((
  ref,
) async {
  final client = ref.watch(apiClientProvider);
  final res = await client.dio.get<Map<String, dynamic>>(
    ApiEndpoints.phoneSettings,
  );
  // The API wraps the payload in {"data": {...}}.
  final body = res.data ?? const {};
  final data = (body['data'] as Map<String, dynamic>?) ?? body;
  return PhoneSettings.fromJson(data);
});

/// SMS / business-line settings. Expects route '/settings/phone'. Gated behind
/// Tier 2; shows an activating state while the number provisions.
class PhoneSettingsPage extends ConsumerWidget {
  const PhoneSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Tier 2 (docs/05). gateReasonFor (not a bare hasTier2 check) gives anon
    // "sign in" and a free contractor "upgrade to Workforce" — the correct
    // in-context message instead of a generic paywall.
    final gate = gateReasonFor(ref, GateTier.tier2);
    if (gate != GateReason.unlocked) {
      return _LockedView(title: l10n.phoneTitle, reason: gate);
    }

    final async = ref.watch(phoneSettingsProvider);
    return AppPageScaffold(
      title: l10n.phoneTitle,
      body: async.when(
        loading: () => const Padding(
          padding: EdgeInsets.only(top: Sp.s48),
          child: Center(child: CircularProgressIndicator()),
        ),
        // Graceful: any error is treated as still-activating, never a crash.
        error: (_, _) => _Activating(),
        data: (settings) => settings.isActive
            ? _PhoneSettingsForm(settings: settings)
            : settings.needsProfile
            ? const _NeedsProfile()
            : _Activating(),
      ),
    );
  }
}

/// Shown when the line can't be provisioned yet because we don't know the
/// contractor's service area — so we ask for it instead of spinning forever.
/// Tapping through opens the profile where the ZIP lives.
class _NeedsProfile extends StatelessWidget {
  const _NeedsProfile();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: Sp.s48),
      child: Column(
        children: [
          EmptyStateView(
            icon: AppIcons.mapPin,
            title: l10n.phoneNeedsZipTitle,
            message: l10n.phoneNeedsZipBody,
          ),
          const SizedBox(height: Sp.s20),
          FilledButton.icon(
            onPressed: () => context.push(AppRoutes.editProfile.path),
            icon: const Icon(AppIcons.user, size: 18),
            label: Text(l10n.phoneNeedsZipAction),
          ),
        ],
      ),
    );
  }
}

class _Activating extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: Sp.s48),
      child: EmptyStateView(
        icon: AppIcons.timer,
        title: l10n.phoneActivating,
        message: l10n.phoneActivatingBody,
      ),
    );
  }
}

class _PhoneSettingsForm extends ConsumerStatefulWidget {
  const _PhoneSettingsForm({required this.settings});

  final PhoneSettings settings;

  @override
  ConsumerState<_PhoneSettingsForm> createState() => _PhoneSettingsFormState();
}

class _PhoneSettingsFormState extends ConsumerState<_PhoneSettingsForm> {
  // Seeded with the assistant's own opening line when nothing is configured,
  // so the contractor edits a real sentence instead of filling a blank box.
  // Saving it is then a deliberate keep, not an accident: an unedited default
  // and no default produce the same customer-facing text either way.
  late final TextEditingController _greeting = TextEditingController(
    text: widget.settings.greeting.trim().isNotEmpty
        ? widget.settings.greeting
        : widget.settings.greetingDefault,
  );
  late final TextEditingController _forwardNumber = TextEditingController(
    text: widget.settings.forwardNumber,
  );
  late bool _autoReply = widget.settings.autoReply;
  late bool _vacation = widget.settings.vacationMode;
  late bool _forwarding = widget.settings.forwarding;
  bool _saving = false;

  // Matches the server-side max:500 on the greeting.
  static const int _greetingMax = 500;

  @override
  void dispose() {
    _greeting.dispose();
    _forwardNumber.dispose();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.settings.number ?? ''));
    if (!mounted) return;
    AppSnackBar.success(context, context.l10n.phoneCopied);
  }

  Future<void> _launchSelfBook(String line, String draft) async {
    final ok = await ContactActions.sms(line, body: draft);
    if (!ok && mounted) {
      AppSnackBar.show(context, context.l10n.phoneSelfBookBody);
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref
          .read(apiClientProvider)
          .dio
          .post<Map<String, dynamic>>(
            ApiEndpoints.phoneSettings,
            data: {
              'greeting': _greeting.text.trim(),
              'auto_reply': _autoReply,
              'vacation_mode': _vacation,
              'forward_to_personal': _forwarding,
              'forward_number': _forwardNumber.text.trim(),
            },
          );
      if (!mounted) return;
      AppSnackBar.success(context, context.l10n.phoneSaved);
    } on DioException catch (e) {
      if (!mounted) return;
      AppSnackBar.show(
        context,
        ApiClient.mapError(e).localized(context.l10n),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = widget.settings;
    final portal = context.portal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // --- Hero: the number, formatted, with an "active" pill + copy ---
        SectionCard(
          tonal: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(AppIcons.messages, size: 18, color: portal.accent),
                  const SizedBox(width: Sp.s8),
                  LabelText.s(l10n.phoneNumber, uppercase: true),
                  const Spacer(),
                  _StatusPill(label: l10n.phoneActiveLabel),
                ],
              ),
              const SizedBox(height: Sp.s10),
              Row(
                children: [
                  Expanded(
                    child: TitleText.l(_formatNumber(settings.number ?? '')),
                  ),
                  IconButton.filledTonal(
                    onPressed: _copy,
                    icon: const Icon(AppIcons.copy, size: 18),
                    tooltip: l10n.phoneCopy,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: Sp.s24),

        // --- How the line works (gives the premium feature real context) ---
        LabelText.s(l10n.phoneHowTitle, uppercase: true),
        const SizedBox(height: Sp.s8),
        SectionCard(
          child: Column(
            children: [
              _HowStep(n: 1, text: l10n.phoneHowStep1),
              const SizedBox(height: Sp.s12),
              _HowStep(n: 2, text: l10n.phoneHowStep2),
              const SizedBox(height: Sp.s12),
              _HowStep(n: 3, text: l10n.phoneHowStep3),
            ],
          ),
        ),
        const SizedBox(height: Sp.s24),

        // --- Self-booking: the owner texts their own line ---
        LabelText.s(l10n.phoneSelfBookTitle, uppercase: true),
        const SizedBox(height: Sp.s8),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BodyText.m(l10n.phoneSelfBookBody, muted: true),
              const SizedBox(height: Sp.s12),
              FilledButton.tonalIcon(
                onPressed: () => unawaited(
                  _launchSelfBook(settings.number ?? '', l10n.selfBookDraft),
                ),
                icon: const Icon(AppIcons.send, size: 18),
                label: Text(l10n.messengerSelfBook),
              ),
            ],
          ),
        ),
        const SizedBox(height: Sp.s24),

        // --- Usage this month ---
        LabelText.s(l10n.phoneUsage, uppercase: true),
        const SizedBox(height: Sp.s8),
        SectionCard(
          child: Row(
            children: [
              Expanded(
                child: _UsageStat(
                  icon: AppIcons.phone,
                  value: '${settings.calls}',
                  label: l10n.phoneUsageCalls,
                ),
              ),
              Container(
                width: 1,
                height: 44,
                color: context.colors.outlineVariant,
              ),
              Expanded(
                child: _UsageStat(
                  icon: AppIcons.messages,
                  value: '${settings.texts}',
                  label: l10n.phoneUsageTexts,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Sp.s24),

        // --- Behavior ---
        LabelText.s(l10n.phoneBehavior, uppercase: true),
        const SizedBox(height: Sp.s8),
        AppTextField(
          label: l10n.phoneGreeting,
          controller: _greeting,
          maxLines: 3,
          inputFormatters: [LengthLimitingTextInputFormatter(_greetingMax)],
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: Sp.s4),
        Row(
          children: [
            Expanded(child: BodyText.s(l10n.phoneGreetingHint, muted: true)),
            const SizedBox(width: Sp.s8),
            LabelText.s(
              '${_greeting.text.length}/$_greetingMax',
              color: context.colors.onSurfaceVariant,
            ),
          ],
        ),
        const SizedBox(height: Sp.s16),
        _ToggleRow(
          label: l10n.phoneAutoReply,
          description: l10n.phoneAutoReplyDesc,
          value: _autoReply,
          onChanged: (v) => setState(() => _autoReply = v),
        ),
        _ToggleRow(
          label: l10n.phoneVacation,
          description: l10n.phoneVacationDesc,
          value: _vacation,
          onChanged: (v) => setState(() => _vacation = v),
        ),
        _ToggleRow(
          label: l10n.phoneForwarding,
          description: l10n.phoneForwardingDesc,
          value: _forwarding,
          onChanged: (v) => setState(() => _forwarding = v),
        ),
        // The destination for forwarded calls — only relevant (and only shown)
        // when forwarding is on, so the toggle isn't a dead end.
        if (_forwarding) ...[
          const SizedBox(height: Sp.s12),
          AppTextField(
            label: l10n.phoneForwardNumber,
            controller: _forwardNumber,
            hint: l10n.phoneForwardNumberHint,
            keyboardType: TextInputType.phone,
          ),
        ],
        const SizedBox(height: Sp.s24),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.phoneSave),
        ),
      ],
    );
  }

  /// Pretty-print a US E.164 number: +14705550199 → (470) 555-0199.
  String _formatNumber(String raw) {
    final d = raw.replaceAll(RegExp('[^0-9]'), '');
    if (d.length == 11 && d.startsWith('1')) {
      return '(${d.substring(1, 4)}) ${d.substring(4, 7)}-${d.substring(7)}';
    }
    if (d.length == 10) {
      return '(${d.substring(0, 3)}) ${d.substring(3, 6)}-${d.substring(6)}';
    }
    return raw;
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Sp.s8, vertical: 2),
      decoration: BoxDecoration(
        color: portal.accentSoft,
        borderRadius: BorderRadius.circular(Rd.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: portal.accentStrong,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: Sp.s6),
          LabelText.s(label, color: portal.accentStrong),
        ],
      ),
    );
  }
}

class _HowStep extends StatelessWidget {
  const _HowStep({required this.n, required this.text});
  final int n;
  final String text;

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: portal.accentSoft,
            shape: BoxShape.circle,
          ),
          child: LabelText.s('$n', color: portal.accentStrong),
        ),
        const SizedBox(width: Sp.s12),
        Expanded(child: BodyText.m(text)),
      ],
    );
  }
}

class _UsageStat extends StatelessWidget {
  const _UsageStat({
    required this.icon,
    required this.value,
    required this.label,
  });
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.onSurfaceVariant;
    return Column(
      children: [
        Icon(icon, size: 20, color: context.portal.accent),
        const SizedBox(height: Sp.s6),
        TitleText.l(value),
        LabelText.s(label, color: muted),
      ],
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.description,
  });

  final String label;
  final String? description;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Sp.s8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TitleText.s(label),
                if (description != null) ...[
                  const SizedBox(height: Sp.s2),
                  BodyText.s(description!, muted: true),
                ],
              ],
            ),
          ),
          const SizedBox(width: Sp.s12),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _LockedView extends StatelessWidget {
  const _LockedView({required this.title, required this.reason});

  final String title;
  final GateReason reason;

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      title: title,
      body: PremiumTeaser(reason: reason, next: AppRoutes.phoneSettings.path),
    );
  }
}
