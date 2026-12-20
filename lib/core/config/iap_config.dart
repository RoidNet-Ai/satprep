import 'package:flutter/foundation.dart';

/// RevenueCat / store product configuration for satprep.
///
/// Prices (US, from docs/competitor-study.md): weekly $2.99, monthly
/// $6.99, yearly $24.99, lifetime $34.99; offer yearly $17.99 and
/// offer lifetime $24.99 on the offer after closing the first
/// paywall. The app never hardcodes a price: the paywall shows only
/// prices the store returns, and "plans unavailable" otherwise.
/// Public SDK keys arrive at build time via --dart-define
/// (RC_ANDROID_KEY / RC_IOS_KEY from CI secrets). Fail-closed: without
/// a key, paid content stays locked and the free tier stays open.
///
/// Store identifiers differ per platform. Apple discount identifiers
/// com.roidnet.satprep.pro_yearly_discount and
/// com.roidnet.satprep.pro_lifetime_discount are burned (empty
/// V1-only records that can neither be deleted nor recreated), so
/// iOS uses the clean offer identifiers below. Google Play keeps
/// its discount identifiers unchanged.
class IAPConfig {
  IAPConfig._();

  /// Logical plan ids used by the paywall UI.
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

  static const String _pkg = 'com.roidnet.satprep';

  /// Clean Apple offer identifiers (iOS only, never the burned
  /// discount identifiers).
  static const String iosDiscountYearlyId = '$_pkg.pro_yearly_offer';
  static const String iosDiscountLifetimeId = '$_pkg.pro_lifetime_offer';

  /// The real store identifier for a logical plan id on a platform.
  /// Play subscriptions are requested as subscriptionId:basePlanId;
  /// the Play yearly discount subscription id is the plain
  /// pro_yearly_discount because the qualified id is too long.
  static String storeIdFor(String logicalId, {required bool isIOS}) {
    if (isIOS) {
      return switch (logicalId) {
        discountYearlyId => iosDiscountYearlyId,
        discountLifetimeId => iosDiscountLifetimeId,
        _ => '$_pkg.$logicalId',
      };
    }
    return switch (logicalId) {
      weeklyId => '$_pkg.pro_weekly:weekly',
      monthlyId => '$_pkg.pro_monthly:monthly',
      yearlyId => '$_pkg.pro_yearly:yearly',
      discountYearlyId => 'pro_yearly_discount:yearly-discount',
      _ => '$_pkg.$logicalId',
    };
  }

  /// Every store identifier to request from RevenueCat on a platform.
  static List<String> storeIdsFor({required bool isIOS}) => [
        for (final id in allProductIds) storeIdFor(id, isIOS: isIOS),
      ];

  static bool get _isIOS => defaultTargetPlatform == TargetPlatform.iOS;

  static List<String> get allStoreProductIds => storeIdsFor(isIOS: _isIOS);

  static String storeId(String logicalId) =>
      storeIdFor(logicalId, isIOS: _isIOS);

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
