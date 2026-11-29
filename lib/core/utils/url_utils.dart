import 'package:url_launcher/url_launcher.dart';

/// Launches external URLs (all RoidNet links carry UTM tracking already).
class UrlUtils {
  UrlUtils._();

  static Future<void> launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
