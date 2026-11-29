import 'dart:io';

/// Platform helpers that stay safe in tests and on unsupported platforms.
class PlatformUtils {
  PlatformUtils._();

  static bool get isAndroid {
    try {
      return Platform.isAndroid;
    } catch (_) {
      return false;
    }
  }

  static bool get isIos {
    try {
      return Platform.isIOS;
    } catch (_) {
      return false;
    }
  }
}
