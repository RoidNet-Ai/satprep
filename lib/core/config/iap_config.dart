/// Unified RoidNet IAPConfig (RevenueCat). Product IDs follow the
/// package-suffix convention and must exist in the app's RevenueCat
/// project (one project per app) and in Play Console / App Store Connect.
/// The RevenueCat API keys land via the /info pipeline; until then
/// [iapEnabled] stays false and purchases report "store unavailable".
class IAPConfig {
  // ── Product IDs (RevenueCat + both stores), sibling-app convention ──
  static const String weeklyId = 'pro_weekly';
  static const String monthlyId = 'pro_monthly';
  static const String yearlyId = 'pro_yearly';
  static const String lifetimeId = 'pro_lifetime';

  static const Set<String> allProductIds = {
    weeklyId,
    monthlyId,
    yearlyId,
    lifetimeId,
  };

  /// RevenueCat entitlement that unlocks premium.
  static const String entitlementId = 'premium';

  // ── RevenueCat public SDK keys (ingested via /info) ──
  static const String revenueCatApiKeyAndroid = '';
  static const String revenueCatApiKeyIos = '';

  static const String premiumStatusKey = 'is_premium';

  /// Flips on automatically once a RevenueCat key is ingested.
  static bool get iapEnabled =>
      revenueCatApiKeyAndroid.isNotEmpty || revenueCatApiKeyIos.isNotEmpty;
}
