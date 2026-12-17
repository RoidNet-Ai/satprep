/// RevenueCat / store product configuration for satprep.
///
/// Prices (US, from docs/competitor-study.md): weekly $2.99, monthly
/// $6.99, yearly $24.99, lifetime $34.99; discount yearly $17.99 and
/// discount lifetime $24.99 on the offer after closing the first
/// paywall. The app never hardcodes a price: the paywall shows only
/// prices the store returns, and "plans unavailable" otherwise.
/// Public SDK keys arrive at build time via --dart-define
/// (RC_ANDROID_KEY / RC_IOS_KEY from CI secrets). Fail-closed: without
/// a key, paid content stays locked and the free tier stays open.
class IAPConfig {
  IAPConfig._();

  static const String weeklyId = 'pro_weekly';
  static const String monthlyId = 'pro_monthly';
  static const String yearlyId = 'pro_yearly';
  static const String lifetimeId = 'pro_lifetime';
  static const String discountYearlyId = 'pro_yearly_discount';
  static const String discountLifetimeId = 'pro_lifetime_discount';

  static const List<String> planIds = [
    weeklyId,
    monthlyId,
    yearlyId,
    lifetimeId,
  ];
  static const List<String> discountIds = [
    discountYearlyId,
    discountLifetimeId,
  ];
  static const Set<String> allProductIds = {
    weeklyId,
    monthlyId,
    yearlyId,
    lifetimeId,
    discountYearlyId,
    discountLifetimeId,
  };

  /// RevenueCat entitlement that unlocks Pro.
  static const String entitlementId = 'pro';

  static const String revenueCatApiKeyAndroid =
      String.fromEnvironment('RC_ANDROID_KEY');
  static const String revenueCatApiKeyIos =
      String.fromEnvironment('RC_IOS_KEY');

  static const String premiumStatusKey = 'is_premium';

  static bool get iapEnabled =>
      revenueCatApiKeyAndroid.isNotEmpty || revenueCatApiKeyIos.isNotEmpty;
}
