import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/forms/fields/app_phone_field.dart';
import 'package:hometown_workforce/core/forms/fields/country_codes.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/storage/hive_service.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_page_scaffold.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/app_text_field.dart';
import 'package:hometown_workforce/core/widgets/avatar_tile.dart';
import 'package:hometown_workforce/core/widgets/section_card.dart';
import 'package:hometown_workforce/features/account/data/account_repository.dart';
import 'package:hometown_workforce/features/account/presentation/change_password_sheet.dart';
import 'package:hometown_workforce/features/auth/data/auth_controller.dart';
import 'package:hometown_workforce/features/onboarding/data/onboarding_prefs.dart';
import 'package:hometown_workforce/features/profiles/data/profiles_api.dart';
import 'package:image_picker/image_picker.dart';

/// Account / profile editing. Expects route '/account/edit'. Prefills from the
/// signed-in account; shows business fields only for contractors.
class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _businessName = TextEditingController();
  final _hourlyRate = TextEditingController();
  final _serviceZip = TextEditingController();
  final _serviceRadius = TextEditingController();
  // Minimum booking notice in minutes; null = platform default.
  int? _minLeadMinutes;
  // Public social profile fields.
  final _headline = TextEditingController();
  final _bio = TextEditingController();
  final _yearsExp = TextEditingController();
  bool _collab = false;
  final _trades = <String>[];
  bool _tradesPrefilled = false;
  bool _tradesDirty = false;
  Country _country = Countries.us;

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

  String _tradeLabel(BuildContext context, String key) {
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
      'flooring' => l10n.tradeFlooring,
      _ => key,
    };
  }

  bool _saving = false;
  bool _prefilled = false;

  @override
  void initState() {
    super.initState();
    // Fetch the public profile fresh (no cache) so reopening always shows the
    // latest saved headline/bio/years/collab.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_loadSocial());
      unawaited(_refreshBusiness());
    });
  }

  /// The cached session user may predate the business fields: refetch /user
  /// and fill any field the user hasn't typed into yet.
  Future<void> _refreshBusiness() async {
    await ref.read(authProvider.notifier).refreshProfile();
    if (!mounted) return;
    final user = ref.read(authProvider);
    if (user == null || !user.isContractor) return;
    setState(() {
      if (_businessName.text.trim().isEmpty) {
        _businessName.text = user.businessName ?? '';
      }
      if (_hourlyRate.text.trim().isEmpty && user.hourlyRate != null) {
        _hourlyRate.text = user.hourlyRate! == user.hourlyRate!.roundToDouble()
            ? user.hourlyRate!.toStringAsFixed(0)
            : user.hourlyRate!.toString();
      }
      if (_serviceZip.text.trim().isEmpty) {
        _serviceZip.text = user.serviceAreaZip ?? '';
      }
      if (_serviceRadius.text.trim().isEmpty) {
        _serviceRadius.text = user.serviceRadiusMi?.toString() ?? '';
      }
      _minLeadMinutes ??= user.minLeadMinutes;
    });
  }

  Future<void> _loadSocial() async {
    final user = ref.read(authProvider);
    if (user == null || !user.isContractor) return;
    // The endpoint wants the bare numeric id; the session may store 'user_<id>'.
    final myId = ref.read(ownerUserIdProvider).replaceFirst('user_', '');
    final result = await ref.read(profilesApiProvider).profile(myId);
    if (!mounted) return;
    if (result case Success(:final value)) {
      setState(() {
        _headline.text = value.headline ?? '';
        _bio.text = value.bio ?? '';
        _yearsExp.text = value.yearsExperience?.toString() ?? '';
        _collab = value.availableForCollab;
      });
    }
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _phone.dispose();
    _businessName.dispose();
    _hourlyRate.dispose();
    _serviceZip.dispose();
    _serviceRadius.dispose();
    _headline.dispose();
    _bio.dispose();
    _yearsExp.dispose();
    super.dispose();
  }

  void _prefill() {
    final user = ref.read(authProvider);
    if (user == null || _prefilled) return;
    _firstName.text = user.firstName;
    _lastName.text = user.lastName ?? '';
    _email.text = user.email ?? '';
    // As the field shows a number, without the +1 it already has.
    _phone.text = PhoneValue.display(_country, user.phone);
    _businessName.text = user.businessName ?? '';
    _hourlyRate.text = user.hourlyRate == null
        ? ''
        : (user.hourlyRate! == user.hourlyRate!.roundToDouble()
              ? user.hourlyRate!.toStringAsFixed(0)
              : user.hourlyRate!.toString());
    _serviceZip.text = user.serviceAreaZip ?? '';
    _serviceRadius.text = user.serviceRadiusMi?.toString() ?? '';
    _prefilled = true;
  }

  /// Load the contractor's trades from the same prefs onboarding wrote them to.
  void _prefillTrades() {
    if (_tradesPrefilled) return;
    _trades
      ..clear()
      ..addAll(ref.read(onboardingPrefsProvider).trades);
    _tradesPrefilled = true;
  }

  void _toggleTrade(String key) => setState(() {
    _tradesDirty = true;
    _trades.contains(key) ? _trades.remove(key) : _trades.add(key);
  });

  // 4h, 8h, 12h, 1 day, 2 days, 4 days — Jason's requested range.
  static const _leadTimeOptions = [240, 480, 720, 1440, 2880, 5760];

  String _leadTimeText(AppLocalizations l10n, int minutes) {
    if (minutes < 1440) return l10n.leadTimeHours(minutes ~/ 60);
    if (minutes == 1440) return l10n.leadTimeOneDay;
    return l10n.leadTimeDays(minutes ~/ 1440);
  }

  Future<void> _save() async {
    final user = ref.read(authProvider);
    final isContractor = user?.isContractor ?? false;
    setState(() => _saving = true);
    final repo = ref.read(accountRepositoryProvider);
    final result = await repo.updateProfile(
      firstName: _firstName.text.trim(),
      lastName: _lastName.text.trim(),
      // Email is shown read-only, but the API requires it — send it unchanged.
      email: _email.text.trim(),
      phone: PhoneValue.e164(_country, _phone.text),
      businessName: isContractor && _businessName.text.trim().isNotEmpty
          ? _businessName.text.trim()
          : null,
      hourlyRate: isContractor
          ? double.tryParse(_hourlyRate.text.trim())
          : null,
      serviceAreaZip: isContractor && _serviceZip.text.trim().isNotEmpty
          ? _serviceZip.text.trim()
          : null,
      serviceRadiusMi: isContractor
          ? int.tryParse(_serviceRadius.text.trim())
          : null,
      trades: isContractor && _tradesDirty ? _trades.toList() : null,
      // Contractors send their chosen lead time (null clears to default);
      // non-contractors omit it entirely.
      minLeadMinutes: isContractor ? _minLeadMinutes : kOmit,
    );
    // Contractors also save their trades + public social profile.
    if (isContractor && result is Success) {
      ref.read(onboardingPrefsProvider).trades = _trades.toList();
      await repo.updateSocialProfile(
        headline: _headline.text.trim(),
        bioLong: _bio.text.trim(),
        yearsExperience: int.tryParse(_yearsExp.text.trim()),
        availableForCollab: _collab,
      );
      // Refresh the profile so the new values show immediately.
      final myId = ref.read(ownerUserIdProvider);
      ref.invalidate(contractorProfileProvider(myId));
    }
    if (!mounted) return;
    setState(() => _saving = false);
    switch (result) {
      case Success():
        unawaited(ref.read(authProvider.notifier).refreshProfile());
        AppSnackBar.success(context, context.l10n.profileSaved);
      case Fail(:final failure):
        AppSnackBar.show(
          context,
          failure.localized(context.l10n),
          isError: true,
        );
    }
  }

  Future<void> _changePhoto() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;
    final result = await ref
        .read(accountRepositoryProvider)
        .uploadAvatar(picked.path);
    if (!mounted) return;
    switch (result) {
      case Success(:final value):
        // Apply the cloud URL instantly, then refetch /user as the source of
        // truth, and refresh the profile provider so every avatar updates.
        if (value != null) {
          await ref.read(authProvider.notifier).setAvatarUrl(value);
        }
        await ref.read(authProvider.notifier).refreshProfile();
        ref.invalidate(
          contractorProfileProvider(ref.read(ownerUserIdProvider)),
        );
        if (mounted) AppSnackBar.success(context, context.l10n.profileSaved);
      case Fail(:final failure):
        AppSnackBar.show(
          context,
          failure.localized(context.l10n),
          isError: true,
        );
    }
  }

  Future<void> _changePassword() async {
    final changed = await ChangePasswordSheet.show(context);
    if ((changed ?? false) && mounted) {
      AppSnackBar.success(context, context.l10n.profileSaved);
    }
  }

  Future<void> _deleteAccount() async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.profileDeleteAccount),
        content: Text(l10n.profileDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.profileDeleteAccount),
          ),
        ],
      ),
    );
    if (!(ok ?? false) || !mounted) return;
    final result = await ref.read(accountRepositoryProvider).deleteAccount();
    if (!mounted) return;
    switch (result) {
      case Success():
        // Deleting the account also wipes local personal data (store policy:
        // account deletion must actually delete the user's data).
        try {
          await ref.read(appDatabaseProvider).wipeAllData();
        } on Exception catch (_) {}
        await Future.wait([
          HiveService.session.clear(),
          HiveService.cache.clear(),
          HiveService.entitlements.clear(),
          HiveService.discovery.clear(),
        ]);
        await ref.read(authProvider.notifier).signOut();
        if (mounted) {
          AppSnackBar.success(context, context.l10n.profileDeleteLocalDone);
        }
      case Fail(:final failure):
        AppSnackBar.show(
          context,
          failure.localized(context.l10n),
          isError: true,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = ref.watch(authProvider);
    _prefill();
    final isContractor = user?.isContractor ?? false;
    // Trades come from local prefs; the public-profile fields are loaded fresh
    // in initState via _loadSocial.
    if (isContractor) _prefillTrades();

    return AppPageScaffold(
      title: l10n.profileTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionCard(
            child: Row(
              children: [
                AvatarTile(label: user?.displayName ?? '?', size: 56),
                const SizedBox(width: Sp.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TitleText.s(user?.displayName ?? ''),
                      const SizedBox(height: Sp.s4),
                      TextButton.icon(
                        onPressed: _changePhoto,
                        icon: const Icon(AppIcons.camera, size: IconSz.chip),
                        label: Flexible(child: Text(l10n.profileChangePhoto)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Sp.s20),
          AppTextField(
            label: l10n.profileFirstName,
            controller: _firstName,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: Sp.s16),
          AppTextField(
            label: l10n.profileLastName,
            controller: _lastName,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: Sp.s16),
          // Email is the account identity — shown read-only, not editable here.
          AppTextField(
            label: l10n.profileEmail,
            controller: _email,
            readOnly: true,
          ),
          const SizedBox(height: Sp.s4),
          BodyText.s(l10n.profileEmailLocked, muted: true),
          const SizedBox(height: Sp.s16),
          AppPhoneField(
            label: l10n.profilePhone,
            controller: _phone,
            onCountryChanged: (c) => _country = c,
            textInputAction: TextInputAction.next,
          ),
          if (isContractor) ...[
            const SizedBox(height: Sp.s16),
            AppTextField(
              label: l10n.profileBusinessName,
              controller: _businessName,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: Sp.s16),
            AppTextField(
              label: l10n.profileHourlyRate,
              controller: _hourlyRate,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
              ],
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: Sp.s16),
            AppTextField(
              label: l10n.profileServiceZip,
              controller: _serviceZip,
              hint: l10n.profileServiceZipHint,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(5),
              ],
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: Sp.s4),
            BodyText.s(l10n.profileServiceZipDesc, muted: true),
            const SizedBox(height: Sp.s16),
            AppTextField(
              label: l10n.profileServiceRadius,
              controller: _serviceRadius,
              hint: l10n.profileServiceRadiusHint,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(3),
              ],
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: Sp.s16),
            LabelText.s(l10n.leadTimeLabel),
            const SizedBox(height: Sp.s8),
            DropdownButtonFormField<int?>(
              initialValue: _minLeadMinutes,
              isExpanded: true,
              items: [
                DropdownMenuItem(child: Text(l10n.leadTimeDefault)),
                for (final m in _leadTimeOptions)
                  DropdownMenuItem(
                    value: m,
                    child: Text(_leadTimeText(l10n, m)),
                  ),
              ],
              onChanged: (v) => setState(() => _minLeadMinutes = v),
            ),
            const SizedBox(height: Sp.s4),
            BodyText.s(l10n.leadTimeHelp, muted: true),
            // ── Public profile (what clients & peers see) ──
            const SizedBox(height: Sp.s32),
            LabelText.s(l10n.profilePublicSection, uppercase: true),
            const SizedBox(height: Sp.s12),
            LabelText.s(l10n.profileTrades),
            const SizedBox(height: Sp.s8),
            Wrap(
              spacing: Sp.s8,
              runSpacing: Sp.s8,
              children: [
                for (final key in _tradeKeys)
                  FilterChip(
                    label: Text(_tradeLabel(context, key)),
                    selected: _trades.contains(key),
                    onSelected: (_) => _toggleTrade(key),
                  ),
              ],
            ),
            const SizedBox(height: Sp.s16),
            AppTextField(
              label: l10n.profileHeadline,
              controller: _headline,
              hint: l10n.profileHeadlineHint,
              inputFormatters: [LengthLimitingTextInputFormatter(160)],
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: Sp.s16),
            AppTextField(
              label: l10n.profileBio,
              controller: _bio,
              hint: l10n.profileBioHint,
              maxLines: 4,
              inputFormatters: [LengthLimitingTextInputFormatter(600)],
            ),
            const SizedBox(height: Sp.s16),
            AppTextField(
              label: l10n.profileYearsExpLabel,
              controller: _yearsExp,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(2),
              ],
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: Sp.s8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _collab,
              onChanged: (v) => setState(() => _collab = v),
              title: Text(l10n.profileAvailableForCollab),
              subtitle: Text(l10n.profileCollabHint),
            ),
          ],
          const SizedBox(height: Sp.s24),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(l10n.profileSave),
          ),
          const SizedBox(height: Sp.s12),
          OutlinedButton.icon(
            onPressed: _changePassword,
            icon: const Icon(AppIcons.lock, size: IconSz.chip),
            label: Flexible(child: Text(l10n.profileChangePassword)),
          ),
          const SizedBox(height: Sp.s32),
          LabelText.s(l10n.profileDangerZone, uppercase: true),
          const SizedBox(height: Sp.s8),
          SectionCard(
            child: Column(
              children: [
                _DangerRow(
                  icon: AppIcons.signOut,
                  label: l10n.profileSignOut,
                  onTap: () => ref.read(authProvider.notifier).signOut(),
                ),
                const Divider(height: Sp.s24),
                _DangerRow(
                  icon: AppIcons.close,
                  label: l10n.profileDeleteAccount,
                  destructive: true,
                  onTap: _deleteAccount,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DangerRow extends StatelessWidget {
  const _DangerRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? context.colors.error : context.colors.onSurface;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Sp.s4),
        child: Row(
          children: [
            Icon(icon, size: IconSz.base, color: color),
            const SizedBox(width: Sp.s12),
            Expanded(child: TitleText.s(label, color: color)),
            Icon(
              AppIcons.chevronRight,
              size: IconSz.chip,
              color: context.colors.onSurface.withValues(alpha: 0.4),
            ),
          ],
        ),
      ),
    );
  }
}
