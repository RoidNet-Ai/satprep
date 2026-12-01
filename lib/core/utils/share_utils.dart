import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

/// iPad-safe share helper: always pass a sharePositionOrigin on iOS.
class ShareUtils {
  ShareUtils._();

  static Future<void> shareText(
    BuildContext context,
    String text, {
    String? subject,
  }) async {
    final box = context.findRenderObject() as RenderBox?;
    await Share.share(
      text,
      subject: subject,
      sharePositionOrigin: box != null
          ? box.localToGlobal(Offset.zero) & box.size
          : null,
    );
  }
}
