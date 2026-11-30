import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/constants/service_categories.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/avatar_tile.dart';
import 'package:hometown_workforce/features/discover/data/discover_repository.dart';
import 'package:hometown_workforce/features/discover/presentation/widgets/before_after_slider.dart';

/// Immersive before/after detail. Opens when a showcase card is tapped: a
/// draggable compare slider for each before/after pair (swipe through pairs),
/// the pro + location, and one-tap booking. The "wow" surface of the feature.
class BeforeAfterDetailPage extends ConsumerStatefulWidget {
  const BeforeAfterDetailPage({required this.item, super.key});

  final BeforeAfterItem item;

  @override
  ConsumerState<BeforeAfterDetailPage> createState() =>
      _BeforeAfterDetailPageState();
}

class _BeforeAfterDetailPageState extends ConsumerState<BeforeAfterDetailPage> {
  /// Pair the nth before photo with the nth after photo; show as many pairs as
  /// both lists share.
  List<({String before, String after})> get _pairs {
    final b = widget.item.beforePhotos;
    final a = widget.item.afterPhotos;
    final n = b.length < a.length ? b.length : a.length;
    return [for (var i = 0; i < n; i++) (before: b[i], after: a[i])];
  }

  void _book() {
    final item = widget.item;
    final title = item.serviceTitle.isNotEmpty
        ? item.serviceTitle
        : ServiceCategory.labelForSlug(context.l10n, item.serviceCategory);
    // Open the concierge pre-seeded; the appointment is created when the user
    // confirms a time — never an orphaned pending appointment on tap.
    unawaited(context.push(
      '/search/results',
      extra: {'prompt': context.l10n.discoverBookPrompt(title)},
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final item = widget.item;
    final pairs = _pairs;
    final title = item.serviceTitle.isNotEmpty
        ? item.serviceTitle
        : ServiceCategory.labelForSlug(l10n, item.serviceCategory);
    final proName = item.contractorName.trim().isEmpty
        ? l10n.feedLocalPro
        : item.contractorName;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.discoverTitle)),
      // Vertical scroll of compare sliders (one per pair) — the horizontal drag
      // belongs to the slider itself, so stacking pairs vertically avoids a
      // gesture conflict and lets the user scroll through all the work.
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          for (var i = 0; i < pairs.length; i++) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.s16, Sp.s12, Sp.s16, Sp.s4),
              child: AspectRatio(
                aspectRatio: 1,
                child: BeforeAfterSlider(
                  beforeUrl: pairs[i].before,
                  afterUrl: pairs[i].after,
                  beforeLabel: l10n.discoverBefore,
                  afterLabel: l10n.discoverAfter,
                ),
              ),
            ),
            Center(
              child: BodyText.s(
                pairs.length > 1
                    ? l10n.discoverPhotoCount(i + 1, pairs.length)
                    : l10n.discoverDragToCompare,
                muted: true,
              ),
            ),
          ],
          // No true before/after pair (e.g. only after photos) — show the
          // available photos as a plain gallery so the page is never half-empty.
          if (pairs.isEmpty)
            for (final url in [...item.afterPhotos, ...item.beforePhotos])
              Padding(
                padding:
                    const EdgeInsets.fromLTRB(Sp.s16, Sp.s12, Sp.s16, Sp.s4),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(Rd.large),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Image.network(url, fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => ColoredBox(
                              color: context.colors.surfaceContainerHighest,
                            )),
                  ),
                ),
              ),
          Padding(
            padding: const EdgeInsets.all(Sp.s20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TitleText.l(title),
                const SizedBox(height: Sp.s12),
                // Pro row → view profile.
                InkWell(
                  onTap: () => context.push('/contractor/${item.contractorId}'),
                  borderRadius: BorderRadius.circular(Rd.medium),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: Sp.s4),
                    child: Row(
                      children: [
                        AvatarTile(label: proName, size: 40),
                        const SizedBox(width: Sp.s12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TitleText.s(proName, maxLines: 1),
                              if (item.location != null)
                                BodyText.s(item.location!,
                                    muted: true, maxLines: 1),
                            ],
                          ),
                        ),
                        Icon(AppIcons.chevronRight,
                            size: 18,
                            color: context.colors.onSurface
                                .withValues(alpha: 0.4)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: Sp.s20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _book,
                    icon: const Icon(AppIcons.check, size: 18),
                    label: Text(l10n.discoverBookNow),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
