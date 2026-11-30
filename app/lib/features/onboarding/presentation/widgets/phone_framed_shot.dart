import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';

/// A zoomed-in slice of a real app screen, framed as a clean device card
/// (rounded dark bezel + soft brand glow), used as the hero of an onboarding
/// slide. The assets are pre-cropped to the most meaningful detail and shown
/// WIDE so the text is actually readable — a full-screen phone mockup shrinks
/// the UI text to an unreadable size, which was the original complaint.
class PhoneFramedShot extends StatelessWidget {
  const PhoneFramedShot({
    required this.asset,
    this.accent,
    super.key,
  });

  /// Asset path, e.g. `assets/images/onboarding/availability.png`.
  final String asset;

  /// Optional accent for the ambient glow behind the frame.
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final glow = accent ?? Theme.of(context).colorScheme.primary;
    const bezel = 8.0;
    // Take most of the slide width so the cropped detail reads large. Capped so
    // it never dominates the title/body beneath it.
    final width = (MediaQuery.sizeOf(context).width - Sp.s32 * 2)
        .clamp(0.0, 360.0);

    return Container(
      width: width,
      padding: const EdgeInsets.all(bezel),
      decoration: BoxDecoration(
        color: const Color(0xFF16161A),
        borderRadius: BorderRadius.circular(Rd.xl + bezel),
        border: Border.all(color: const Color(0xFF2C2C34), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: glow.withValues(alpha: 0.28),
            blurRadius: 48,
            spreadRadius: 2,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Rd.xl),
        child: Image.asset(
          asset,
          fit: BoxFit.fitWidth,
          alignment: Alignment.topCenter,
          // Never show a broken-image glyph on the first screen people see;
          // fall back to a calm placeholder if the asset is missing.
          errorBuilder: (context, _, _) => AspectRatio(
            aspectRatio: 1.4,
            child: ColoredBox(
              color: glow.withValues(alpha: 0.12),
              child: Icon(
                Icons.image_outlined,
                color: glow.withValues(alpha: 0.5),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
