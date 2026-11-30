import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/features/home_contractor/data/profile_completeness_repository.dart';

/// Dashboard nudge: when the contractor's profile is missing something that
/// actually gates a feature (public jobs, the business line, payouts), surface
/// the single highest-impact gap and route into the profile editor. Hidden
/// while loading/erroring and once nothing blocking remains.
class ProfileCompletenessCard extends ConsumerWidget {
  const ProfileCompletenessCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(profileCompletenessProvider).value;
    if (data == null) return const SizedBox.shrink();
    final blocking = data.missing.where((m) => m.isBlocking).toList();
    if (blocking.isEmpty) return const SizedBox.shrink();

    final l10n = context.l10n;
    final top = blocking.first;
    return Padding(
      padding: const EdgeInsets.only(top: Sp.s16),
      child: SectionCard(
        tonal: true,
        onTap: () => context.push(AppRoutes.editProfile.path),
        child: Row(
          children: [
            Icon(AppIcons.mapPin, size: 20, color: context.portal.accent),
            const SizedBox(width: Sp.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TitleText.s(l10n.dashCompleteProfileTitle),
                  const SizedBox(height: Sp.s2),
                  BodyText.s(_localizedWhy(l10n, top), muted: true),
                  // Hint there's more than one gap without listing them all.
                  if (blocking.length > 1) ...[
                    const SizedBox(height: Sp.s4),
                    LabelText.s(
                      '+${blocking.length - 1}',
                      color: context.portal.accentStrong,
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              AppIcons.chevronRight,
              size: 16,
              color: context.colors.onSurface.withValues(alpha: 0.4),
            ),
          ],
        ),
      ),
    );
  }

  /// The backend sends an English `why`; localize by the stable `key` so a
  /// Spanish user doesn't see English. Falls back to the backend text for any
  /// key we don't have a translation for yet (forward-compatible).
  String _localizedWhy(AppLocalizations l10n, MissingField m) =>
      switch (m.key) {
        'first_name' => l10n.completenessWhyFirstName,
        'last_name' => l10n.completenessWhyLastName,
        'phone' => l10n.completenessWhyPhone,
        'service_address' => l10n.completenessWhyServiceAddress,
        'zipcode' => l10n.completenessWhyZipcode,
        'business_name' => l10n.completenessWhyBusinessName,
        'service_area' => l10n.completenessWhyServiceArea,
        'primary_specialty' => l10n.completenessWhyPrimarySpecialty,
        'verification' => l10n.completenessWhyVerification,
        _ => m.why,
      };
}
