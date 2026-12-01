import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../config/app_config.dart';

/// Firestore feedback writer (collection: `feedback`, create-only rules).
/// Gracefully no-ops while Firebase is not configured for this app.
class FeedbackService {
  FeedbackService._();

  static Future<void> submit(String message) async {
    if (!AppConfig.firebaseEnabled) {
      debugPrint('Feedback captured locally (Firebase not configured yet).');
      return;
    }
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      await FirebaseFirestore.instance
          .collection(AppConfig.feedbackCollection)
          .add({
            'message': message,
            'timestamp': FieldValue.serverTimestamp(),
            'appVersion': '${packageInfo.version} (${packageInfo.buildNumber})',
            'platform': Platform.isAndroid ? 'Android' : 'iOS',
            'language': Intl.getCurrentLocale(),
          });
    } catch (e) {
      debugPrint('Feedback submit failed: $e');
    }
  }
}
