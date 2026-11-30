import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/features/onboarding/data/onboarding_prefs.dart';
import 'package:hometown_workforce/features/onboarding/presentation/widgets/feature_tour.dart';
import 'package:hometown_workforce/features/onboarding/presentation/widgets/role_card.dart';
import 'package:hometown_workforce/features/onboarding/presentation/widgets/value_prop_row.dart';

/// The first-run flow. No login wall (Rule 1): the user picks a role and lands
/// straight in a usable app. Onboarding completion + chosen surface persist to
/// Hive via the session controllers.
class OnboardingFlow extends ConsumerStatefulWidget {
  const OnboardingFlow({super.key});

  @override
  ConsumerState<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends ConsumerState<OnboardingFlow> {
  final _controller = PageController();
  int _page = 0;
  UserRole _role = UserRole.contractor;
  double? _hourlyRate;
  final _trades = <String>[];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _to(int page) {
    setState(() => _page = page);
    unawaited(
      _controller.animateToPage(
        page,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  /// Persist the contractor's onboarding profile (hourly rate + trades) to
  /// local prefs — works without an account; the estimator reads these.
  void _saveProfile() {
    final prefs = ref.read(onboardingPrefsProvider);
    if (_hourlyRate != null) prefs.hourlyRate = _hourlyRate;
    if (_trades.isNotEmpty) prefs.trades = _trades.toList();
  }

  Future<void> _finish() async {
    if (_role == UserRole.contractor) _saveProfile();
    await ref.read(activeSurfaceProvider.notifier).switchTo(_role);
    await ref.read(onboardingStatusProvider.notifier).complete();
    if (!mounted) return;
    // Defer navigation to the next frame. Going synchronously here tears the
    // onboarding tree down inside this callback's stack, deactivating the
    // nested FeatureTour PageView + its flutter_animate subtree out of order
    // and tripping framework's `_dependents.isEmpty` assertion (red screen).
    // A post-frame go() unmounts cleanly on a frame boundary.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.go(
        _role == UserRole.contractor
            ? AppRoutes.dash.path
            : AppRoutes.home.path,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // Contractors get an extra "set up your work" step (rate + trades).
    final isContractor = _role == UserRole.contractor;
    // Build the page list dynamically; indices shift with the contractor step,
    // so each step advances to "the next index" rather than a hard-coded page.
    // Flow: Splash → Role → role-specific Tour → (pro) Availability + Profile →
    // Finish. The page list is rebuilt from [_role] on each setState, so picking
    // a role swaps in the right tour + steps before we navigate into them.
    // Each step advances to "the next index" rather than a hard-coded page.
    final pages = <Widget>[];
    pages
      ..add(_SplashStep(onStart: () => _to(1)))
      ..add(
        _RoleStep(
          selected: _role,
          onSelect: (r) => setState(() => _role = r),
          onContinue: () => _to(2),
        ),
      )
      // The welcome tour is now role-specific: 5 pro slides or 2 consumer
      // slides, each a framed real screenshot. Tour index is fixed at 2.
      ..add(
        FeatureTour(
          // key by role so the PageView/animations reset when the role changes.
          key: ValueKey('tour_${_role.name}'),
          slides: isContractor
              ? proTourSlides(context)
              : consumerTourSlides(context),
          onDone: () => _to(3),
        ),
      );
    if (isContractor) {
      // Availability first (Jason: set up the calendar right after onboarding),
      // then the rate/trades profile. Indices are computed so they stay correct.
      final profileIndex = pages.length + 1;
      final finishIndex = pages.length + 2;
      pages
        ..add(_AvailabilityStep(onContinue: () => _to(profileIndex)))
        ..add(
          _ProfileStep(
            hourlyRate: _hourlyRate,
            trades: _trades,
            onRate: (v) => setState(() => _hourlyRate = v),
            onToggleTrade: (t) => setState(() {
              _trades.contains(t) ? _trades.remove(t) : _trades.add(t);
            }),
            onContinue: () => _to(finishIndex),
          ),
        );
    }
    pages.add(_FinishStep(onOpen: _finish));
    return Scaffold(
      body: SafeArea(
        // Onboarding never used AppPageScaffold, so it was the one flow with
        // no width cap — on a 2560px tablet the headline ran the full width
        // and "Get started" became a button as wide as the screen.
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: Layout.maxContentWidth,
            ),
            child: Column(
              children: [
                _StepDots(current: _page, count: pages.length),
                Expanded(
                  // .builder so unrelated setState (role/rate/trade toggles)
                  // don't churn the animated FeatureTour subtree's element
                  // identity.
                  child: PageView.builder(
                    controller: _controller,
                    physics: const NeverScrollableScrollPhysics(),
                    onPageChanged: (p) => setState(() => _page = p),
                    itemCount: pages.length,
                    itemBuilder: (_, i) => pages[i],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Makes a step's body scroll when it can't fit (short iPhones, or when the
/// keyboard raises the bottom inset) while preserving the design's
/// "content top, button bottom" layout on tall screens. The child Column may
/// keep its [Spacer]: IntrinsicHeight + a min-height equal to the viewport lets
/// the Spacer push the button down when there's room, and the scroll view
/// takes over the moment the content is taller than the available space.
class _ScrollableStep extends StatelessWidget {
  const _ScrollableStep({required this.padding, required this.child});
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final minHeight = (constraints.maxHeight - padding.vertical).clamp(
          0.0,
          double.infinity,
        );
        return SingleChildScrollView(
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: IntrinsicHeight(child: child),
          ),
        );
      },
    );
  }
}

/// A slim progress strip above the onboarding pages. The active step grows into
/// a pill in the surface accent; the rest stay as muted dots.
class _StepDots extends StatelessWidget {
  const _StepDots({required this.current, required this.count});
  final int current;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Sp.s24, Sp.s16, Sp.s24, 0),
      child: Row(
        children: List.generate(count, (i) {
          final active = i == current;
          return AnimatedContainer(
            duration: context.reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            margin: EdgeInsets.only(right: i == count - 1 ? 0 : Sp.s6),
            height: 4,
            width: active ? 24 : 8,
            decoration: BoxDecoration(
              color: active
                  ? context.portal.accent
                  : context.colors.outlineVariant,
              borderRadius: BorderRadius.circular(Rd.pill),
            ),
          );
        }),
      ),
    );
  }
}

class _SplashStep extends StatelessWidget {
  const _SplashStep({required this.onStart});
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return _ScrollableStep(
      padding: const EdgeInsets.fromLTRB(Sp.s24, Sp.s40, Sp.s24, Sp.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The real brand mark (same tile as the launcher icon) — never a
          // lettered placeholder on the first screen people see.
          ClipRRect(
            borderRadius: BorderRadius.circular(Rd.xl),
            child: Image.asset(
              'assets/images/brand_icon.png',
              width: 72,
              height: 72,
            ),
          ),
          const SizedBox(height: Sp.s24),
          DisplayText.m(context.l10n.onboardingTitle),
          const SizedBox(height: Sp.s12),
          BodyText.m(context.l10n.onboardingSubtitle, muted: true),
          const SizedBox(height: Sp.s32),
          ValuePropRow(
            icon: AppIcons.camera,
            text: context.l10n.onboardingValuePhoto,
          ),
          const SizedBox(height: Sp.s14),
          ValuePropRow(
            icon: AppIcons.wifiOff,
            text: context.l10n.onboardingValueOffline,
          ),
          const SizedBox(height: Sp.s14),
          ValuePropRow(
            icon: AppIcons.sparkle,
            text: context.l10n.onboardingValueScheduling,
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onStart,
              child: Text(context.l10n.onboardingGetStarted),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleStep extends StatelessWidget {
  const _RoleStep({
    required this.selected,
    required this.onSelect,
    required this.onContinue,
  });
  final UserRole selected;
  final ValueChanged<UserRole> onSelect;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return _ScrollableStep(
      padding: const EdgeInsets.fromLTRB(Sp.s24, Sp.s32, Sp.s24, Sp.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DisplayText.s(context.l10n.onboardingRoleQuestion),
          const SizedBox(height: Sp.s6),
          BodyText.m(context.l10n.onboardingSwitchLater, muted: true),
          const SizedBox(height: Sp.s24),
          RoleCard(
            icon: AppIcons.job,
            title: context.l10n.onboardingRoleContractor,
            subtitle: context.l10n.onboardingRoleContractorSub,
            selected: selected == UserRole.contractor,
            onTap: () => onSelect(UserRole.contractor),
          ),
          const SizedBox(height: Sp.s12),
          RoleCard(
            icon: AppIcons.home,
            title: context.l10n.onboardingRoleConsumer,
            subtitle: context.l10n.onboardingRoleConsumerSub,
            selected: selected == UserRole.consumer,
            onTap: () => onSelect(UserRole.consumer),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onContinue,
              child: Text(context.l10n.commonContinue),
            ),
          ),
        ],
      ),
    );
  }
}

/// Contractor-only step shown right after the tour: invite the pro to set their
/// working hours immediately (Jason's ask). Opens the existing availability
/// editor in a push; returning marks it done. Skippable — they can set it later
/// from the dashboard prompt.
class _AvailabilityStep extends StatefulWidget {
  const _AvailabilityStep({required this.onContinue});
  final VoidCallback onContinue;

  @override
  State<_AvailabilityStep> createState() => _AvailabilityStepState();
}

class _AvailabilityStepState extends State<_AvailabilityStep> {
  bool _set = false;

  Future<void> _openEditor() async {
    await context.push(AppRoutes.availabilityEditor.path);
    if (mounted) setState(() => _set = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = context.portal.accent;
    return _ScrollableStep(
      padding: const EdgeInsets.fromLTRB(Sp.s24, Sp.s40, Sp.s24, Sp.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(Rd.xl),
            ),
            child: Icon(AppIcons.scheduleFill, size: 44, color: accent),
          ),
          const SizedBox(height: Sp.s24),
          DisplayText.s(l10n.onboardingAvailabilityTitle),
          const SizedBox(height: Sp.s12),
          BodyText.m(l10n.onboardingAvailabilityBody, muted: true),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _openEditor,
              icon: Icon(_set ? AppIcons.check : AppIcons.scheduleFill),
              label: Text(
                _set
                    ? l10n.onboardingAvailabilityDone
                    : l10n.onboardingAvailabilitySet,
              ),
            ),
          ),
          const SizedBox(height: Sp.s8),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: widget.onContinue,
              child: Text(
                _set ? l10n.commonContinue : l10n.onboardingSkipForNow,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Contractor-only step: pick trades + set an hourly rate. Feeds the AI
/// estimator and the public profile. Everything is optional (skippable).
class _ProfileStep extends StatelessWidget {
  const _ProfileStep({
    required this.hourlyRate,
    required this.trades,
    required this.onRate,
    required this.onToggleTrade,
    required this.onContinue,
  });
  final double? hourlyRate;
  final List<String> trades;
  final ValueChanged<double?> onRate;
  final ValueChanged<String> onToggleTrade;
  final VoidCallback onContinue;

  static const _tradeKeys = [
    'painting',
    'plumbing',
    'electrical',
    'landscaping',
    'handyman',
    'cleaning',
    'carpentry',
    'hvac',
    'roofing',
    'flooring',
  ];

  String _label(BuildContext context, String key) {
    final l10n = context.l10n;
    return switch (key) {
      'painting' => l10n.tradePainting,
      'plumbing' => l10n.tradePlumbing,
      'electrical' => l10n.tradeElectrical,
      'landscaping' => l10n.tradeLandscaping,
      'handyman' => l10n.tradeHandyman,
      'cleaning' => l10n.tradeCleaning,
      'carpentry' => l10n.tradeCarpentry,
      'hvac' => l10n.tradeHvac,
      'roofing' => l10n.tradeRoofing,
      _ => l10n.tradeFlooring,
    };
  }

  /// Prompt for a free-text trade (beyond the 15 presets — the training program
  /// offers 42), then add it to the selection.
  Future<void> _addCustomTrade(BuildContext context) async {
    final l10n = context.l10n;
    final controller = TextEditingController();
    try {
      final value = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.onboardingAddTrade),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(hintText: l10n.onboardingTradeHint),
            onSubmitted: (v) => Navigator.of(ctx).pop(v.trim()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
              child: Text(l10n.commonAdd),
            ),
          ],
        ),
      );
      if (value != null && value.isNotEmpty && !trades.contains(value)) {
        onToggleTrade(value);
      }
    } finally {
      controller.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _ScrollableStep(
      padding: const EdgeInsets.fromLTRB(Sp.s24, Sp.s32, Sp.s24, Sp.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DisplayText.s(l10n.onboardingProfileTitle),
          const SizedBox(height: Sp.s6),
          BodyText.m(l10n.onboardingProfileBody, muted: true),
          const SizedBox(height: Sp.s24),
          LabelText.s(l10n.onboardingTrades, uppercase: true),
          const SizedBox(height: Sp.s10),
          Wrap(
            spacing: Sp.s8,
            runSpacing: Sp.s8,
            children: [
              for (final key in _tradeKeys)
                FilterChip(
                  label: Text(_label(context, key)),
                  selected: trades.contains(key),
                  onSelected: (_) => onToggleTrade(key),
                ),
              // Custom trades the user added (beyond the preset list) — the
              // training program offers 42, so let pros add their own.
              for (final custom in trades.where((t) => !_tradeKeys.contains(t)))
                FilterChip(
                  label: Text(custom),
                  selected: true,
                  onSelected: (_) => onToggleTrade(custom),
                ),
              ActionChip(
                avatar: const Icon(AppIcons.add, size: 16),
                label: Text(l10n.onboardingAddTrade),
                onPressed: () => _addCustomTrade(context),
              ),
            ],
          ),
          const SizedBox(height: Sp.s24),
          LabelText.s(l10n.onboardingHourlyRate, uppercase: true),
          const SizedBox(height: Sp.s10),
          TextField(
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              prefixText: r'$ ',
              suffixText: '/hr',
              isDense: true,
            ),
            onChanged: (v) =>
                onRate(double.tryParse(v.trim().replaceAll(',', '.'))),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onContinue,
              child: Text(l10n.onboardingContinue),
            ),
          ),
        ],
      ),
    );
  }
}

class _FinishStep extends StatelessWidget {
  const _FinishStep({required this.onOpen});
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    return _ScrollableStep(
      padding: const EdgeInsets.all(Sp.s24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: portal.accent,
              shape: BoxShape.circle,
            ),
            child: Icon(
              AppIcons.check,
              color: context.portal.onAccent,
              size: 40,
            ),
          ),
          const SizedBox(height: Sp.s24),
          DisplayText.s(
            context.l10n.onboardingFinishTitle,
            align: TextAlign.center,
          ),
          const SizedBox(height: Sp.s8),
          BodyText.m(
            context.l10n.onboardingFinishSub,
            muted: true,
            align: TextAlign.center,
          ),
          const SizedBox(height: Sp.s32),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onOpen,
              child: Text(context.l10n.onboardingOpenApp),
            ),
          ),
        ],
      ),
    );
  }
}
