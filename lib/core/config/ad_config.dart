import 'package:flutter/foundation.dart';

/// AdMob identifiers for satprep.
///
/// STATUS 2026-12-17: no AdMob app record is verified for satprep yet and
/// the AdMob API create methods are blocked account-wide with 403
/// PERMISSION_DENIED (known limited-access gate). The owner creates the
/// Android + iOS app records named "satprep" with the five standard units
/// each in the AdMob console; the ids then land here, in
/// android/gradle.properties (admobAppId) and ios/Flutter/AdMob.xcconfig,
/// and ads turn on with no code change. Until then every id is empty,
/// [isConfigured] is false and the app runs ad-free instead of serving
/// test ads or another app's units. There is no test-id fallback.
class AdConfig {
  AdConfig._();

  static const String androidAppId = '';
  static const String iosAppId = '';
  static const String androidBannerUnitId = '';
  static const String iosBannerUnitId = '';
  static const String androidRewardedUnitId = '';
  static const String iosRewardedUnitId = '';
  static const String androidInterstitialUnitId = '';
  static const String iosInterstitialUnitId = '';
  static const String androidAppOpenUnitId = '';
  static const String iosAppOpenUnitId = '';
  static const String androidNativeUnitId = '';
  static const String iosNativeUnitId = '';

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
