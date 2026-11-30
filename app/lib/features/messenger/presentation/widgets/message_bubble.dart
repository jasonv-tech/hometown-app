import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_network_image.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/avatar_tile.dart';
import 'package:hometown_workforce/core/widgets/photo_viewer.dart';

/// A single chat bubble. Own messages align right in the accent; the other
/// party aligns left on a neutral surface; AI messages are accent-tinted
/// with a sparkle; system events are centered + muted.
///
/// Own messages render a delivery status: clock while queued offline, one
/// check once the server has it, double check once the other side read it
/// (driven by [readAtOthers] from the thread pulse).
class MessageBubble extends ConsumerWidget {
  const MessageBubble({
    required this.message,
    super.key,
    this.readAtOthers,
    this.peerName,
    this.groupedWithNext = false,
    this.isSmsThread = false,
  });

  final ChatMessage message;
  final DateTime? readAtOthers;

  /// The other party's display name, for the incoming avatar's initials.
  final String? peerName;

  /// True when the next message is from the same side on the same day —
  /// suppresses the avatar here and tightens the shared corner (Messenger).
  final bool groupedWithNext;

  /// On an SMS thread the viewer is the CONTRACTOR, so the texting customer
  /// (role=user) sits on the LEFT and the business — both the AI assistant and
  /// the contractor — sits on the RIGHT. (Normal in-app chats are the reverse.)
  final bool isSmsThread;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final portal = context.portal;
    // Defensive: unescape literal apostrophe sequences so a message never
    // renders "I\x27m". Markdown bold is rendered (not shown raw) below.
    final content = message.content
        .replaceAll(r'\x27', '’')
        .replaceAll(r"\'", '’');
    if (message.role == MessageRole.system) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: Sp.s8),
        child: Center(child: LabelText.s(_clean(content), uppercase: true)),
      );
    }

    final isAi = message.role == MessageRole.assistant;
    final bool isOwn;
    if (isSmsThread) {
      // Contractor's view: customer (user) left, business (AI/contractor) right.
      isOwn = message.role != MessageRole.user;
    } else if (isAi) {
      isOwn = false;
    } else if (message.senderUserId == null) {
      isOwn =
          message.role == MessageRole.contractor ||
          message.role == MessageRole.user;
    } else {
      isOwn = message.senderUserId == ref.watch(ownerUserIdProvider);
    }

    final align = isOwn ? Alignment.centerRight : Alignment.centerLeft;

    // A private line never went to the customer, and it has to look like it.
    // Sending the wrong one to the wrong person is the only way this feature
    // can do harm, so a private bubble is dashed and outlined rather than
    // filled — visibly not a text that was delivered.
    final isPrivate = message.isInternal;

    final bg = isPrivate
        ? context.colors.surface
        : isOwn
        ? portal.accent
        : isAi
        ? portal.accentSoft
        : context.colors.surfaceContainerHighest;
    final fg = isPrivate
        ? context.colors.onSurface
        : isOwn
        ? portal.onAccent
        : context.colors.onSurface;

    final read =
        readAtOthers != null && !message.createdAt.isAfter(readAtOthers!);
    final (statusIcon, statusAlpha) = message.remoteId == null
        ? (AppIcons.pendingClock, 0.7)
        : read
        ? (AppIcons.readChecks, 1.0)
        : (AppIcons.check, 0.7);

    // Image attachments (JSON array of {url, thumbnail_url}); empty when none.
    final attachments = _parseAttachments(message.attachmentsJson);
    final trimmed = content.trim();
    final showText =
        trimmed.isNotEmpty && trimmed != '📷' && trimmed != '[Image]';

    final time = Fmt.time(message.createdAt);

    // iMessage-style corners: the "sending" corner is tight (4px) on the last
    // message of a run to visually anchor the tail; grouped bubbles in the same
    // run share a tighter corner (6px) so they read as a continuous block.
    const tailR = Radius.circular(4);
    const groupR = Radius.circular(6);
    const fullR = Radius.circular(Rd.large);
    final radius = BorderRadius.only(
      topLeft: fullR,
      topRight: fullR,
      bottomLeft: isOwn ? fullR : (groupedWithNext ? groupR : tailR),
      bottomRight: isOwn ? (groupedWithNext ? groupR : tailR) : fullR,
    );

    // Status line (time + ticks) is inlined at the bottom-right of the bubble
    // like WhatsApp — a compact Widget so it flows inside the text column.
    final metaLine = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          time,
          style: context.textStyles.labelSmall?.copyWith(
            fontSize: 11,
            color: fg.withValues(alpha: 0.65),
          ),
        ),
        if (isOwn) ...[
          const SizedBox(width: 3),
          Icon(statusIcon, size: 12, color: fg.withValues(alpha: statusAlpha)),
        ],
      ],
    );

    // Messenger-style incoming avatar gutter: a 28px circle (peer photo or
    // initials) under the LAST message of a run; a blank gutter keeps grouped
    // bubbles aligned. Own + AI messages have no left gutter. On SMS threads
    // there's no avatar to show (the sender is already labelled inside the
    // bubble), so we skip the gutter entirely.
    final showAvatar = !isOwn && !isAi && !isSmsThread;

    // Subtle drop shadow on own bubbles (accent color) mimics iMessage polish.
    final shadow = isOwn
        ? [
            BoxShadow(
              color: portal.accent.withValues(alpha: 0.25),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ]
        : const <BoxShadow>[];

    final bubble = Container(
      margin: EdgeInsets.only(top: 1, bottom: groupedWithNext ? 1 : Sp.s12),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.78,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: radius,
        boxShadow: isPrivate ? null : shadow,
        border: isPrivate
            ? Border.all(color: portal.accent.withValues(alpha: 0.5))
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Sp.s14, Sp.s10, Sp.s14, Sp.s8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          // Hug the content so a short message is a narrow bubble (WhatsApp),
          // not stretched to the max-width box.
          mainAxisSize: MainAxisSize.min,
          children: [
            // Say it in words too. A colour difference is easy to miss on a
            // phone in sunlight, and the cost of misreading it is texting the
            // customer something meant for the assistant.
            if (isPrivate) ...[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(AppIcons.lock, size: 11, color: portal.accent),
                  const SizedBox(width: 4),
                  Text(
                    context.l10n.threadPrivateBadge,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: portal.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Sp.s4),
            ],
            // Sender label: sparkle for AI, name for SMS participants.
            if (isAi)
              Padding(
                padding: const EdgeInsets.only(bottom: Sp.s4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      AppIcons.sparkleFill,
                      size: 11,
                      color: isOwn ? fg : portal.accentStrong,
                    ),
                    const SizedBox(width: Sp.s4),
                    LabelText.s(context.l10n.threadAssistant,
                        color: isOwn ? fg : portal.accentStrong),
                  ],
                ),
              )
            else if (isSmsThread)
              Padding(
                padding: const EdgeInsets.only(bottom: Sp.s4),
                child: LabelText.s(
                  message.role == MessageRole.user
                      ? ((peerName ?? '').trim().isEmpty
                            ? context.l10n.threadCustomer
                            : peerName!.trim())
                      : context.l10n.threadYou,
                  color: isOwn
                      ? portal.onAccent.withValues(alpha: 0.7)
                      : context.colors.onSurfaceVariant,
                ),
              ),
            if (attachments.isNotEmpty) ...[
              _AttachmentImages(urls: attachments),
              if (showText) const SizedBox(height: Sp.s6),
            ],
            // Text + inlined meta: the meta line sits RIGHT after the text as a
            // trailing widget so it floats at the end of the last line (WhatsApp
            // style) without reserving its own row on short messages.
            if (showText)
              _TextWithMeta(
                text: content,
                color: fg,
                meta: metaLine,
              )
            else if (attachments.isEmpty)
              // Nothing to show (shouldn't happen in practice).
              metaLine
            else
              // Images only — meta under the image, right-aligned to the image
              // width (220) so the bubble hugs the photo instead of stretching.
              SizedBox(
                width: 220,
                child: Padding(
                  padding: const EdgeInsets.only(top: Sp.s4),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: metaLine,
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    // Incoming messages get a left avatar gutter (Messenger-style). The avatar
    // shows on the last message of a run; otherwise a blank gutter keeps the
    // run left-aligned consistently.
    if (!showAvatar) {
      return Align(alignment: align, child: bubble);
    }
    return Padding(
      padding: const EdgeInsets.only(left: Sp.s8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SizedBox(
            width: 28,
            child: groupedWithNext
                ? null
                : AvatarTile(label: peerName ?? '•', size: 28),
          ),
          const SizedBox(width: Sp.s6),
          // Flexible (not Expanded) lets the bubble shrink to its content but
          // still wrap long text within the row — so short incoming messages
          // are narrow, like WhatsApp.
          Flexible(child: bubble),
        ],
      ),
    );
  }
}

/// Text + trailing meta (timestamp + ticks) laid out like WhatsApp: a Wrap so
/// the bubble hugs the text. A short message keeps the time on the same line
/// (narrow bubble); a long message lets the time wrap to its own line at the
/// end. Never overlaps the text.
class _TextWithMeta extends StatelessWidget {
  const _TextWithMeta({
    required this.text,
    required this.color,
    required this.meta,
  });
  final String text;
  final Color color;
  final Widget meta;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: Sp.s8,
      children: [
        _InlineMarkdown(text, color: color),
        // A little vertical nudge so the meta baseline sits with the last line.
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: meta,
        ),
      ],
    );
  }
}

/// Renders a chat message's inline markdown: `**bold**` becomes real bold and
/// bare `[placeholder]` brackets are unwrapped, so messages never show raw
/// `**` or `[...]` syntax. Everything else is plain text.
class _InlineMarkdown extends StatelessWidget {
  const _InlineMarkdown(this.text, {required this.color});
  final String text;
  final Color color;

  static final _bold = RegExp(r'\*\*(.+?)\*\*');

  @override
  Widget build(BuildContext context) {
    // Chat messages read a touch larger than general body text — they're the
    // core content people stare at, and a little extra size helps readability.
    final base = context.textStyles.bodyLarge?.copyWith(color: color);
    final cleaned = _clean(text);
    final spans = <TextSpan>[];
    var i = 0;
    for (final m in _bold.allMatches(cleaned)) {
      if (m.start > i) {
        spans.add(TextSpan(text: cleaned.substring(i, m.start)));
      }
      spans.add(TextSpan(
        text: m.group(1),
        style: context.textStyles.bodyLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ));
      i = m.end;
    }
    if (i < cleaned.length) spans.add(TextSpan(text: cleaned.substring(i)));
    return RichText(
      text: TextSpan(style: base, children: spans),
    );
  }
}

/// Strip syntax the AI sometimes leaves in: unwrap `[placeholder]` brackets
/// and collapse leftover double spaces. Bold `**` is handled by the renderer.
String _clean(String s) => s
    .replaceAllMapped(RegExp(r'\[([^\]]+)\]'), (m) => m.group(1)!)
    .replaceAll(RegExp(' +'), ' ')
    .trim();

/// Parse the message's attachment JSON into a list of full-size image URLs.
List<String> _parseAttachments(String? json) {
  if (json == null || json.isEmpty) return const [];
  try {
    final raw = jsonDecode(json);
    if (raw is! List) return const [];
    return [
      for (final a in raw)
        if (a is Map && a['url'] is String) a['url'] as String,
    ];
  } on Object {
    return const [];
  }
}

/// Inline image attachments in a bubble: a tidy wrap of rounded thumbnails that
/// open full-screen (pinch-to-zoom) on tap.
class _AttachmentImages extends StatelessWidget {
  const _AttachmentImages({required this.urls});
  final List<String> urls;

  @override
  Widget build(BuildContext context) {
    final providers = [for (final u in urls) NetworkImage(u)];
    return Wrap(
      spacing: Sp.s6,
      runSpacing: Sp.s6,
      children: [
        for (var i = 0; i < urls.length; i++)
          GestureDetector(
            onTap: () => PhotoViewer.show(context, providers, initialIndex: i),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Rd.medium),
              // A single image fills the bubble width (WhatsApp-style); a grid
              // of several stays as square thumbs.
              child: AppNetworkImage(
                url: urls[i],
                width: urls.length == 1 ? 220 : 150,
                height: urls.length == 1 ? 220 : 150,
                errorWidget: Container(
                  width: urls.length == 1 ? 220 : 150,
                  height: urls.length == 1 ? 220 : 150,
                  color: context.colors.surfaceContainerHighest,
                  child: Icon(AppIcons.image,
                      color: context.colors.onSurfaceVariant),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
