import 'package:flutter/material.dart';

import '../config/ad_config.dart';

/// Central ad service (AdMob + UMP consent). Follows the RoidNet ads
/// reference: premium users are excluded, banners collapse to zero space
/// on failure, and a 30s cooldown separates fullscreen formats.
///
/// NOTE: [AdConfig.adsEnabled] is false until real AdMob IDs are ingested
/// through the /info pipeline, so every path here is inert for now. The
/// google_mobile_ads wiring lands with the IDs to keep local builds clean.
class AdService {
  AdService._();

  static bool _initialized = false;

  static Future<void> init() async {
    if (!AdConfig.adsEnabled || !AdConfig.hasIds) return;
    // UMP consent + MobileAds.initialize() land with the AdMob IDs.
    _initialized = true;
  }

  static bool get isReady => _initialized && AdConfig.adsEnabled;

  /// UMP: whether the privacy-settings entry must be shown (EEA users).
  static Future<bool> get isConsentPrivacySettingsRequired async => false;

  /// UMP: re-open the consent form from Settings > Privacy Settings.
  static Future<void> showConsentRevocationForm(BuildContext context) async {}

  /// Hidden behind the 7-tap version info gesture in Settings.
  static Future<void> openAdInspector() async {}
}
