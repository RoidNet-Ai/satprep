import 'package:flutter/material.dart';

import '../config/ad_config.dart';

/// Adaptive banner with zero space reservation: collapses to
/// SizedBox.shrink() while loading, on failure, for premium users, and
/// while ads are disabled (no AdMob IDs ingested yet).
class BannerAdWidget extends StatelessWidget {
  final bool isPremium;
  const BannerAdWidget({super.key, this.isPremium = false});

  @override
  Widget build(BuildContext context) {
    if (isPremium || !AdConfig.adsEnabled || !AdConfig.hasIds) {
      return const SizedBox.shrink();
    }
    // Real AdMob adaptive banner lands with the AdMob IDs.
    return const SizedBox.shrink();
  }
}
