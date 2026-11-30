import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/features/store/domain/plugin_card.dart';
import 'package:hometown_workforce/features/store/domain/tool_rights.dart';
import 'package:hometown_workforce/features/subscription/domain/entitlements.dart';

/// Jason, 7 Nov: every tool of the plans is also sold by itself, once, with
/// its AI by the month on top. A free pro who bought one must find it open on
/// the home; a pro without it must find it locked and sent to the store.
void main() {
  const bought = FeatureRight(source: 'stripe');
  Entitlements holding(Set<String> keys, {bool tier1 = false}) =>
      Entitlements(tier1: tier1, features: {for (final k in keys) k: bought});

  test('a tool bought once opens without a plan', () {
    final pro = holding({'home.basic', 'plugin.receipt-scanner'});
    expect(ToolRights.opens(pro, 'receipts'), isTrue);
    expect(ToolRights.opens(pro, 'mileage'), isFalse);
    expect(ToolRights.opens(pro, 'how_to'), isFalse);
  });

  test('the AI alone or a plan opens it too', () {
    expect(
      ToolRights.opens(holding({'home.basic', 'job.guide'}), 'how_to'),
      isTrue,
    );
    expect(ToolRights.opens(holding({'home.basic'}, tier1: true), 'snap'),
        isTrue);
  });

  test('texting is Workforce: Productivity does not open it', () {
    final pro = holding({'home.basic', 'estimator.photo'}, tier1: true);
    expect(ToolRights.opens(pro, 'send_text'), isFalse);
    expect(ToolRights.opens(holding({'sms.compose'}), 'send_text'), isTrue);
  });

  test('an old server with no feature list falls back to the plans', () {
    expect(ToolRights.opens(const Entitlements(), 'receipts'), isFalse);
    expect(ToolRights.opens(const Entitlements(tier1: true), 'receipts'),
        isTrue);
    expect(ToolRights.opens(const Entitlements(tier1: true), 'send_text'),
        isFalse);
  });

  test('a tool nobody sells is always open', () {
    expect(ToolRights.opens(const Entitlements(), 'customers'), isTrue);
  });

  test('the store card reads a one-time tool with its AI', () {
    final card = PluginCard.fromMap({
      'slug': 'receipt-scanner',
      'name': 'Receipt Scanner',
      'pricing_model': 'one_time',
      'one_time_price_cents': 199,
      'ai_monthly_price_cents': 199,
      'sells_ai': true,
      'ai_entitled': false,
      'on_sale': true,
      'ai_on_sale': false,
      'entitled': true,
      'installed': true,
    });
    expect(card.isOneTime, isTrue);
    expect(card.isFree, isFalse);
    expect(card.oneTimePriceCents, 199);
    expect(card.sellsAi, isTrue);
    expect(card.aiOnSale, isFalse);
  });

  test('a card from a server before one-time prices stays for sale', () {
    final card = PluginCard.fromMap({
      'slug': 'photo-estimate-ai',
      'pricing_model': 'monthly',
      'monthly_price_cents': 499,
    });
    expect(card.onSale, isTrue);
    expect(card.sellsAi, isFalse);
    expect(card.aiOnSale, isFalse);
  });
}
