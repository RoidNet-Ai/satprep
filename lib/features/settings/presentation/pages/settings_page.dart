// ─── STRICT BRAND COMPLIANCE NOTICE ───
// This file is a strict master copy of the unified RoidNet Settings Page design.
// DO NOT modify any of the visual structures, cards, padding, decoration, colors,
// or layouts. Keep all UI components exactly as-is to preserve brand identity.
// Only adapt package imports and feature config flags if necessary.
// ────────────────────────────────────────

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:satprep/l10n/app_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/config/app_routes.dart';
import '../../../../core/services/ad_service.dart';
import '../../../../core/services/feedback_service.dart';
import '../providers/settings_provider.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  // Feedback submission (Firestore when Firebase is configured)
  Future<void> _submitFeedbackToFirestore(String message) async {
    await FeedbackService.submit(message);
  }

  void _showFeedbackDialog(BuildContext context, AppLocalizations l10n) {
    final controller = TextEditingController();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.rate_review_rounded,
                color: theme.colorScheme.primary,
                size: 32,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.submitFeedback,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: l10n.feedbackHint,
                filled: true,
                fillColor: isDark ? const Color(0xFF1E293B) : Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      if (controller.text.trim().isNotEmpty) {
                        await _submitFeedbackToFirestore(
                          controller.text.trim(),
                        );
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.feedbackSubmitted),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      l10n.send,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _handleRating(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.star_rounded, color: Colors.amber, size: 54),
              const SizedBox(height: 16),
              Text(
                l10n.didYouLikeApp,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.ratingDialogSubtitle,
                style: const TextStyle(fontSize: 13, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    final InAppReview inAppReview = InAppReview.instance;
                    if (await inAppReview.isAvailable()) {
                      await inAppReview.requestReview();
                    } else {
                      _launchUrl(
                        Platform.isIOS
                            ? AppConfig.appStoreUrl
                            : AppConfig.playStoreUrl,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    l10n.yesILikeIt,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _showFeedbackDialog(context, l10n);
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(l10n.noIDidNotLikeIt),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _shareApp(BuildContext context, AppLocalizations l10n) async {
    final box = context.findRenderObject() as RenderBox?;
    final String storeLink = Platform.isIOS
        ? AppConfig.appStoreUrl
        : AppConfig.playStoreUrl;

    final appName = Localizations.localeOf(context).languageCode == 'ar'
        ? AppConfig.appNameAr
        : AppConfig.appNameEn;

    final String text = l10n.shareMessage(appName, storeLink);

    await Share.share(
      text,
      subject: appName,
      sharePositionOrigin: box != null
          ? box.localToGlobal(Offset.zero) & box.size
          : null,
    );
  }

  void _showLanguagePicker(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    final notifier = ref.read(localeStateProvider.notifier);
    final currentLocale = ref.read(localeStateProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.appLanguage,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _LanguageOption(
              label: 'العربية',
              isSelected: currentLocale?.languageCode == 'ar',
              onTap: () {
                notifier.setLocale(const Locale('ar'));
                Navigator.pop(context);
              },
            ),
            _LanguageOption(
              label: 'English',
              isSelected: currentLocale?.languageCode == 'en',
              onTap: () {
                notifier.setLocale(const Locale('en'));
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final currentLocale = ref.watch(localeStateProvider);

    final languageDisplay = currentLocale?.languageCode == 'ar'
        ? 'العربية'
        : 'English';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.settings,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── 1. قسم اللغة والضبط ──
          _SectionHeader(title: l10n.generalSettings),
          _buildCard(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.language_outlined,
                  color: Colors.blue,
                ),
                title: Text(l10n.appLanguage),
                trailing: Text(
                  languageDisplay,
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onTap: () => _showLanguagePicker(context, ref, l10n),
              ),
            ],
            isDark: isDark,
          ),
          const SizedBox(height: 16),

          // ── 2. التفاعل والنشر ──
          _SectionHeader(title: l10n.supportAndInteraction),
          _buildCard(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.workspace_premium_outlined,
                  color: Color(0xFFF59E0B),
                ),
                title: Text(l10n.upgradeToPremium),
                onTap: () => context.push(AppRoutes.paywall),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.star_outline_rounded,
                  color: Colors.amber,
                ),
                title: Text(l10n.rateApp),
                onTap: () => _handleRating(context, l10n),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.feedback_outlined,
                  color: Colors.purple,
                ),
                title: Text(l10n.feedbackOrComplaint),
                onTap: () => _showFeedbackDialog(context, l10n),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.share_outlined, color: Colors.teal),
                title: Text(l10n.shareAppWithFriends),
                onTap: () => _shareApp(context, l10n),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.apps_outlined, color: Colors.pink),
                title: Text(l10n.otherRecommendedApps),
                onTap: () => _launchUrl(AppConfig.ourAppsUrl),
              ),
              const Divider(height: 1),
              ListTile(
                leading: SvgPicture.asset(
                  'assets/icons/whatsapp.svg',
                  width: 24,
                  height: 24,
                  colorFilter: const ColorFilter.mode(
                    Color(0xFF25D366),
                    BlendMode.srcIn,
                  ),
                ),
                title: Text(l10n.ourAppsChannel),
                onTap: () => _launchUrl(AppConfig.whatsappChannelUrl),
              ),
              if (AppConfig.isReligiousApp) ...[
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.menu_book_outlined,
                    color: Colors.brown,
                  ),
                  title: Text(l10n.iqraAcademy),
                  onTap: () => _launchUrl(AppConfig.iqraUrl),
                ),
              ],
            ],
            isDark: isDark,
          ),
          const SizedBox(height: 16),

          // ── 3. سياسة الخصوصية والبنود ──
          _SectionHeader(title: l10n.legal),
          _buildCard(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.privacy_tip_outlined,
                  color: Colors.grey,
                ),
                title: Text(l10n.privacyPolicy),
                onTap: () => _launchUrl(AppConfig.privacyPolicyUrl),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.description_outlined,
                  color: Colors.grey,
                ),
                title: Text(l10n.termsOfUse),
                onTap: () => _launchUrl(AppConfig.termsOfUseUrl),
              ),
              FutureBuilder<bool>(
                future: AdService.isConsentPrivacySettingsRequired,
                builder: (context, snapshot) {
                  if (snapshot.data == true) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(
                            Icons.gpp_maybe_outlined,
                            color: Colors.grey,
                          ),
                          title: Text(l10n.privacySettings), // ensure "privacySettings" is defined in localizations
                          onTap: () =>
                              AdService.showConsentRevocationForm(context),
                        ),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
            isDark: isDark,
          ),
          const SizedBox(height: 24),

          // ── 4. بطاقة المطور (تطوير RoidNet) ──
          _buildDeveloperInfoCard(
            theme,
            isDark,
            l10n,
            currentLocale?.languageCode ?? 'ar',
          ),
          const SizedBox(height: 16),

          // ── 5. رقم الإصدار وفتح Ad Inspector ──
          _VersionInfoWidget(isDark: isDark, l10n: l10n),
        ],
      ),
    );
  }

  Widget _buildCard({required List<Widget> children, required bool isDark}) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.grey[200]!,
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildDeveloperInfoCard(
    ThemeData theme,
    bool isDark,
    AppLocalizations l10n,
    String lang,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [
                  const Color(0xFF1E3A8A).withValues(alpha: 0.2),
                  const Color(0xFF0D9488).withValues(alpha: 0.1),
                ]
              : [
                  theme.colorScheme.primary.withValues(alpha: 0.05),
                  theme.colorScheme.primary.withValues(alpha: 0.02),
                ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.cyan.withValues(alpha: 0.15)
              : theme.colorScheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.cyan.withValues(alpha: 0.15)
                      : theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.code_rounded,
                  color: isDark ? Colors.cyanAccent : theme.colorScheme.primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.developedByRoidNet,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.requestCustomAppDescription,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _launchUrl(AppConfig.getWhatsappUrl(lang)),
              icon: const Icon(
                Icons.chat_outlined,
                color: Colors.white,
                size: 20,
              ),
              label: Text(
                l10n.contactUsOnWhatsApp,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF25D366), // WhatsApp Green
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              InkWell(
                onTap: () => _launchUrl(AppConfig.roidnetUrl),
                child: Row(
                  children: [
                    Icon(
                      Icons.language_outlined,
                      size: 16,
                      color: isDark
                          ? Colors.cyanAccent
                          : theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'www.roidnet.com',
                      style: TextStyle(
                        fontSize: 12,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              InkWell(
                onTap: () => _launchUrl(
                  'tel:${AppConfig.contactPhone.replaceAll(' ', '')}',
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.phone_android_outlined,
                      size: 16,
                      color: isDark
                          ? Colors.cyanAccent
                          : theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        AppConfig.contactPhone,
                        style: const TextStyle(
                          fontSize: 12,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 8, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      title: Text(
        label,
        style: TextStyle(
          color: isSelected ? theme.colorScheme.primary : null,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: isSelected
          ? Icon(Icons.check_circle, color: theme.colorScheme.primary, size: 22)
          : null,
      onTap: onTap,
    );
  }
}

class _VersionInfoWidget extends StatefulWidget {
  final bool isDark;
  final AppLocalizations l10n;
  const _VersionInfoWidget({required this.isDark, required this.l10n});

  @override
  State<_VersionInfoWidget> createState() => _VersionInfoWidgetState();
}

class _VersionInfoWidgetState extends State<_VersionInfoWidget> {
  int _tapCount = 0;
  late final Future<PackageInfo> _packageInfoFuture;

  @override
  void initState() {
    super.initState();
    _packageInfoFuture = PackageInfo.fromPlatform();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: _packageInfoFuture,
      builder: (context, snapshot) {
        final version = snapshot.data?.version ?? '1.0.0';
        final build = snapshot.data?.buildNumber ?? '1';
        return GestureDetector(
          onTap: () {
            _tapCount++;
            if (_tapCount >= 7) {
              _tapCount = 0;
              // Open Google Mobile Ads Ad Inspector
              try {
                AdService.openAdInspector();
              } catch (e) {
                debugPrint('Ad Inspector Error: $e');
              }
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(widget.l10n.adInspectorOpening)),
              );
            }
          },
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                widget.l10n.versionInfo('$version ($build)'),
                style: TextStyle(
                  color: widget.isDark ? Colors.white30 : Colors.black26,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
