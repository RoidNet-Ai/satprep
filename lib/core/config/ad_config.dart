import 'dart:io';

/// Unified RoidNet AdConfig. AdMob unit IDs are ingested through the
/// /info pipeline (info/ad_ids.txt) once they are created in AdMob.
/// Until real IDs land, [adsEnabled] stays false and the AdService no-ops.
class AdConfig {
  /// Flipped to true by the /info ingestion pipeline once real AdMob IDs
  /// are present. Keeps every ad path inert until then.
  static const bool adsEnabled = false;

  // ── AdMob App IDs ──
  static const String admobAppIdAndroid = '';
  static const String admobAppIdIos = '';

  // ── AdMob Android Ad Unit IDs ──
  static const String bannerAndroid = '';
  static const String interstitialAndroid = '';
  static const String rewardedAndroid = '';
  static const String appOpenAndroid = '';

  // ── AdMob iOS Ad Unit IDs ──
  static const String bannerIos = '';
  static const String interstitialIos = '';
  static const String rewardedIos = '';
  static const String appOpenIos = '';

  // ── Target audience & content rating (COPPA/GDPR-K) ──
  static const bool tagForChildDirectedTreatment = false;
  static const String maxAdContentRating = 'G';

  static bool get hasIds =>
      (Platform.isAndroid ? bannerAndroid : bannerIos).isNotEmpty;

  static String get bannerAdUnitId =>
      Platform.isAndroid ? bannerAndroid : bannerIos;
  static String get interstitialAdUnitId =>
      Platform.isAndroid ? interstitialAndroid : interstitialIos;
  static String get rewardedAdUnitId =>
      Platform.isAndroid ? rewardedAndroid : rewardedIos;
  static String get appOpenAdUnitId =>
      Platform.isAndroid ? appOpenAndroid : appOpenIos;
}
