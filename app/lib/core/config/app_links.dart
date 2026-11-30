import 'dart:io' show Platform;

import 'package:hometown_workforce/core/config/app_config.dart';

/// External links and contact points surfaced in the UI (legal pages,
/// support). Centralized so store-compliance surfaces (settings, paywall,
/// sign-up) stay consistent.
abstract final class AppLinks {
  static const String privacyPolicy = 'https://myhomet.com/privacy-policy';
  static const String termsOfService = 'https://myhomet.com/terms-of-service';

  /// The store's own subscription-management page (view, upgrade, or cancel).
  /// Apple 3.1.2 requires a subscribed user to be able to reach this; opening
  /// the in-app paywall instead is a dead end for someone who wants to cancel.
  static String get manageSubscriptionUrl => Platform.isIOS
      ? 'https://apps.apple.com/account/subscriptions'
      : 'https://play.google.com/store/account/subscriptions';
  static const String communityGuidelines =
      'https://myhomet.com/community-guidelines';
  static const String supportEmail = 'support@wfskills.com';

  static Uri get supportMailto => Uri(
    scheme: 'mailto',
    path: supportEmail,
    query: 'subject=Hometown Workforce support',
  );

  /// Universal-link base. `https://myhomet.com/app/<route>` opens the app
  /// when installed and a store-badged fallback page when it isn't. Links on
  /// the old address (wfskills.com) still open it too.
  static const String universalLinkBase = 'https://myhomet.com/app';

  static String postLink(String postId) => '$universalLinkBase/post/$postId';

  /// A page of the web portal, on the server the app talks to: paying a
  /// referral through Stripe and creating an API key happen there, behind a
  /// password check the app does not have.
  static String portal(String path) => '${AppConfig.apiBaseUrl}$path';

  static String get portalReferrals => portal('/portal/contractor/referrals');

  static String get portalDeveloper => portal('/portal/contractor/developer');

  /// Referral invite link — opens the app to sign-up with the code attached.
  static String referralLink(String code) =>
      '$universalLinkBase/join?ref=$code';
}
