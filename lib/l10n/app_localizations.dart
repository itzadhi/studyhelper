import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ta.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('en'),
    Locale('ta'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'StudyHelper'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get navStats;

  /// No description provided for @navGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get navGroups;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @dailyCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Daily check in'**
  String get dailyCheckIn;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, there'**
  String get greeting;

  /// No description provided for @goalPromptLine1.
  ///
  /// In en, this message translates to:
  /// **'What is your\n'**
  String get goalPromptLine1;

  /// No description provided for @goalPromptLine2.
  ///
  /// In en, this message translates to:
  /// **'goal for today?'**
  String get goalPromptLine2;

  /// No description provided for @chooseGoal.
  ///
  /// In en, this message translates to:
  /// **'Choose a goal'**
  String get chooseGoal;

  /// No description provided for @appMonitoring.
  ///
  /// In en, this message translates to:
  /// **'App Monitoring'**
  String get appMonitoring;

  /// No description provided for @setAntiDoom.
  ///
  /// In en, this message translates to:
  /// **'Set Anti-Doom\nScrolling'**
  String get setAntiDoom;

  /// No description provided for @blockAllApps.
  ///
  /// In en, this message translates to:
  /// **'Block All Apps\nNow'**
  String get blockAllApps;

  /// No description provided for @overnightBlockCard.
  ///
  /// In en, this message translates to:
  /// **'Overnight Block'**
  String get overnightBlockCard;

  /// No description provided for @nightStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} Night Streak'**
  String nightStreakLabel(int count);

  /// No description provided for @internetBlockCard.
  ///
  /// In en, this message translates to:
  /// **'Internet Block'**
  String get internetBlockCard;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @focusAndEngine.
  ///
  /// In en, this message translates to:
  /// **'Focus & Engine'**
  String get focusAndEngine;

  /// No description provided for @antiDoomTitle.
  ///
  /// In en, this message translates to:
  /// **'Anti-Doom Scrolling'**
  String get antiDoomTitle;

  /// No description provided for @monitoredAppsTitle.
  ///
  /// In en, this message translates to:
  /// **'Monitored apps'**
  String get monitoredAppsTitle;

  /// No description provided for @overnightBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Overnight block'**
  String get overnightBlockTitle;

  /// No description provided for @restrictionGroupsTitle.
  ///
  /// In en, this message translates to:
  /// **'Restriction Groups'**
  String get restrictionGroupsTitle;

  /// No description provided for @appSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'App settings'**
  String get appSettingsTitle;

  /// No description provided for @protectionTitle.
  ///
  /// In en, this message translates to:
  /// **'30-Day Protection'**
  String get protectionTitle;

  /// No description provided for @invincibleWindowTitle.
  ///
  /// In en, this message translates to:
  /// **'Invincible Window'**
  String get invincibleWindowTitle;

  /// No description provided for @permissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Permissions & Engine'**
  String get permissionsTitle;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageTamil.
  ///
  /// In en, this message translates to:
  /// **'தமிழ் (Tamil)'**
  String get languageTamil;

  /// No description provided for @backupLabel.
  ///
  /// In en, this message translates to:
  /// **'Local Backup & Restore'**
  String get backupLabel;

  /// No description provided for @oemBatteryTitle.
  ///
  /// In en, this message translates to:
  /// **'OEM Battery & Autostart'**
  String get oemBatteryTitle;

  /// No description provided for @communitySupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Community & Support'**
  String get communitySupportTitle;

  /// No description provided for @whatsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s New & Changelog'**
  String get whatsNewTitle;

  /// No description provided for @blockOverlayReturnHome.
  ///
  /// In en, this message translates to:
  /// **'Return Home'**
  String get blockOverlayReturnHome;

  /// No description provided for @blockOverlayEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency Unlock'**
  String get blockOverlayEmergency;

  /// No description provided for @blockOverlayBreathe.
  ///
  /// In en, this message translates to:
  /// **'Breathe in slowly... you are in control.'**
  String get blockOverlayBreathe;

  /// No description provided for @lockedOutsideWindow.
  ///
  /// In en, this message translates to:
  /// **'Locked outside Invincible Window. Opens at {time}.'**
  String lockedOutsideWindow(String time);

  /// No description provided for @statusOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get statusOn;

  /// No description provided for @statusOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get statusOff;

  /// No description provided for @statusSetup.
  ///
  /// In en, this message translates to:
  /// **'Setup'**
  String get statusSetup;

  /// No description provided for @localVpn.
  ///
  /// In en, this message translates to:
  /// **'Local VPN'**
  String get localVpn;

  /// No description provided for @fiveMinLimit.
  ///
  /// In en, this message translates to:
  /// **'5m limit'**
  String get fiveMinLimit;

  /// No description provided for @nightStreakWord.
  ///
  /// In en, this message translates to:
  /// **'Night Streak'**
  String get nightStreakWord;

  /// No description provided for @yourTimeDetoxed.
  ///
  /// In en, this message translates to:
  /// **'Your Time Detoxed'**
  String get yourTimeDetoxed;

  /// No description provided for @todayLabel.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get todayLabel;

  /// No description provided for @internetBlocked7Days.
  ///
  /// In en, this message translates to:
  /// **'Internet Blocked (7 Days)'**
  String get internetBlocked7Days;

  /// No description provided for @internetBlockerVpnTitle.
  ///
  /// In en, this message translates to:
  /// **'Internet Blocker (Local VPN)'**
  String get internetBlockerVpnTitle;

  /// No description provided for @contributeGithub.
  ///
  /// In en, this message translates to:
  /// **'Contribute on GitHub'**
  String get contributeGithub;

  /// No description provided for @suggestFeature.
  ///
  /// In en, this message translates to:
  /// **'Suggest a Feature'**
  String get suggestFeature;

  /// No description provided for @reportBug.
  ///
  /// In en, this message translates to:
  /// **'Report a Bug / Bug Fix'**
  String get reportBug;

  /// No description provided for @scheduleLabel.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get scheduleLabel;

  /// No description provided for @openLabel.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openLabel;

  /// No description provided for @protectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Protected'**
  String get protectedLabel;

  /// No description provided for @coolingOffLabel.
  ///
  /// In en, this message translates to:
  /// **'Cooling off'**
  String get coolingOffLabel;

  /// No description provided for @unlockWindowLabel.
  ///
  /// In en, this message translates to:
  /// **'Unlock window'**
  String get unlockWindowLabel;

  /// No description provided for @offTapToLockIn.
  ///
  /// In en, this message translates to:
  /// **'Off · Tap to lock in'**
  String get offTapToLockIn;

  /// No description provided for @historyLabel.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyLabel;

  /// No description provided for @checkLabel.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get checkLabel;

  /// No description provided for @appsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} apps'**
  String appsCountLabel(int count);

  /// No description provided for @groupsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} groups'**
  String groupsCountLabel(int count);

  /// No description provided for @grantedCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count}/6 granted'**
  String grantedCountLabel(int count);

  /// No description provided for @focusScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Focus Score'**
  String get focusScoreLabel;

  /// No description provided for @overnightPillar.
  ///
  /// In en, this message translates to:
  /// **'Overnight'**
  String get overnightPillar;

  /// No description provided for @focusPillar.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get focusPillar;

  /// No description provided for @detoxPillar.
  ///
  /// In en, this message translates to:
  /// **'Detox'**
  String get detoxPillar;

  /// No description provided for @focusScoreExplainerTitle.
  ///
  /// In en, this message translates to:
  /// **'What is Focus Score?'**
  String get focusScoreExplainerTitle;

  /// No description provided for @focusScoreExplainerBody.
  ///
  /// In en, this message translates to:
  /// **'Combines your overnight lock streak, focus & anti-doom settings, and monitored-app restraint — 100% offline.'**
  String get focusScoreExplainerBody;

  /// No description provided for @screenTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Screen Time'**
  String get screenTimeLabel;

  /// No description provided for @distractingAppsLabel.
  ///
  /// In en, this message translates to:
  /// **'Distracting Apps'**
  String get distractingAppsLabel;

  /// No description provided for @avgLabel.
  ///
  /// In en, this message translates to:
  /// **'AVG'**
  String get avgLabel;

  /// No description provided for @buildingBaseline.
  ///
  /// In en, this message translates to:
  /// **'Building 7-day baseline'**
  String get buildingBaseline;

  /// No description provided for @sanctuaryTagline.
  ///
  /// In en, this message translates to:
  /// **'Your quiet study sanctuary'**
  String get sanctuaryTagline;

  /// No description provided for @pipGreeting.
  ///
  /// In en, this message translates to:
  /// **'Pip is keeping watch on your desk'**
  String get pipGreeting;

  /// No description provided for @reflectionSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick study note'**
  String get reflectionSheetTitle;

  /// No description provided for @reflectionMoodPrompt.
  ///
  /// In en, this message translates to:
  /// **'How did that session feel?'**
  String get reflectionMoodPrompt;

  /// No description provided for @reflectionNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Jot down one thought or next step (optional)'**
  String get reflectionNoteHint;

  /// No description provided for @reflectionSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get reflectionSaveAction;

  /// No description provided for @reflectionSkipAction.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get reflectionSkipAction;

  /// No description provided for @recentStudyNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent Study Notes'**
  String get recentStudyNotesTitle;

  /// No description provided for @recentStudyNotesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Finish a focus sprint or add a quiet check-in note to see your reflections here.'**
  String get recentStudyNotesEmpty;

  /// No description provided for @gentleBoundaryBanner.
  ///
  /// In en, this message translates to:
  /// **'Gentle desk boundary · No guilt, just space to focus'**
  String get gentleBoundaryBanner;

  /// No description provided for @completedTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'Completed today'**
  String get completedTodayLabel;

  /// No description provided for @moodCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get moodCalm;

  /// No description provided for @moodFocused.
  ///
  /// In en, this message translates to:
  /// **'Focused'**
  String get moodFocused;

  /// No description provided for @moodTired.
  ///
  /// In en, this message translates to:
  /// **'Tired'**
  String get moodTired;

  /// No description provided for @moodReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get moodReset;

  /// No description provided for @goalCompletedPraise.
  ///
  /// In en, this message translates to:
  /// **'Nice work! Goal checked off.'**
  String get goalCompletedPraise;

  /// No description provided for @addReflectionButton.
  ///
  /// In en, this message translates to:
  /// **'Add study note'**
  String get addReflectionButton;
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
      <String>['en', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
