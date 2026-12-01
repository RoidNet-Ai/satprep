// Brand-compliant unified RoidNet splash screen (master template).
// Only service initialization blocks are adapted: Firebase initializes only
// when AppConfig.firebaseEnabled is true (config files land via /info).

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/config/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/services/ad_service.dart';
import '../../../../core/services/premium_service.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  double _loadProgress = 0.0;
  String _statusText = 'Loading...';

  @override
  void initState() {
    super.initState();
    _startInitialization();
  }

  Future<void> _startInitialization() async {
    final startTime = DateTime.now();

    try {
      final isAr =
          mounted && Localizations.localeOf(context).languageCode == 'ar';

      setState(() {
        _loadProgress = 0.15;
        _statusText = isAr
            ? 'تهيئة الخدمات الأساسية...'
            : 'Initializing core services...';
      });

      // 1. Initialize Firebase (only when config files are ingested)
      if (AppConfig.firebaseEnabled) {
        await Firebase.initializeApp();
      }

      setState(() {
        _loadProgress = 0.50;
        _statusText = isAr
            ? 'جاري تحميل البيانات والتفضيلات...'
            : 'Loading data and settings...';
      });

      // 2. iOS App Tracking Transparency (ATT)
      if (Platform.isIOS) {
        try {
          await Future.delayed(const Duration(milliseconds: 1000));
          await AppTrackingTransparency.requestTrackingAuthorization();
        } catch (e) {
          debugPrint('ATT request failed: $e');
        }
      }

      // 3. Initialize Ads SDK (handles UMP consent & SDK initialization)
      await AdService.init();

      // 4. Initialize RevenueCat (no-op until API keys are ingested)
      await PremiumService.init();

      setState(() {
        _loadProgress = 1.0;
        _statusText = isAr ? 'جاهز' : 'Ready';
      });
    } catch (e) {
      debugPrint('Initialization error: $e');
      setState(() {
        _statusText = 'Starting...';
      });
    }

    // Keep the splash visible for at least 1.8 seconds for premium feel
    final elapsed = DateTime.now().difference(startTime);
    final remaining = const Duration(milliseconds: 1800) - elapsed;
    if (remaining > Duration.zero) {
      await Future.delayed(remaining);
    }

    if (mounted) {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final appName = isAr ? AppConfig.appNameAr : AppConfig.appNameEn;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo container with animated premium glow
            Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.2),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(70),
                    child: Image.asset(
                      'assets/icons/icon.webp',
                      fit: BoxFit.cover,
                    ),
                  ),
                )
                .animate(
                  onPlay: (controller) => controller.repeat(reverse: true),
                )
                .scale(
                  begin: const Offset(0.95, 0.95),
                  end: const Offset(1.05, 1.05),
                  duration: 1500.ms,
                  curve: Curves.easeInOut,
                ),
            const SizedBox(height: 32),

            // App name
            Text(
                  appName,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                  textAlign: TextAlign.center,
                )
                .animate()
                .fadeIn(duration: 800.ms)
                .slideY(
                  begin: 0.2,
                  end: 0,
                  duration: 800.ms,
                  curve: Curves.easeOutQuad,
                ),
            const SizedBox(height: 48),

            // Progress loading indicator & status text
            SizedBox(
              width: 180,
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _loadProgress,
                      backgroundColor: Colors.white10,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                      minHeight: 4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _statusText,
                    style: TextStyle(
                      color: AppColors.textSecondary.withValues(alpha: 0.7),
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 400.ms, duration: 600.ms),
          ],
        ),
      ),
    );
  }
}
