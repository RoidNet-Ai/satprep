import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';

/// Feedback goes to the person's own mail app.
///
/// It used to be written straight into a Firestore collection. A free-text box
/// that posts silently to a database is collection nobody asked for, and it
/// forced the privacy policy to describe a transfer the app should not make.
/// Nothing leaves the device now until the person presses send in their mail
/// app, where the exact text is on screen before it goes.
class FeedbackService {
  FeedbackService._();

  static Future<void> submit(String message) async {
    final text = message.trim();
    if (text.isEmpty) return;
    final uri = Uri(
      scheme: 'mailto',
      path: AppConfig.supportEmail,
      queryParameters: {
        'subject': '${AppConfig.appNameEn} feedback',
        'body': text,
      },
    );
    try {
      await launchUrl(uri);
    } catch (e) {
      debugPrint('Feedback mail failed: $e');
    }
  }
}
