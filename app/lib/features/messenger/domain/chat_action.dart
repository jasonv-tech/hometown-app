import 'dart:convert';

/// A structured action the AI attached to a chat message (`metadata` /
/// `ai_action` on the wire, stored in `ChatMessage.aiActionJson`). The backend
/// signals outcomes and proposals as a loose JSON map; we parse it into a
/// typed [ChatAction] so the thread can render an inline action card instead
/// of dumping raw JSON or plain text.
///
/// Tolerant by design: unknown shapes resolve to [ChatActionKind.none] and the
/// bubble just renders text — we never crash on an unrecognized payload.
enum ChatActionKind {
  /// AI booked an appointment — show a confirmed card linking to it.
  appointmentConfirmed,

  /// AI proposes a time the contractor/consumer can accept or change.
  appointmentProposed,

  /// A priced quote/estimate is ready to review.
  quoteReady,

  /// The AI needs photos to proceed.
  photoRequest,

  /// A payment link / invoice is ready to pay.
  paymentRequest,

  /// AI hit a fork and needs a human decision.
  decisionNeeded,

  /// Nothing structured — render as a normal message.
  none,
}

class ChatAction {
  const ChatAction({required this.kind, this.data = const {}});

  /// Parse the stored `aiActionJson`. Returns [ChatActionKind.none] for null,
  /// non-map, or unrecognized payloads.
  factory ChatAction.parse(String? aiActionJson) {
    if (aiActionJson == null || aiActionJson.trim().isEmpty) {
      return const ChatAction(kind: ChatActionKind.none);
    }
    Object? decoded;
    try {
      decoded = jsonDecode(aiActionJson);
    } on FormatException {
      return const ChatAction(kind: ChatActionKind.none);
    }
    if (decoded is! Map) return const ChatAction(kind: ChatActionKind.none);
    final map = decoded.cast<String, dynamic>();
    final type = (map['type'] ?? map['action'] ?? map['action_type'])
        ?.toString();
    return ChatAction(kind: _kindFor(type, map), data: map);
  }

  final ChatActionKind kind;
  final Map<String, dynamic> data;

  bool get isNone => kind == ChatActionKind.none;

  /// Convenience typed getters over the loose map.
  String? get appointmentId => _str('appointment_id');
  String? get invoiceId => _str('invoice_id');
  String? get estimateId => _str('estimate_id');
  String? get paymentUrl => _str('payment_url') ?? _str('payment_link');
  String? get proposedTimeIso =>
      _str('proposed_time') ?? _str('proposed_at') ?? _str('suggested_time');
  String? get providerName => _str('provider_name') ?? _str('provider');
  String? get serviceTitle => _str('service_title') ?? _str('service');
  String? get priceRange => _str('price_range') ?? _str('estimate_range');
  List<String> get options {
    final raw = data['options'] ?? data['choices'];
    if (raw is List) return raw.map((e) => '$e').toList();
    return const [];
  }

  String? _str(String key) {
    final v = data[key];
    if (v == null) return null;
    final s = '$v'.trim();
    return s.isEmpty ? null : s;
  }

  DateTime? get proposedTime {
    final iso = proposedTimeIso;
    return iso == null ? null : DateTime.tryParse(iso)?.toLocal();
  }

  static ChatActionKind _kindFor(String? type, Map<String, dynamic> map) {
    // Boolean outcome flags the backend sets.
    if (map['appointment_confirmed'] == true) {
      return ChatActionKind.appointmentConfirmed;
    }
    switch (type) {
      case 'appointment_confirmed':
      case 'booking_confirmed':
        return ChatActionKind.appointmentConfirmed;
      case 'appointment_proposed':
      case 'propose_time':
      case 'suggest_time':
        return ChatActionKind.appointmentProposed;
      case 'quote_ready':
      case 'estimate_ready':
      case 'quote':
        return ChatActionKind.quoteReady;
      case 'request_photos':
      case 'photo_request':
      case 'need_photos':
        return ChatActionKind.photoRequest;
      case 'payment_request':
      case 'payment_link':
      case 'invoice_ready':
        return ChatActionKind.paymentRequest;
      case 'decision_needed':
      case 'human_needed':
      case 'fork':
        return ChatActionKind.decisionNeeded;
    }
    // Infer from present keys when no explicit type.
    if (map.containsKey('appointment_id') &&
        (map['proposed_time'] != null || map['suggested_time'] != null)) {
      return ChatActionKind.appointmentProposed;
    }
    if (map['payment_url'] != null || map['payment_link'] != null) {
      return ChatActionKind.paymentRequest;
    }
    if (map['estimate_id'] != null || map['price_range'] != null) {
      return ChatActionKind.quoteReady;
    }
    return ChatActionKind.none;
  }
}
