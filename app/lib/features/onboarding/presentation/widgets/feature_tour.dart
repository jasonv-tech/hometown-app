import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/features/onboarding/presentation/widgets/phone_framed_shot.dart';

/// One feature in the welcome tour: a big glowing hero icon over a brand
/// gradient, a headline and body, all animating in with a staggered
/// fade + scale + slide. Designed to feel premium (SimplyWise-style).
class TourSlide {
  const TourSlide({
    required this.title,
    required this.body,
    required this.accent,
    this.icon,
    this.hero,
  }) : assert(icon != null || hero != null, 'Provide an icon or a hero widget');

  /// Fallback visual when [hero] is null — a glowing icon over a brand gradient.
  final IconData? icon;

  /// A custom hero visual (e.g. a framed real screenshot, GIF, or Lottie).
  /// Takes precedence over [icon]. Sized by the tour to a fixed hero area.
  final Widget? hero;

  final String title;
  final String body;
  final Color accent;
}

/// A swipeable, animated welcome tour shown right after the splash step. Calls
/// [onDone] when the user finishes or skips.
class FeatureTour extends StatefulWidget {
  const FeatureTour({required this.slides, required this.onDone, super.key});

  final List<TourSlide> slides;
  final VoidCallback onDone;

  @override
  State<FeatureTour> createState() => _FeatureTourState();
}

class _FeatureTourState extends State<FeatureTour> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isLast => _page == widget.slides.length - 1;

  void _next() {
    if (_isLast) {
      widget.onDone();
      return;
    }
    unawaited(
      _controller.nextPage(
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        // Skip, top-right.
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: Sp.s12, top: Sp.s4),
            child: TextButton(
              onPressed: widget.onDone,
              child: Text(l10n.tourSkip),
            ),
          ),
        ),
        Expanded(
          child: PageView.builder(
            controller: _controller,
            onPageChanged: (p) => setState(() => _page = p),
            itemCount: widget.slides.length,
            itemBuilder: (_, i) => _TourPage(
              // key per page so flutter_animate replays on each swipe-in
              key: ValueKey(i),
              slide: widget.slides[i],
            ),
          ),
        ),
        // Animated page indicator.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.slides.length, (i) {
            final active = i == _page;
            return AnimatedContainer(
              duration: context.reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(horizontal: Sp.s4),
              height: 8,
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
        Padding(
          padding: const EdgeInsets.all(Sp.s24),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _next,
              child: Text(_isLast ? l10n.tourStart : l10n.tourNext),
            ),
          ),
        ),
      ],
    );
  }
}

class _TourPage extends StatelessWidget {
  const _TourPage({required this.slide, super.key});

  final TourSlide slide;

  @override
  Widget build(BuildContext context) {
    final reduce = context.reduceMotion;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Sp.s32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero: a framed screenshot when provided, else a glowing icon card.
          Center(
            child: (slide.hero ?? _iconHero(context))
                .animate()
                .scale(
                  duration: reduce ? Duration.zero : 520.ms,
                  curve: Curves.easeOutBack,
                  begin: const Offset(0.7, 0.7),
                  end: const Offset(1, 1),
                )
                .fadeIn(duration: reduce ? Duration.zero : 400.ms),
          ),
          const SizedBox(height: Sp.s32),
          DisplayText.s(slide.title)
              .animate(delay: reduce ? Duration.zero : 120.ms)
              .fadeIn(duration: reduce ? Duration.zero : 400.ms)
              .slideY(begin: reduce ? 0 : 0.25, end: 0, curve: Curves.easeOut),
          const SizedBox(height: Sp.s12),
          // Onboarding body reads at a larger size with full contrast (NOT
          // muted): this is the first thing people read and the muted gray
          // tested as hard to see. Bumped one notch above the in-app body.
          Text(
            slide.body,
            style: context.textStyles.bodyLarge?.copyWith(
              fontSize: 18,
              height: 1.5,
              color: context.colors.onSurface,
            ),
          )
              .animate(delay: reduce ? Duration.zero : 240.ms)
              .fadeIn(duration: reduce ? Duration.zero : 400.ms)
              .slideY(begin: reduce ? 0 : 0.25, end: 0, curve: Curves.easeOut),
        ],
      ),
    );
  }

  /// The fallback hero: a big rounded gradient card with a glowing icon, used
  /// when a slide has no custom [TourSlide.hero] (e.g. before real screenshots
  /// are wired in).
  Widget _iconHero(BuildContext context) {
    final accent = slide.accent;
    return Container(
      width: 180,
      height: 180,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.9),
            accent.withValues(alpha: 0.5),
          ],
        ),
        borderRadius: BorderRadius.circular(Rd.xl),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.35),
            blurRadius: 40,
            spreadRadius: 4,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Icon(slide.icon, size: 80, color: Colors.white),
    );
  }
}

/// The default tour slides — SMS first (the headline feature per the client),
/// then photo estimate, materials, schedule. Built with localized copy.
List<TourSlide> defaultTourSlides(BuildContext context) {
  final l10n = context.l10n;
  final accent = context.portal.accent;
  return [
    TourSlide(
      icon: AppIcons.messages,
      title: l10n.tourSmsTitle,
      body: l10n.tourSmsBody,
      accent: accent,
    ),
    TourSlide(
      icon: AppIcons.camera,
      title: l10n.tourPhotoTitle,
      body: l10n.tourPhotoBody,
      accent: const Color(0xFF7C3AED),
    ),
    TourSlide(
      icon: AppIcons.quote,
      title: l10n.tourMaterialsTitle,
      body: l10n.tourMaterialsBody,
      accent: const Color(0xFFEA580C),
    ),
    TourSlide(
      icon: AppIcons.scheduleFill,
      title: l10n.tourScheduleTitle,
      body: l10n.tourScheduleBody,
      accent: const Color(0xFF0891B2),
    ),
  ];
}

const _onboardingDir = 'assets/images/onboarding';

/// Brand accents reused across the role tours so each slide reads distinctly.
const _accentTeal = Color(0xFF0F766E);
const _accentViolet = Color(0xFF7C3AED);
const _accentOrange = Color(0xFFEA580C);
const _accentCyan = Color(0xFF0891B2);
const _accentIndigo = Color(0xFF4F46E5);

/// Service Pro tour (6 slides), in the exact order the product owner asked for
/// and tied to features that really ship:
///   1. messenger + map (every job/customer in one inbox, with distance)
///   2. set your hours + rate (jobs book inside your rules)
///   3. texts become booked jobs (paste/long-press → auto-filled job)
///   4. one-tap reply with your open times (you add the price)
///   5. photo → organized material list (client sees ONE fair total)
///   6. refer this job to a nearby pro (you're part of a local crew)
/// Each slide shows a framed real screenshot ([PhoneFramedShot]), falling back
/// to a calm placeholder until the asset is wired in.
List<TourSlide> proTourSlides(BuildContext context) {
  final l10n = context.l10n;
  TourSlide slide(String file, IconData icon, String title, String body,
          Color accent) =>
      TourSlide(
        icon: icon,
        hero: PhoneFramedShot(asset: '$_onboardingDir/$file', accent: accent),
        title: title,
        body: body,
        accent: accent,
      );
  return [
    // 1. The first impression: a familiar messenger that has already turned
    //    conversations into organized jobs + customers (not a blank scheduler).
    slide('pro_messenger.png', AppIcons.messages,
        l10n.tourProMessengerTitle, l10n.tourProMessengerBody, _accentCyan),
    // 2. The hero move: paste a text → a booked job, priced and ready to quote.
    slide('pro_texttojob.png', AppIcons.sparkle,
        l10n.tourProTextToJobTitle, l10n.tourProTextToJobBody, _accentIndigo),
    // 3. Your own business line: it answers customers and books work for you.
    slide('pro_businessline.png', AppIcons.phone,
        l10n.tourProBusinessLineTitle, l10n.tourProBusinessLineBody,
        _accentCyan),
    // 4. Set hours + rate once; jobs book inside your rules.
    slide('pro_schedule.png', AppIcons.scheduleFill,
        l10n.tourProScheduleTitle, l10n.tourProScheduleBody, _accentTeal),
    // 5. Photo → quote with materials + a fair AI price; flows on to an invoice.
    slide('pro_materials.png', AppIcons.quote, l10n.tourProEstimateTitle,
        l10n.tourProEstimateBody, _accentOrange),
    // 6. Pass a job you can't take to a nearby pro.
    slide('pro_refer.png', AppIcons.share, l10n.tourProReferTitle,
        l10n.tourProReferBody, _accentViolet),
  ];
}

/// Consumer tour (2 slides): photo+ZIP → estimate+times, then browse
/// before/after work nationwide and book a similar service in one tap.
List<TourSlide> consumerTourSlides(BuildContext context) {
  final l10n = context.l10n;
  TourSlide slide(String file, IconData icon, String title, String body,
          Color accent) =>
      TourSlide(
        icon: icon,
        hero: PhoneFramedShot(asset: '$_onboardingDir/$file', accent: accent),
        title: title,
        body: body,
        accent: accent,
      );
  return [
    slide('consumer_estimate.png', AppIcons.camera,
        l10n.tourConsumerEstimateTitle, l10n.tourConsumerEstimateBody,
        _accentIndigo),
    slide('consumer_browse.png', AppIcons.social,
        l10n.tourConsumerBrowseTitle, l10n.tourConsumerBrowseBody,
        _accentTeal),
  ];
}
