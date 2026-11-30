/// One add-on of the store as the server describes it for this pro.
class PluginCard {
  const PluginCard({
    required this.slug,
    required this.name,
    required this.tagline,
    required this.description,
    required this.isFree,
    required this.monthlyPriceCents,
    required this.currency,
    required this.includedCredits,
    required this.entitled,
    required this.installed,
    this.included = false,
    this.plan,
    this.category,
    this.isOneTime = false,
    this.oneTimePriceCents = 0,
    this.aiMonthlyPriceCents = 0,
    this.sellsAi = false,
    this.aiEntitled = false,
    this.onSale = false,
    this.aiOnSale = false,
  });

  factory PluginCard.fromMap(Map<String, dynamic> map) => PluginCard(
    slug: map['slug'] as String? ?? '',
    category: map['category'] as String?,
    name: map['name'] as String? ?? '',
    tagline: map['tagline'] as String? ?? '',
    description: map['description_md'] as String? ?? '',
    isFree: map['pricing_model'] == 'free',
    plan: map['plan'] as String?,
    monthlyPriceCents: (map['monthly_price_cents'] as num?)?.toInt() ?? 0,
    currency: map['currency'] as String? ?? 'USD',
    includedCredits: (map['included_credits'] as num?)?.toInt() ?? 0,
    entitled: map['entitled'] == true,
    installed: map['installed'] == true,
    included: map['included'] == true,
    isOneTime: map['pricing_model'] == 'one_time',
    oneTimePriceCents: (map['one_time_price_cents'] as num?)?.toInt() ?? 0,
    aiMonthlyPriceCents: (map['ai_monthly_price_cents'] as num?)?.toInt() ?? 0,
    sellsAi: map['sells_ai'] == true,
    aiEntitled: map['ai_entitled'] == true,
    // A server older than the one-time prices sends neither; its add-ons were all for sale.
    onSale: map['on_sale'] as bool? ?? true,
    aiOnSale: map['ai_on_sale'] as bool? ?? map['sells_ai'] == true,
  );

  final String slug;
  final String? category;
  final String name;
  final String tagline;
  final String description;
  final bool isFree;
  final int monthlyPriceCents;
  final String currency;
  final int includedCredits;

  /// The pro may turn it on: it is free, or they hold its right.
  final bool entitled;
  final bool installed;

  /// The pro's plan already gives everything it does, so there is nothing to buy.
  final bool included;

  /// For a feature a plan holds, rather than an add-on of its own: every, pro or workforce.
  final String? plan;

  /// Bought once and kept (Jason, 7 Nov), with its AI by the month on top.
  final bool isOneTime;
  final int oneTimePriceCents;
  final int aiMonthlyPriceCents;
  final bool sellsAi;

  /// The pro pays for its AI, or a plan gives it.
  final bool aiEntitled;

  /// It has a price the pro can pay today; without one it reads "Coming soon".
  final bool onSale;
  final bool aiOnSale;
}

/// Why turning an add-on on was refused, with where to buy it.
class PluginNeedsSubscription implements Exception {
  const PluginNeedsSubscription(this.webUrl);

  final String webUrl;
}
