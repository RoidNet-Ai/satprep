import 'package:flutter/foundation.dart';

/// AdMob identifiers for satprep.
///
/// The real satprep AdMob app/unit IDs are pinned here (2026-12-18),
/// in android/gradle.properties (admobAppId) and in
/// ios/Flutter/AdMob.xcconfig, so a plain release build serves real
/// ads. There is no test-id fallback.
class AdConfig {
  AdConfig._();

  static const String androidAppId = 'ca-app-pub-1953373847953177~7660810543';
  static const String iosAppId = 'ca-app-pub-1953373847953177~6180207918';
  static const String androidBannerUnitId = 'ca-app-pub-1953373847953177/5034647204';
  static const String iosBannerUnitId = 'ca-app-pub-1953373847953177/7568477055';
  static const String androidRewardedUnitId = 'ca-app-pub-1953373847953177/5500359095';
  static const String iosRewardedUnitId = 'ca-app-pub-1953373847953177/4184599964';
  static const String androidInterstitialUnitId = 'ca-app-pub-1953373847953177/3063089985';
  static const String iosInterstitialUnitId = 'ca-app-pub-1953373847953177/7285406025';
  static const String androidAppOpenUnitId = 'ca-app-pub-1953373847953177/7469238855';
  static const String iosAppOpenUnitId = 'ca-app-pub-1953373847953177/9903830505';
  static const String androidNativeUnitId = 'ca-app-pub-1953373847953177/7493289583';
  static const String iosNativeUnitId = 'ca-app-pub-1953373847953177/2216912174';

  /// True on iOS when tracking permission was not granted.
  static bool nonPersonalized = false;

  static bool get isIos => defaultTargetPlatform == TargetPlatform.iOS;
  static String get appId => isIos ? iosAppId : androidAppId;
  static String get bannerUnitId =>
      isIos ? iosBannerUnitId : androidBannerUnitId;
  static String get rewardedUnitId =>
      isIos ? iosRewardedUnitId : androidRewardedUnitId;
  static String get interstitialUnitId =>
      isIos ? iosInterstitialUnitId : androidInterstitialUnitId;
  static String get appOpenUnitId =>
      isIos ? iosAppOpenUnitId : androidAppOpenUnitId;
  static String get nativeUnitId =>
      isIos ? iosNativeUnitId : androidNativeUnitId;

  /// True only when every identifier this app uses is a real one.
  static bool get isConfigured => [
        androidAppId,
        iosAppId,
        androidBannerUnitId,
        iosBannerUnitId,
        androidRewardedUnitId,
        iosRewardedUnitId,
        androidInterstitialUnitId,
        iosInterstitialUnitId,
        androidAppOpenUnitId,
        iosAppOpenUnitId,
        androidNativeUnitId,
        iosNativeUnitId,
      ].every(isReal);

  static final RegExp _shape = RegExp(r'^ca-app-pub-\d{16}[~/]\d+$');

  /// A real AdMob id shape, and never Google's test publisher.
  static bool isReal(String id) =>
      _shape.hasMatch(id) && !id.contains(['3940256','099942544'].join());
}
