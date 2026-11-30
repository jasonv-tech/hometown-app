import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/forms/fields/app_address_field.dart';
import 'package:hometown_workforce/core/forms/fields/app_email_field.dart';
import 'package:hometown_workforce/core/forms/fields/app_phone_field.dart';
import 'package:hometown_workforce/core/forms/form_controller.dart';
import 'package:hometown_workforce/core/maps/map_preview.dart';
import 'package:hometown_workforce/core/maps/maps_api.dart';
import 'package:hometown_workforce/core/widgets/app_form_sheet.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text_field.dart';
import 'package:hometown_workforce/features/customers/data/customers_repository.dart';

/// Bottom-sheet form to add or edit a customer offline. Now fully dynamic:
/// live phone formatting + country selector, Google Places address autocomplete
/// with an inline map preview, email domain suggestions + validation, and a
/// save button that stays blocked until the form is valid. Writes through the
/// repository (Drift + outbox) and pops `true` on success.
class NewCustomerSheet extends ConsumerStatefulWidget {
  const NewCustomerSheet({super.key, this.existing, this.initialName});

  final Customer? existing;

  /// Pre-fills the first-name field (e.g. the query typed in a customer picker).
  final String? initialName;

  /// Presents the sheet. Returns the created/updated customer id (or null on
  /// dismiss) so callers can select it immediately.
  static Future<int?> show(
    BuildContext context, {
    Customer? existing,
    String? initialName,
  }) =>
      AppFormSheet.show<int>(
        context,
        title: existing == null
            ? context.l10n.customerNew
            : context.l10n.customerEdit,
        child: NewCustomerSheet(existing: existing, initialName: initialName),
      );

  @override
  ConsumerState<NewCustomerSheet> createState() => _NewCustomerSheetState();
}

class _NewCustomerSheetState extends ConsumerState<NewCustomerSheet> {
  late final _first = TextEditingController(
    text: widget.existing?.firstName ?? widget.initialName ?? '',
  );
  late final _last = TextEditingController(text: widget.existing?.lastName ?? '');
  late final _phone = TextEditingController(text: widget.existing?.phone ?? '');
  late final _email = TextEditingController(text: widget.existing?.email ?? '');
  late final _address = TextEditingController(
    text: widget.existing?.address ?? '',
  );

  final _form = FormController();
  GeoPlace? _place; // resolved coords for the inline map preview
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    for (final c in [_first, _phone, _email, _address]) {
      c.addListener(_sync);
    }
  }

  bool _fieldsReady = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Register validated fields once, here (l10n is available, and we avoid
    // mutating validator lists on every build). Validators are mutable lists.
    if (_fieldsReady) return;
    _fieldsReady = true;
    final l10n = context.l10n;
    _form
      ..field('first', required: true).requiredMessage = l10n.fieldRequired
      ..field('phone', validators: [
        Validators.minDigits(7, l10n.fieldInvalidPhone),
      ])
      ..field('email', validators: [
        Validators.email(l10n.fieldInvalidEmail),
      ])
      ..field('address');
    _sync();
  }

  void _sync() {
    _form.field('first').setValue(_first.text);
    _form.field('phone').setValue(_phone.text);
    _form.field('email').setValue(_email.text);
    _form.field('address').setValue(_address.text);
  }

  @override
  void dispose() {
    for (final c in [_first, _last, _phone, _email, _address]) {
      c.dispose();
    }
    _form.dispose();
    super.dispose();
  }

  String? _trim(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _save() async {
    if (_saving) return;
    if (!_form.isValid) {
      _form.revealAll();
      setState(() {});
      return;
    }
    final first = _first.text.trim();
    setState(() => _saving = true);
    final repo = ref.read(customersRepositoryProvider);
    final result = widget.existing == null
        ? await repo.create(
            firstName: first,
            lastName: _trim(_last),
            phone: _trim(_phone),
            email: _trim(_email),
            address: _trim(_address),
          )
        : await repo.update(
            widget.existing!.copyWith(
              firstName: first,
              lastName: Value(_trim(_last)),
              phone: Value(_trim(_phone)),
              email: Value(_trim(_email)),
              address: Value(_trim(_address)),
            ),
          );
    if (!mounted) return;
    result.fold(
      (value) {
        // On create, `value` is the new customer id; on edit, reuse existing id.
        final id = widget.existing?.id ?? (value is int ? value : null);
        AppSnackBar.success(context, context.l10n.customerSaved);
        Navigator.of(context).pop(id);
      },
      (f) {
        setState(() => _saving = false);
        AppSnackBar.show(context, f.localized(context.l10n), isError: true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppTextField(
                label: l10n.customerFirstName,
                controller: _first,
                autofocus: widget.existing == null,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
              ),
            ),
            const SizedBox(width: Sp.s12),
            Expanded(
              child: AppTextField(
                label: l10n.customerLastName,
                controller: _last,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
              ),
            ),
          ],
        ),
        const SizedBox(height: Sp.s14),
        AppPhoneField(
          label: l10n.customerPhone,
          controller: _phone,
          errorText: _form.field('phone').visibleError,
          onChanged: (_) {
            _form.field('phone').touch();
            setState(() {});
          },
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: Sp.s14),
        AppEmailField(
          label: l10n.customerEmail,
          controller: _email,
          errorText: _form.field('email').visibleError,
          onChanged: (_) {
            _form.field('email').touch();
            setState(() {});
          },
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: Sp.s14),
        AppAddressField(
          label: l10n.customerAddress,
          controller: _address,
          onResolved: (place) => setState(() => _place = place),
          onChanged: (_) => setState(() {}),
        ),
        if (_place != null) ...[
          const SizedBox(height: Sp.s12),
          MapPreview(
            lat: _place!.lat,
            lng: _place!.lng,
            height: 140,
            label: l10n.customerAddress,
          ),
        ],
        const SizedBox(height: Sp.s20),
        ListenableBuilder(
          listenable: _form,
          builder: (context, _) {
            final canSave = _form.isValid && !_saving;
            return FilledButton(
              onPressed: canSave ? _save : null,
              child: Text(l10n.commonSave),
            );
          },
        ),
      ],
    );
  }
}
