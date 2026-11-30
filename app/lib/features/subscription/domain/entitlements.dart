/// One open feature: when it ends, if it does, and where the right came from.
class FeatureRight {
  const FeatureRight({required this.source, this.until});

  factory FeatureRight.fromMap(Map<dynamic, dynamic> map) => FeatureRight(
    source: map['source'] as String? ?? 'bundle',
    until: switch (map['until']) {
      final String s => DateTime.tryParse(s),
      _ => null,
    },
  );

  final String source;
  final DateTime? until;

  Map<String, Object?> toMap() => {
    'source': source,
    'until': until?.toIso8601String(),
  };
}

/// What the server decided this account may use (GET /api/app/capabilities).
/// The two tiers stay for the paywall and for servers older than 1.5.0, which
/// only answer /api/subscription.
class Entitlements {
  const Entitlements({
    this.tier1 = false,
    this.tier2 = false,
    this.isSubscriber = false,
    this.freeUntil,
    this.version = 0,
    this.features = const {},
    this.config = const {},
    this.texts = const {},
    this.creditBalance = 0,
  });

  factory Entitlements.fromActiveIds(Set<String> activeIds) {
    final hasWorkforce = activeIds.contains('workforce');
    final hasProductivity = activeIds.contains('productivity');
    return Entitlements(
      // Workforce (tier 2) is a superset of productivity (tier 1).
      tier1: hasWorkforce || hasProductivity,
      tier2: hasWorkforce,
      // Anything the store reports is a real purchase by definition.
      isSubscriber: hasWorkforce || hasProductivity,
    );
  }

  /// The body of /api/app/capabilities, or of the older /api/subscription.
  factory Entitlements.fromServer(Map<String, dynamic> data) => Entitlements(
    tier1: data['tier1_active'] == true,
    tier2: data['tier2_active'] == true,
    isSubscriber: data['is_subscriber'] == true,
    freeUntil: _date(data['free_until']),
    version: (data['version'] as num?)?.toInt() ?? 0,
    features: _features(data['features']),
    config: switch (data['config']) {
      final Map<dynamic, dynamic> m => m.cast<String, Object?>(),
      _ => const {},
    },
    texts: switch (data['texts']) {
      final Map<dynamic, dynamic> m => m.map(
        (k, v) => MapEntry(k.toString(), v.toString()),
      ),
      _ => const {},
    },
    creditBalance:
        ((data['credits'] as Map?)?['balance'] as num?)?.toInt() ?? 0,
  );

  factory Entitlements.fromMap(Map<dynamic, dynamic> map) => Entitlements(
    tier1: map['tier1'] == true,
    tier2: map['tier2'] == true,
    isSubscriber: map['is_subscriber'] == true,
    freeUntil: _date(map['free_until']),
    version: (map['version'] as num?)?.toInt() ?? 0,
    features: _features(map['features']),
    config: switch (map['config']) {
      final Map<dynamic, dynamic> m => m.cast<String, Object?>(),
      _ => const {},
    },
    texts: switch (map['texts']) {
      final Map<dynamic, dynamic> m => m.map(
        (k, v) => MapEntry(k.toString(), v.toString()),
      ),
      _ => const {},
    },
    creditBalance: (map['credit_balance'] as num?)?.toInt() ?? 0,
  );

  final bool tier1;
  final bool tier2;

  /// True only when the access was bought. Access can also come from a promo
  /// grant or the launch giveaway, and those must not be offered the store's
  /// "manage your subscription" page: there is nothing there to manage.
  final bool isSubscriber;

  /// When free access runs out, for the people who did not pay for it.
  final DateTime? freeUntil;

  /// The server's capabilities version; a push with a newer one refreshes.
  final int version;

  /// Every feature the server opened, by key (estimator.photo, sms.compose…).
  final Map<String, FeatureRight> features;

  /// The edition's settings: assistant.mode, estimator.mode, dashboard.tiles…
  final Map<String, Object?> config;

  /// The store's names and taglines in the account's language.
  final Map<String, String> texts;

  final int creditBalance;

  /// Free users have neither tier.
  bool get isFree => !tier1 && !tier2;

  /// Unlocked, but because we are giving it away rather than because they
  /// bought it.
  bool get isOnFreeAccess =>
      !isSubscriber &&
      (tier1 || tier2) &&
      (freeUntil?.isAfter(DateTime.now()) ?? false);

  /// Whether [feature] is open. A server older than 1.5.0 sends no features,
  /// so the tiers decide, as they did before.
  bool has(String feature) {
    if (features.isNotEmpty) return features.containsKey(feature);
    return tier1;
  }

  Entitlements copyWith({bool? tier1, bool? tier2, bool? isSubscriber}) =>
      Entitlements(
        tier1: tier1 ?? this.tier1,
        tier2: tier2 ?? this.tier2,
        isSubscriber: isSubscriber ?? this.isSubscriber,
        freeUntil: freeUntil,
        version: version,
        features: features,
        config: config,
        texts: texts,
        creditBalance: creditBalance,
      );

  Map<String, Object?> toMap() => {
    'tier1': tier1,
    'tier2': tier2,
    'is_subscriber': isSubscriber,
    'free_until': freeUntil?.toIso8601String(),
    'version': version,
    'features': features.map((k, v) => MapEntry(k, v.toMap())),
    'config': config,
    'texts': texts,
    'credit_balance': creditBalance,
  };

  static const free = Entitlements();

  static DateTime? _date(Object? value) => switch (value) {
    final String s => DateTime.tryParse(s),
    _ => null,
  };

  static Map<String, FeatureRight> _features(Object? value) => switch (value) {
    final Map<dynamic, dynamic> m => {
      for (final e in m.entries)
        if (e.value is Map)
          e.key.toString(): FeatureRight.fromMap(e.value as Map),
    },
    _ => const {},
  };
}
