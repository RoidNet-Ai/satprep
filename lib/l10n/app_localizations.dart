import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @adFree.
  ///
  /// In en, this message translates to:
  /// **'Pro features'**
  String get adFree;

  /// No description provided for @adInspectorOpening.
  ///
  /// In en, this message translates to:
  /// **'Ad Inspector: Opening...'**
  String get adInspectorOpening;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get appLanguage;

  /// The app's own name, shown on the splash, in settings and in share text
  ///
  /// In en, this message translates to:
  /// **'SAT Prep: Score Quest'**
  String get appName;

  /// No description provided for @bestValue.
  ///
  /// In en, this message translates to:
  /// **'BEST VALUE'**
  String get bestValue;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @contactUsOnWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Contact us on WhatsApp'**
  String get contactUsOnWhatsApp;

  /// No description provided for @correct.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get correct;

  /// No description provided for @developedByRoidNet.
  ///
  /// In en, this message translates to:
  /// **'Developed by RoidNet'**
  String get developedByRoidNet;

  /// No description provided for @didYouLikeApp.
  ///
  /// In en, this message translates to:
  /// **'Did you like the app?'**
  String get didYouLikeApp;

  /// No description provided for @feedbackHint.
  ///
  /// In en, this message translates to:
  /// **'Write your suggestion or issue here...'**
  String get feedbackHint;

  /// No description provided for @feedbackOrComplaint.
  ///
  /// In en, this message translates to:
  /// **'Send Suggestion / Complaint'**
  String get feedbackOrComplaint;

  /// No description provided for @feedbackSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Feedback submitted successfully. Thank you!'**
  String get feedbackSubmitted;

  /// No description provided for @finishQuiz.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finishQuiz;

  /// No description provided for @fullBreakdownFeature.
  ///
  /// In en, this message translates to:
  /// **'Help fund new content and updates'**
  String get fullBreakdownFeature;

  /// No description provided for @generalSettings.
  ///
  /// In en, this message translates to:
  /// **'General Settings'**
  String get generalSettings;

  /// No description provided for @iqraAcademy.
  ///
  /// In en, this message translates to:
  /// **'Iqra Academy'**
  String get iqraAcademy;

  /// No description provided for @knowIt.
  ///
  /// In en, this message translates to:
  /// **'Know it'**
  String get knowIt;

  /// No description provided for @legal.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get legal;

  /// No description provided for @moduleSub.
  ///
  /// In en, this message translates to:
  /// **'Stage 1 is a standard mix; your score routes stage 2 to harder or standard questions, like the digital SAT. 18 questions with a timer.'**
  String get moduleSub;

  /// No description provided for @moduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Adaptive practice module'**
  String get moduleTitle;

  /// No description provided for @nextQuestion.
  ///
  /// In en, this message translates to:
  /// **'Next question'**
  String get nextQuestion;

  /// No description provided for @noIDidNotLikeIt.
  ///
  /// In en, this message translates to:
  /// **'Not really'**
  String get noIDidNotLikeIt;

  /// No description provided for @noTestDate.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get noTestDate;

  /// No description provided for @nothingToRestore.
  ///
  /// In en, this message translates to:
  /// **'No previous purchase found'**
  String get nothingToRestore;

  /// No description provided for @otherRecommendedApps.
  ///
  /// In en, this message translates to:
  /// **'Other Apps We Recommend'**
  String get otherRecommendedApps;

  /// No description provided for @ourAppsChannel.
  ///
  /// In en, this message translates to:
  /// **'Our Apps Channel'**
  String get ourAppsChannel;

  /// No description provided for @pickSkill.
  ///
  /// In en, this message translates to:
  /// **'Pick a math skill for a 10-question drill'**
  String get pickSkill;

  /// No description provided for @planHint.
  ///
  /// In en, this message translates to:
  /// **'Set your test date to see a week-by-week focus plan.'**
  String get planHint;

  /// No description provided for @planMath.
  ///
  /// In en, this message translates to:
  /// **'Math drills: finish every skill\'s question pool once'**
  String get planMath;

  /// No description provided for @planModule.
  ///
  /// In en, this message translates to:
  /// **'One timed adaptive module per week'**
  String get planModule;

  /// No description provided for @planReview.
  ///
  /// In en, this message translates to:
  /// **'Final week: re-do missed questions and skim formula sheets'**
  String get planReview;

  /// No description provided for @planVocab.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary: 10 new cards a day, review the ones you miss'**
  String get planVocab;

  /// No description provided for @premiumActive.
  ///
  /// In en, this message translates to:
  /// **'Premium is active. Thank you!'**
  String get premiumActive;

  /// No description provided for @premiumFeatures.
  ///
  /// In en, this message translates to:
  /// **'Premium Features'**
  String get premiumFeatures;

  /// No description provided for @premiumLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get premiumLifetime;

  /// No description provided for @premiumMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get premiumMonthly;

  /// No description provided for @premiumWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get premiumWeekly;

  /// No description provided for @premiumYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get premiumYearly;

  /// No description provided for @pressBackAgainToExit.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit'**
  String get pressBackAgainToExit;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @privacySettings.
  ///
  /// In en, this message translates to:
  /// **'Privacy Settings'**
  String get privacySettings;

  /// No description provided for @questionsCount.
  ///
  /// In en, this message translates to:
  /// **'questions'**
  String get questionsCount;

  /// No description provided for @rateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate App'**
  String get rateApp;

  /// No description provided for @ratingDialogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your rating helps us improve and maintain the app.'**
  String get ratingDialogSubtitle;

  /// No description provided for @requestCustomAppDescription.
  ///
  /// In en, this message translates to:
  /// **'Request a custom mobile app for your business'**
  String get requestCustomAppDescription;

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get restorePurchases;

  /// No description provided for @retryModule.
  ///
  /// In en, this message translates to:
  /// **'Try another module'**
  String get retryModule;

  /// No description provided for @scoreDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'An estimate from this short practice set only - not an official College Board score prediction.'**
  String get scoreDisclaimer;

  /// No description provided for @scoreEstimate.
  ///
  /// In en, this message translates to:
  /// **'Rough score band'**
  String get scoreEstimate;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @setDate.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get setDate;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @shareAppWithFriends.
  ///
  /// In en, this message translates to:
  /// **'Share App with Friends'**
  String get shareAppWithFriends;

  /// No description provided for @shareMessage.
  ///
  /// In en, this message translates to:
  /// **'I recommend you download the {appName} app from the following link:\n{storeLink}'**
  String shareMessage(String appName, String storeLink);

  /// No description provided for @skillAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced Math'**
  String get skillAdvanced;

  /// No description provided for @skillAlgebra.
  ///
  /// In en, this message translates to:
  /// **'Algebra'**
  String get skillAlgebra;

  /// No description provided for @skillData.
  ///
  /// In en, this message translates to:
  /// **'Problem Solving & Data'**
  String get skillData;

  /// No description provided for @skillGeometry.
  ///
  /// In en, this message translates to:
  /// **'Geometry'**
  String get skillGeometry;

  /// No description provided for @solution.
  ///
  /// In en, this message translates to:
  /// **'Worked solution'**
  String get solution;

  /// No description provided for @startModule.
  ///
  /// In en, this message translates to:
  /// **'Start module'**
  String get startModule;

  /// No description provided for @stillLearning.
  ///
  /// In en, this message translates to:
  /// **'Still learning'**
  String get stillLearning;

  /// No description provided for @storeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Store is not available yet'**
  String get storeUnavailable;

  /// No description provided for @submitFeedback.
  ///
  /// In en, this message translates to:
  /// **'Submit Feedback'**
  String get submitFeedback;

  /// No description provided for @subscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get subscribe;

  /// No description provided for @supportAndInteraction.
  ///
  /// In en, this message translates to:
  /// **'Support & Interaction'**
  String get supportAndInteraction;

  /// No description provided for @supportDevFeature.
  ///
  /// In en, this message translates to:
  /// **'Support independent development'**
  String get supportDevFeature;

  /// No description provided for @tabDrills.
  ///
  /// In en, this message translates to:
  /// **'Drills'**
  String get tabDrills;

  /// No description provided for @tabModule.
  ///
  /// In en, this message translates to:
  /// **'Module'**
  String get tabModule;

  /// No description provided for @tabPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get tabPlan;

  /// No description provided for @tabVocab.
  ///
  /// In en, this message translates to:
  /// **'Vocab'**
  String get tabVocab;

  /// No description provided for @tapToFlip.
  ///
  /// In en, this message translates to:
  /// **'Tap the card to see the meaning'**
  String get tapToFlip;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get termsOfUse;

  /// No description provided for @testDate.
  ///
  /// In en, this message translates to:
  /// **'Your test date'**
  String get testDate;

  /// No description provided for @upgradeToPremium.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Premium'**
  String get upgradeToPremium;

  /// No description provided for @versionInfo.
  ///
  /// In en, this message translates to:
  /// **'App Version {version}'**
  String versionInfo(String version);

  /// No description provided for @weeklyFocus.
  ///
  /// In en, this message translates to:
  /// **'Weekly focus'**
  String get weeklyFocus;

  /// No description provided for @weeksLeftLabel.
  ///
  /// In en, this message translates to:
  /// **'weeks left'**
  String get weeksLeftLabel;

  /// No description provided for @yesILikeIt.
  ///
  /// In en, this message translates to:
  /// **'Yes, I like it'**
  String get yesILikeIt;

  /// No description provided for @reviewMistakes.
  ///
  /// In en, this message translates to:
  /// **'Review mistakes'**
  String get reviewMistakes;

  /// No description provided for @questTitle.
  ///
  /// In en, this message translates to:
  /// **'Score Quest'**
  String get questTitle;

  /// No description provided for @questSub.
  ///
  /// In en, this message translates to:
  /// **'Follow the campus path. Finish a station, earn a star, raise your score.'**
  String get questSub;

  /// No description provided for @todaysMission.
  ///
  /// In en, this message translates to:
  /// **'Today\'s mission'**
  String get todaysMission;

  /// No description provided for @missionSub.
  ///
  /// In en, this message translates to:
  /// **'10 questions, one station. Small steps every day.'**
  String get missionSub;

  /// No description provided for @tabMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get tabMap;

  /// No description provided for @freeOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{open} free of {total}'**
  String freeOfTotal(int open, int total);

  /// No description provided for @lockedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} locked'**
  String lockedCount(int count);

  /// No description provided for @watchAdPlus10.
  ///
  /// In en, this message translates to:
  /// **'Watch a video, open +10'**
  String get watchAdPlus10;

  /// No description provided for @watchAdSub.
  ///
  /// In en, this message translates to:
  /// **'Free for this station. No payment.'**
  String get watchAdSub;

  /// No description provided for @adNotReady.
  ///
  /// In en, this message translates to:
  /// **'Video is not ready yet. Try again soon.'**
  String get adNotReady;

  /// No description provided for @unlockedPlus10.
  ///
  /// In en, this message translates to:
  /// **'Opened +10 more. Good luck!'**
  String get unlockedPlus10;

  /// No description provided for @proUnlockAll.
  ///
  /// In en, this message translates to:
  /// **'Pro opens everything'**
  String get proUnlockAll;

  /// No description provided for @startStation.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startStation;

  /// No description provided for @onboard1Title.
  ///
  /// In en, this message translates to:
  /// **'Your score quest starts here'**
  String get onboard1Title;

  /// No description provided for @onboard1Body.
  ///
  /// In en, this message translates to:
  /// **'Short math drills and word cards, made for students. Simple words, big buttons.'**
  String get onboard1Body;

  /// No description provided for @onboard2Title.
  ///
  /// In en, this message translates to:
  /// **'Follow the campus map'**
  String get onboard2Title;

  /// No description provided for @onboard2Body.
  ///
  /// In en, this message translates to:
  /// **'Each station is one skill. 35% of every station is free, and every solution is free.'**
  String get onboard2Body;

  /// No description provided for @onboard3Title.
  ///
  /// In en, this message translates to:
  /// **'Beat your last score'**
  String get onboard3Title;

  /// No description provided for @onboard3Body.
  ///
  /// In en, this message translates to:
  /// **'Try the timed module, see your score band, then fix your mistakes step by step.'**
  String get onboard3Body;

  /// No description provided for @nextStep.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextStep;

  /// No description provided for @skipStep.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipStep;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Start the quest'**
  String get getStarted;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'Independent study app. Not affiliated with or endorsed by the College Board. SAT is a trademark of the College Board.'**
  String get disclaimer;

  /// No description provided for @paywallTitle.
  ///
  /// In en, this message translates to:
  /// **'Go Pro, finish the quest'**
  String get paywallTitle;

  /// No description provided for @paywallSub.
  ///
  /// In en, this message translates to:
  /// **'Open every question and word card. Quiet study, no interruptions. Solutions stay free for everyone.'**
  String get paywallSub;

  /// No description provided for @discountTitle.
  ///
  /// In en, this message translates to:
  /// **'Wait — student discount'**
  String get discountTitle;

  /// No description provided for @discountSub.
  ///
  /// In en, this message translates to:
  /// **'A lower price for the same Pro. This offer shows once, right now.'**
  String get discountSub;

  /// No description provided for @plansUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Plans are not available right now. The free stations still work.'**
  String get plansUnavailable;

  /// No description provided for @perWeek.
  ///
  /// In en, this message translates to:
  /// **'per week'**
  String get perWeek;

  /// No description provided for @perMonth.
  ///
  /// In en, this message translates to:
  /// **'per month'**
  String get perMonth;

  /// No description provided for @perYear.
  ///
  /// In en, this message translates to:
  /// **'per year'**
  String get perYear;

  /// No description provided for @oneTime.
  ///
  /// In en, this message translates to:
  /// **'one time'**
  String get oneTime;

  /// No description provided for @noAdsPro.
  ///
  /// In en, this message translates to:
  /// **'Quiet study with Pro'**
  String get noAdsPro;

  /// No description provided for @allOpenPro.
  ///
  /// In en, this message translates to:
  /// **'All 565 questions and 120 word cards open'**
  String get allOpenPro;

  /// No description provided for @freeSolutions.
  ///
  /// In en, this message translates to:
  /// **'Every solution is free, always'**
  String get freeSolutions;

  /// No description provided for @vocabLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'This word card is locked'**
  String get vocabLockedTitle;

  /// No description provided for @mistakesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No mistakes yet. Answer a few questions first.'**
  String get mistakesEmpty;

  /// No description provided for @modulePoolNote.
  ///
  /// In en, this message translates to:
  /// **'Free plan: questions come from your open stations.'**
  String get modulePoolNote;

  /// No description provided for @closeOffer.
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get closeOffer;

  /// No description provided for @skillReading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get skillReading;

  /// No description provided for @skillWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing'**
  String get skillWriting;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
