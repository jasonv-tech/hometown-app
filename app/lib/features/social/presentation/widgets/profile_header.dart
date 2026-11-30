import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/avatar_tile.dart';
import 'package:hometown_workforce/core/widgets/status_pill.dart';

/// A premium, Instagram-grade profile header used by both the public contractor
/// profile and the signed-in user's own portfolio tab. A soft gradient cover,
/// a ringed avatar overlapping it, a bold three-up stat row, name + verified +
/// rating + bio, an "open to collaborate" pill, and a slot for action buttons.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    required this.name,
    required this.avatarUrl,
    required this.posts,
    required this.followers,
    required this.following,
    this.coverUrl,
    this.onEditCover,
    this.verified = false,
    this.rating,
    this.reviewCount = 0,
    this.headline,
    this.bio,
    this.yearsExperience,
    this.availableForCollab = false,
    this.actions,
    super.key,
  });

  final String name;
  final String? avatarUrl;

  /// Optional cover photo (Twitter-style banner). Falls back to a gradient.
  final String? coverUrl;

  /// When set, a camera button on the cover invites the owner to change it.
  final VoidCallback? onEditCover;
  final int posts;
  final int followers;
  final int following;
  final bool verified;
  final double? rating;
  final int reviewCount;
  final String? headline;
  final String? bio;
  final int? yearsExperience;
  final bool availableForCollab;

  /// Action row (Follow/Message, or Edit/Share) rendered under the identity.
  final Widget? actions;

  static String _compact(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return '$n';
  }

  /// True when the bio already says what the headline says, so we don't show
  /// the same line twice. Normalizes case/punctuation and checks containment.
  static bool _bioCovers(String headline, String? bio) {
    String norm(String s) => s
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final h = norm(headline);
    final b = norm(bio ?? '');
    if (h.isEmpty) return true;
    return b == h || b.contains(h);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = context.portal.accent;
    // A taller banner with a smaller avatar overlapping ~1/3 of it — the
    // Instagram/Cash App proportion. The old 96/92 made the avatar look like it
    // was biting a tiny banner and half-hanging into empty space.
    const cover = 140.0;
    const avatar = 84.0;
    const overlap = avatar * 0.4; // how far the avatar dips below the cover

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Cover + overlapping ringed avatar.
        SizedBox(
          height: cover + overlap + Sp.s4,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(Rd.large),
                ),
                child: SizedBox(
                  height: cover,
                  width: double.infinity,
                  child: (coverUrl != null && coverUrl!.isNotEmpty)
                      ? Image.network(
                          coverUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              _GradientCover(accent: accent),
                          loadingBuilder: (_, child, p) => p == null
                              ? child
                              : _GradientCover(accent: accent),
                        )
                      : _GradientCover(accent: accent),
                ),
              ),
              if (onEditCover != null)
                Positioned(
                  right: Sp.s10,
                  top: Sp.s10,
                  child: GestureDetector(
                    onTap: onEditCover,
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.photo_camera_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: Sp.s16,
                top: cover - (avatar - overlap),
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.colors.surface,
                  ),
                  child: AvatarTile(
                    label: name,
                    imageUrl: avatarUrl,
                    size: avatar - 6,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Sp.s12),
        // Stats as a full-width row below the avatar (Instagram-style) — never
        // crammed into the narrow gap beside it, which overflowed in other
        // languages.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Sp.s16),
          child: Row(
            children: [
              Expanded(
                child: _Stat(
                  value: _compact(posts),
                  label: l10n.contractorStatProjects,
                ),
              ),
              Expanded(
                child: _Stat(
                  value: _compact(followers),
                  label: l10n.profileFollowersLabel,
                ),
              ),
              Expanded(
                child: _Stat(
                  value: _compact(following),
                  label: l10n.profileFollowingLabel,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Sp.s10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Sp.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(child: TitleText.m(name, maxLines: 1)),
                  if (verified) ...[
                    const SizedBox(width: Sp.s6),
                    Icon(AppIcons.verified, size: 18, color: accent),
                  ],
                ],
              ),
              // Headline only when it adds something the bio doesn't already
              // say — otherwise the same line shows twice (e.g. "Pintor pro
              // Austin" as both headline and bio). Covers the bio containing
              // the headline, not just exact matches.
              if (headline != null &&
                  headline!.trim().isNotEmpty &&
                  !_bioCovers(headline!, bio)) ...[
                const SizedBox(height: Sp.s2),
                BodyText.s(headline!, muted: true),
              ],
              if (rating != null) ...[
                const SizedBox(height: Sp.s6),
                Row(
                  children: [
                    Icon(AppIcons.star, size: 15, color: accent),
                    const SizedBox(width: Sp.s4),
                    BodyText.s(
                      '${rating!.toStringAsFixed(1)} ($reviewCount)',
                      muted: true,
                    ),
                  ],
                ),
              ],
              if (yearsExperience != null && yearsExperience! > 0) ...[
                const SizedBox(height: Sp.s6),
                Row(
                  children: [
                    Icon(AppIcons.verified, size: 15, color: accent),
                    const SizedBox(width: Sp.s4),
                    BodyText.s(
                      l10n.profileYearsExperience(yearsExperience!),
                      muted: true,
                    ),
                  ],
                ),
              ],
              if (bio != null && bio!.isNotEmpty) ...[
                const SizedBox(height: Sp.s8),
                BodyText.m(bio!),
              ],
              if (availableForCollab) ...[
                const SizedBox(height: Sp.s10),
                StatusPill(
                  l10n.profileAvailableForCollab,
                  tone: PillTone.success,
                ),
              ],
              if (actions != null) ...[
                const SizedBox(height: Sp.s14),
                actions!,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The fallback cover when there's no banner photo. A dark tonal surface with
/// a subtle accent wash — NOT a saturated teal block (which read as "another
/// design" and fought the rest of the app). Consistent with the home hero.
class _GradientCover extends StatelessWidget {
  const _GradientCover({required this.accent});
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        // Low-saturation tonal base...
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(
              accent.withValues(alpha: 0.22),
              c.surfaceContainerHigh,
            ),
            c.surfaceContainerHigh,
          ],
        ),
        // ...a hairline at the bottom so the banner is anchored against the
        // page instead of dissolving into it.
        border: Border(
          bottom: BorderSide(color: c.outlineVariant.withValues(alpha: 0.4)),
        ),
      ),
      // ...plus a soft top-left glow for depth (tonal ≠ flat).
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-0.8, -0.9),
            radius: 1.1,
            colors: [
              accent.withValues(alpha: 0.18),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    // Keep the value fully legible (a dim "0" reads as broken/disabled, not as
    // "nothing yet"). FittedBox + single-line label keep it overflow-proof in
    // every language and screen width.
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: context.textStyles.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: Sp.s2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: context.textStyles.bodySmall?.copyWith(
            color: context.colors.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
}
