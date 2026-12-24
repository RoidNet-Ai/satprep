/// Unified RoidNet AppConfig. All app-specific metadata and external links
/// flow through this class. Never hardcode these values elsewhere.
class AppConfig {
  static const String appNameEn = 'SAT Prep: Score Quest';
  static const String appNameAr = 'تحضير SAT';
  static const String packageName = 'com.roidnet.satprep';

  static String get packageSuffix =>
      packageName.replaceFirst('com.roidnet.', '');

  // Feature flags
  static const bool supportsHuawei = false;
  static const bool isReligiousApp = false;

  /// Firebase stays disabled until `google-services.json` /
  /// `GoogleService-Info.plist` are ingested through the /info pipeline.
  static const bool firebaseEnabled = true; // project roidnet-ai-4

  // Firebase Firestore config
  static const String feedbackCollection = 'feedback';

  // Dynamic links with automatic UTM source tracking
  static String get privacyPolicyUrl =>
      'https://roidnet.com/links/app-privacy.html?utm_source=$packageSuffix';
  static String get termsOfUseUrl =>
      'https://roidnet.com/links/app-terms.html?utm_source=$packageSuffix';
  static String get iqraUrl =>
      'https://roidnet.com/links/iqra.html?utm_source=$packageSuffix';
  static String get ourAppsUrl =>
      'https://roidnet.com/links/apps.html?utm_source=$packageSuffix';
  static String get whatsappChannelUrl =>
      'https://roidnet.com/l/wa-channel/?utm_source=$packageSuffix';

  // Branding & contacts
  static const String roidnetUrl = 'https://roidnet.com/';
  static const String supportEmail = 'info@roidnet.com';
  static const String developerName = 'RoidNet';
  static const String whatsappNumber = '+963933025098';

  static String getWhatsappUrl(String languageCode) {
    final isArabic = languageCode == 'ar';
    final appName = isArabic ? appNameAr : appNameEn;
    // A branch per language the app declares. This had two, for three.
    final message = switch (languageCode) {
      'ar' => 'السلام عليكم، أنا قادم من تطبيق ($appName) وأرغب في الاستفسار عن خدمات تطوير التطبيقات مخصصة.',
      'es' => 'Hola, les escribo desde la aplicación ($appName) y quiero consultar por sus servicios de desarrollo de aplicaciones a medida.',
      _ => 'Hello, I am coming from ($appName) app and I want to inquire about custom app development services.',
    };
    return 'https://wa.me/${whatsappNumber.replaceAll('+', '').replaceAll(' ', '')}?text=${Uri.encodeComponent(message)}';
  }

  static const String appStoreId = '';
  static String get appStoreUrl => 'https://apps.apple.com/app/id$appStoreId';
  static String get playStoreUrl =>
      'https://play.google.com/store/apps/details?id=$packageName';
}
