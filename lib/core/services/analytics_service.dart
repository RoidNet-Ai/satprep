import 'package:flutter/foundation.dart';

import '../config/app_config.dart';

/// Thin analytics wrapper. No-ops until Firebase config files are ingested
/// (AppConfig.firebaseEnabled), then forwards to FirebaseAnalytics.
class AnalyticsService {
  AnalyticsService._();

  static Future<void> logAppOpen() async {
    if (!AppConfig.firebaseEnabled) return;
    try {
      // FirebaseAnalytics.instance.logAppOpen() once Firebase is wired.
    } catch (e) {
      debugPrint('Analytics logAppOpen failed: $e');
    }
  }

  static Future<void> logEvent(
    String name, [
    Map<String, Object>? params,
  ]) async {
    if (!AppConfig.firebaseEnabled) return;
    try {
      // FirebaseAnalytics.instance.logEvent(name: name, parameters: params)
    } catch (e) {
      debugPrint('Analytics logEvent failed: $e');
    }
  }
}
