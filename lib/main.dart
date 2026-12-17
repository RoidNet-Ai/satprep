import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/ads/ads_init.dart';
import 'core/ads/fullscreen_ads.dart';
import 'core/config/app_config.dart';
import 'core/services/premium_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (AppConfig.firebaseEnabled) {
    try {
      await Firebase.initializeApp();
      FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
    } catch (e) {
      debugPrint('Firebase init failed: $e');
    }
  }

  runApp(const ProviderScope(child: MyApp()));

  // Billing + ads start after the first frame so consent/tracking
  // prompts never block launch. Unconfigured AdMob ids resolve to
  // AdsState.unconfigured and the app stays ad-free, with no empty
  // banner box.
  unawaited(PremiumService.init());
  if (!kIsWeb) {
    unawaited(AdsInit.start().then((state) {
      debugPrint(AdsInit.logLine);
      if (state == AdsState.ready) FullScreenAds.start();
    }));
  }
}
