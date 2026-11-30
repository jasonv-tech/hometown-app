import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_form_sheet.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/features/chat/data/chat_repository.dart';
import 'package:hometown_workforce/features/messenger/presentation/new_sms_sheet.dart';

/// Opens the texts already going with a customer, or about a job.
///
/// Jason, 21 Nov: "It just opens a new form to enter a new phone number... It
/// should just pull up the existing text conversation." It did whenever the
/// customer's number in the book matched the number texting, and it often does
/// not: Marisol Vance was saved as 128-555-0112, copied from the text of the
/// relative who wrote for her, and texted herself from 228-555-0112. So when
/// nothing matches, the pro picks the conversation once instead of getting a
/// blank form, and that pick is kept.
Future<void> openTexts(
  BuildContext context,
  WidgetRef ref, {
  Customer? customer,
  Job? job,
}) async {
  unawaited(HapticFeedback.selectionClick());
  final chats = ref.read(chatRepositoryProvider);
  final found = await chats.textsForJob(
    jobId: job?.id,
    appointmentRemoteId: job?.appointmentRemoteId,
    customerId: customer?.id,
    phone: customer?.phone,
  );
  if (!context.mounted) return;
  if (found != null) {
    unawaited(context.push('${AppRoutes.messages.path}/${found.id}'));
    return;
  }

  final all = await chats.smsThreads();
  if (!context.mounted) return;
  // From a customer with nothing that looks like theirs, the pro means to
  // write to them for the first time. A job always has talk behind it.
  if (all.isEmpty ||
      (job == null && likelyTexts(all, customer: customer).isEmpty)) {
    unawaited(NewSmsSheet.show(context, customer: customer));
    return;
  }

  final pick = await AppFormSheet.show<_Pick>(
    context,
    title: context.l10n.textsPickTitle,
    child: _PickTexts(threads: all, customer: customer, job: job),
  );
  if (pick == null || !context.mounted) return;
  final thread = pick.thread;
  if (thread == null) {
    unawaited(NewSmsSheet.show(context, customer: customer));
    return;
  }
  await chats.tieTexts(thread.id, jobId: job?.id, customerId: customer?.id);
  if (!context.mounted) return;
  unawaited(context.push('${AppRoutes.messages.path}/${thread.id}'));
}

/// What the pro chose: a conversation, or a new text (no thread).
class _Pick {
  const _Pick(this.thread);
  final ChatThread? thread;
}

/// The conversations most likely about this customer, ahead of the rest.
///
/// Likely: the same last seven digits (the area code is what gets mistyped),
/// the customer's name in the conversation's title, or the job's street.
@visibleForTesting
List<ChatThread> likelyTexts(
  List<ChatThread> threads, {
  Customer? customer,
  Job? job,
}) {
  String digits(String? s) => (s ?? '').replaceAll(RegExp(r'\D'), '');
  final phone = digits(customer?.phone);
  final last7 = phone.length >= 7 ? phone.substring(phone.length - 7) : null;
  final names = [customer?.firstName, customer?.lastName]
      .whereType<String>()
      .map((n) => n.trim().toLowerCase())
      .where((n) => n.length >= 3)
      .toList();
  String street(String? s) => (s ?? '')
      .toLowerCase()
      .split(RegExp(r'[\s,]+'))
      .where((w) => w.isNotEmpty)
      .take(2)
      .join(' ');
  final jobStreet = street(job?.address ?? customer?.address);

  bool likely(ChatThread t) {
    final theirs = digits(t.customerPhone);
    if (last7 != null && theirs.endsWith(last7)) return true;
    final title = '${t.sourceNumber ?? ''} ${t.apptCustomerName ?? ''}'
        .toLowerCase();
    if (names.any(title.contains)) return true;
    return jobStreet.contains(' ') && street(t.apptAddress) == jobStreet;
  }

  return threads.where(likely).toList();
}

class _PickTexts extends StatelessWidget {
  const _PickTexts({required this.threads, this.customer, this.job});

  final List<ChatThread> threads;
  final Customer? customer;
  final Job? job;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final likely = likelyTexts(threads, customer: customer, job: job);
    final rest = threads.where((t) => !likely.contains(t)).toList();
    final name = [
      customer?.firstName,
      customer?.lastName,
    ].whereType<String>().join(' ').trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BodyText.s(
          name.isEmpty ? l10n.textsPickHint : l10n.textsPickHintFor(name),
          muted: true,
        ),
        const SizedBox(height: Sp.s16),
        if (likely.isNotEmpty) ...[
          LabelText.s(l10n.textsPickLikely, uppercase: true),
          const SizedBox(height: Sp.s4),
          for (final t in likely) _ThreadRow(thread: t),
          const SizedBox(height: Sp.s16),
        ],
        if (rest.isNotEmpty) ...[
          LabelText.s(l10n.textsPickAll, uppercase: true),
          const SizedBox(height: Sp.s4),
          for (final t in rest) _ThreadRow(thread: t),
          const SizedBox(height: Sp.s16),
        ],
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).pop(const _Pick(null)),
          icon: const Icon(AppIcons.newText, size: 18),
          label: Text(l10n.textsPickNew),
        ),
      ],
    );
  }
}

class _ThreadRow extends StatelessWidget {
  const _ThreadRow({required this.thread});
  final ChatThread thread;

  @override
  Widget build(BuildContext context) {
    final phone = thread.customerPhone;
    final raw = (thread.sourceNumber ?? '').trim();
    // A conversation with no name yet is titled with its number: show it the
    // way people read numbers, once.
    final title = RegExp(r'^[\d\s()+.-]+$').hasMatch(raw)
        ? Fmt.phone(raw)
        : raw;
    final shownPhone = phone == null || phone.isEmpty ? null : Fmt.phone(phone);
    final heading = title.isNotEmpty ? title : (shownPhone ?? '');
    final when = thread.lastMessageAt;
    final preview = (thread.lastMessagePreview ?? '').trim();
    final sub = [
      if (shownPhone != null && shownPhone != heading) shownPhone,
      if (preview.isNotEmpty) preview,
    ].join(' · ');

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(AppIcons.texts, color: context.portal.accent),
      title: Text(heading, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: sub.isEmpty
          ? null
          : Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: when == null ? null : BodyText.s(Fmt.relativeShort(when)),
      onTap: () => Navigator.of(context).pop(_Pick(thread)),
    );
  }
}
