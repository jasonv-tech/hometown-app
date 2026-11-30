import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/forms/fields/app_phone_field.dart';
import 'package:hometown_workforce/core/forms/fields/app_search_picker.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/widgets/app_form_sheet.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/app_text_field.dart';
import 'package:hometown_workforce/features/auth/data/auth_controller.dart';
import 'package:hometown_workforce/features/chat/data/chat_repository.dart';
import 'package:hometown_workforce/features/customers/data/customers_repository.dart';
import 'package:hometown_workforce/features/customers/presentation/new_customer_sheet.dart';

/// Bottom-sheet composer to start a brand-new SMS conversation straight from
/// the inbox. One hybrid "To:" field — type a customer's name to get live
/// suggestions from the local book, or type any 10-digit number directly;
/// either resolves to a removable chip. A secondary "Search customers" action
/// opens the full picker (with inline create). Send stays blocked until
/// there's a valid recipient and a non-empty message.
class NewSmsSheet extends ConsumerStatefulWidget {
  const NewSmsSheet({super.key, this.initialCustomer, this.initialMessage});

  /// When opened from a customer's "text" action, pre-target that customer so
  /// the contractor only has to type the message.
  final Customer? initialCustomer;

  /// Optional pre-filled first message (e.g. an "on my way" ETA), so the pro
  /// confirms and sends from the business line instead of the native SMS app.
  final String? initialMessage;

  /// Presents the composer sheet, optionally pre-targeted to [customer] with a
  /// pre-filled [message].
  static Future<void> show(
    BuildContext context, {
    Customer? customer,
    String? message,
  }) =>
      AppFormSheet.show<void>(
        context,
        title: context.l10n.messengerNewSms,
        child: NewSmsSheet(initialCustomer: customer, initialMessage: message),
      );

  @override
  ConsumerState<NewSmsSheet> createState() => _NewSmsSheetState();
}

/// The resolved recipient shown as a chip: a picked customer (name + phone)
/// or a raw number typed directly.
class _Recipient {
  const _Recipient(this.e164, {this.customer});
  final String e164;
  final Customer? customer;
}

class _NewSmsSheetState extends ConsumerState<NewSmsSheet> {
  final _phone = TextEditingController();
  final _message = TextEditingController();
  _Recipient? _to;
  bool _sending = false;

  static final _letters = RegExp('[a-zA-Z]');

  @override
  void initState() {
    super.initState();
    for (final c in [_phone, _message]) {
      c.addListener(_onChanged);
    }
    final c = widget.initialCustomer;
    if (c != null) {
      final e164 = PhoneValue.normalizeE164(c.phone);
      if (e164 != null) _to = _Recipient(e164, customer: c);
    }
    // Pre-fill the standard first text (editable) unless the caller passed an
    // explicit message (e.g. an "on my way" ETA). Deferred to post-frame so
    // ref/context are ready for l10n + authProvider.
    if (widget.initialMessage != null) {
      _message.text = widget.initialMessage!;
    } else if (widget.initialCustomer == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _message.text.isEmpty) {
          _message.text = _defaultIntro(context);
        }
      });
    }
  }

  /// The standard first-text every contractor sends. Pre-filled (editable) so
  /// the pro doesn't retype it for 99% of new conversations, personalized with
  /// their name when we have it. Only used when no explicit initialMessage.
  String _defaultIntro(BuildContext context) {
    final l10n = context.l10n;
    final user = ref.read(authProvider);
    final name = user?.firstName.trim() ?? '';
    if (name.isEmpty) return l10n.newSmsIntroGeneric;
    return l10n.newSmsIntroName(name);
  }

  @override
  void dispose() {
    for (final c in [_phone, _message]) {
      c.dispose();
    }
    super.dispose();
  }

  void _onChanged() => setState(() {});

  String _displayName(Customer c) =>
      [c.firstName, c.lastName ?? ''].join(' ').trim();

  /// A strictly-valid typed number (10 NANP digits, no letters) → E.164.
  String? _typedE164() {
    final text = _phone.text;
    if (text.contains(_letters)) return null;
    final digits = PhoneValue.digitsOf(text);
    if (digits.length != 10) return null;
    return PhoneValue.normalizeE164(digits);
  }

  String _formatNational(String e164) {
    var d = PhoneValue.digitsOf(e164);
    if (d.length == 11 && d.startsWith('1')) d = d.substring(1);
    if (d.length != 10) return e164;
    return '(${d.substring(0, 3)}) ${d.substring(3, 6)}-${d.substring(6)}';
  }

  /// Live matches for the "To:" query — by name or by phone digits. Customers
  /// without a usable phone are skipped (they can't receive a text).
  List<Customer> _suggestions(List<Customer> customers) {
    final q = _phone.text.trim();
    if (q.isEmpty) return const [];
    final ql = q.toLowerCase();
    final qd = PhoneValue.digitsOf(q);
    return customers
        .where((c) {
          final phoneDigits = PhoneValue.digitsOf(c.phone ?? '');
          if (phoneDigits.isEmpty) return false;
          return _displayName(c).toLowerCase().contains(ql) ||
              (qd.isNotEmpty && phoneDigits.contains(qd));
        })
        .take(5)
        .toList();
  }

  void _chipCustomer(Customer c) {
    final e164 = PhoneValue.normalizeE164(c.phone);
    if (e164 == null) {
      AppSnackBar.show(context, context.l10n.newSmsCustomerNoPhone,
          isError: true);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _to = _Recipient(e164, customer: c);
      _phone.clear();
    });
  }

  void _chipNumber(String digits) {
    final e164 = PhoneValue.normalizeE164(digits);
    if (e164 == null) return;
    setState(() {
      _to = _Recipient(e164);
      _phone.clear();
    });
  }

  void _clearRecipient() {
    final to = _to;
    setState(() {
      _to = null;
      if (to != null && to.customer == null) {
        var d = PhoneValue.digitsOf(to.e164);
        if (d.length == 11 && d.startsWith('1')) d = d.substring(1);
        _phone.text = d;
      } else {
        _phone.clear();
      }
    });
  }

  void _onPhoneChanged(String text) {
    if (!text.contains(_letters)) {
      final digits = PhoneValue.digitsOf(text);
      if (digits.length == 10) {
        _chipNumber(digits);
        return;
      }
    }
    _onChanged();
  }

  Future<void> _openCustomerPicker() async {
    final customers = ref.read(allCustomersProvider).value ?? const [];
    final picked = await AppSearchPicker.showSheet<Customer>(
      context,
      items: customers,
      labelOf: _displayName,
      subtitleOf: (c) => c.phone ?? c.email ?? '',
      leadingIcon: AppIcons.user,
      onCreateNew: _addCustomer,
    );
    if (!mounted || picked == null) return;
    _chipCustomer(picked);
  }

  Future<void> _addCustomer(String query) async {
    final createdId = await NewCustomerSheet.show(
      context,
      initialName: query.trim().isEmpty ? null : query.trim(),
    );
    if (!mounted || createdId == null) return;
    final created = await ref
        .read(customersRepositoryProvider)
        .watchById(createdId)
        .first;
    if (!mounted || created == null) return;
    _chipCustomer(created);
  }

  Future<void> _send() async {
    if (_sending) return;
    final to = _to;
    final e164 = to?.e164 ?? _typedE164();
    final body = _message.text.trim();
    if (e164 == null || body.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => _sending = true);
    final customer = to?.customer;
    final result = await ref.read(chatRepositoryProvider).createSmsConversation(
          phoneE164: e164,
          firstMessage: body,
          customerName: customer == null ? null : _displayName(customer),
        );
    if (!mounted) return;
    result.fold(
      (id) {
        Navigator.of(context).pop();
        unawaited(context.push('${AppRoutes.messages.path}/$id'));
      },
      (f) {
        setState(() => _sending = false);
        AppSnackBar.show(context, _errorMessage(f), isError: true);
      },
    );
  }

  /// Prefer the dedicated business-line copy when the failure looks like the
  /// `no_business_line` case; otherwise fall back to the mapped error.
  String _errorMessage(Failure f) {
    final mapped = f.localized(context.l10n);
    final raw = f.displayMessage.toLowerCase();
    if (raw.contains('business') && raw.contains('line') ||
        raw.contains('no_business_line')) {
      return context.l10n.newSmsNoBusinessLine;
    }
    return mapped;
  }

  Widget _recipientChip(BuildContext context, _Recipient to) {
    final customer = to.customer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabelText.s(context.l10n.newSmsToLabel, uppercase: true),
        const SizedBox(height: Sp.s6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: Sp.s12,
            vertical: Sp.s8,
          ),
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerHighest.withValues(
              alpha: context.isDark ? 0.4 : 0.6,
            ),
            borderRadius: BorderRadius.circular(Rd.medium),
            border: Border.all(color: context.colors.outline),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: InputChip(
              avatar: Icon(
                customer != null ? AppIcons.user : AppIcons.phone,
                size: 16,
                color: context.portal.accent,
              ),
              label: Text(
                customer != null
                    ? _displayName(customer)
                    : _formatNational(to.e164),
              ),
              deleteIcon: const Icon(Icons.close, size: 16),
              onDeleted: _clearRecipient,
            ),
          ),
        ),
      ],
    );
  }

  Widget _suggestionList(BuildContext context, List<Customer> suggestions) {
    return Container(
      margin: const EdgeInsets.only(top: Sp.s8),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHighest.withValues(
          alpha: context.isDark ? 0.4 : 0.6,
        ),
        borderRadius: BorderRadius.circular(Rd.medium),
        border: Border.all(color: context.colors.outline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final c in suggestions)
            ListTile(
              dense: true,
              leading: Icon(
                AppIcons.user,
                size: 18,
                color: context.portal.accent,
              ),
              title: Text(_displayName(c)),
              subtitle: Text(c.phone ?? ''),
              onTap: () => _chipCustomer(c),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final customers = ref.watch(allCustomersProvider).value ?? const [];
    final to = _to;
    final suggestions = to == null ? _suggestions(customers) : const <Customer>[];
    final hasRecipient = to != null || _typedE164() != null;
    final canSend = hasRecipient && _message.text.trim().isNotEmpty && !_sending;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (to != null)
          _recipientChip(context, to)
        else
          AppPhoneField(
            label: l10n.newSmsToLabel,
            hintText: l10n.newSmsToHint,
            controller: _phone,
            // The business line only delivers to US/Canada numbers, so lock
            // the country to +1 — picking an international code would look
            // like it sent but never arrive.
            lockCountry: true,
            allowText: true,
            onChanged: _onPhoneChanged,
            textInputAction: TextInputAction.next,
          ),
        if (suggestions.isNotEmpty) _suggestionList(context, suggestions),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: _sending ? null : () => unawaited(_openCustomerPicker()),
            icon: const Icon(AppIcons.search, size: 16),
            label: Text(l10n.newSmsSearchCustomer),
          ),
        ),
        const SizedBox(height: Sp.s6),
        AppTextField(
          label: l10n.newSmsMessageHint,
          controller: _message,
          maxLines: 4,
        ),
        const SizedBox(height: Sp.s20),
        FilledButton(
          onPressed: canSend ? () => unawaited(_send()) : null,
          child: _sending
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.newSmsSend),
        ),
      ],
    );
  }
}
