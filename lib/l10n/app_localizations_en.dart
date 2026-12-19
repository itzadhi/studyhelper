// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'StudyHelper';

  @override
  String get navHome => 'Home';

  @override
  String get navStats => 'Stats';

  @override
  String get navGroups => 'Groups';

  @override
  String get navSettings => 'Settings';

  @override
  String get dailyCheckIn => 'Daily check in';

  @override
  String get greeting => 'Hi, there';

  @override
  String get goalPromptLine1 => 'What is your\n';

  @override
  String get goalPromptLine2 => 'goal for today?';

  @override
  String get chooseGoal => 'Choose a goal';

  @override
  String get appMonitoring => 'App Monitoring';

  @override
  String get setAntiDoom => 'Set Anti-Doom\nScrolling';

  @override
  String get blockAllApps => 'Block All Apps\nNow';

  @override
  String get overnightBlockCard => 'Overnight Block';

  @override
  String nightStreakLabel(int count) {
    return '$count Night Streak';
  }

  @override
  String get internetBlockCard => 'Internet Block';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get focusAndEngine => 'Focus & Engine';

  @override
  String get antiDoomTitle => 'Anti-Doom Scrolling';

  @override
  String get monitoredAppsTitle => 'Monitored apps';

  @override
  String get overnightBlockTitle => 'Overnight block';

  @override
  String get restrictionGroupsTitle => 'Restriction Groups';

  @override
  String get appSettingsTitle => 'App settings';

  @override
  String get protectionTitle => '30-Day Protection';

  @override
  String get invincibleWindowTitle => 'Invincible Window';

  @override
  String get permissionsTitle => 'Permissions & Engine';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTamil => 'தமிழ் (Tamil)';

  @override
  String get backupLabel => 'Local Backup & Restore';

  @override
  String get oemBatteryTitle => 'OEM Battery & Autostart';

  @override
  String get communitySupportTitle => 'Community & Support';

  @override
  String get whatsNewTitle => 'What\'s New & Changelog';

  @override
  String get blockOverlayReturnHome => 'Return Home';

  @override
  String get blockOverlayEmergency => 'Emergency Unlock';

  @override
  String get blockOverlayBreathe => 'Breathe in slowly... you are in control.';

  @override
  String lockedOutsideWindow(String time) {
    return 'Locked outside Invincible Window. Opens at $time.';
  }

  @override
  String get statusOn => 'On';

  @override
  String get statusOff => 'Off';

  @override
  String get statusSetup => 'Setup';

  @override
  String get localVpn => 'Local VPN';

  @override
  String get fiveMinLimit => '5m limit';

  @override
  String get nightStreakWord => 'Night Streak';

  @override
  String get yourTimeDetoxed => 'Your Time Detoxed';

  @override
  String get todayLabel => 'today';

  @override
  String get internetBlocked7Days => 'Internet Blocked (7 Days)';

  @override
  String get internetBlockerVpnTitle => 'Internet Blocker (Local VPN)';

  @override
  String get contributeGithub => 'Contribute on GitHub';

  @override
  String get suggestFeature => 'Suggest a Feature';

  @override
  String get reportBug => 'Report a Bug / Bug Fix';

  @override
  String get scheduleLabel => 'Schedule';

  @override
  String get openLabel => 'Open';

  @override
  String get protectedLabel => 'Protected';

  @override
  String get coolingOffLabel => 'Cooling off';

  @override
  String get unlockWindowLabel => 'Unlock window';

  @override
  String get offTapToLockIn => 'Off · Tap to lock in';

  @override
  String get historyLabel => 'History';

  @override
  String get checkLabel => 'Check';

  @override
  String appsCountLabel(int count) {
    return '$count apps';
  }

  @override
  String groupsCountLabel(int count) {
    return '$count groups';
  }

  @override
  String grantedCountLabel(int count) {
    return '$count/6 granted';
  }

  @override
  String get focusScoreLabel => 'Focus Score';

  @override
  String get overnightPillar => 'Overnight';

  @override
  String get focusPillar => 'Focus';

  @override
  String get detoxPillar => 'Detox';

  @override
  String get focusScoreExplainerTitle => 'What is Focus Score?';

  @override
  String get focusScoreExplainerBody =>
      'Combines your overnight lock streak, focus & anti-doom settings, and monitored-app restraint — 100% offline.';

  @override
  String get screenTimeLabel => 'Screen Time';

  @override
  String get distractingAppsLabel => 'Distracting Apps';

  @override
  String get avgLabel => 'AVG';

  @override
  String get buildingBaseline => 'Building 7-day baseline';

  @override
  String get sanctuaryTagline => 'Your quiet study sanctuary';

  @override
  String get pipGreeting => 'Pip is keeping watch on your desk';

  @override
  String get reflectionSheetTitle => 'Quick study note';

  @override
  String get reflectionMoodPrompt => 'How did that session feel?';

  @override
  String get reflectionNoteHint =>
      'Jot down one thought or next step (optional)';

  @override
  String get reflectionSaveAction => 'Save note';

  @override
  String get reflectionSkipAction => 'Skip for now';

  @override
  String get recentStudyNotesTitle => 'Recent Study Notes';

  @override
  String get recentStudyNotesEmpty =>
      'Finish a focus sprint or add a quiet check-in note to see your reflections here.';

  @override
  String get gentleBoundaryBanner =>
      'Gentle desk boundary · No guilt, just space to focus';

  @override
  String get completedTodayLabel => 'Completed today';

  @override
  String get moodCalm => 'Calm';

  @override
  String get moodFocused => 'Focused';

  @override
  String get moodTired => 'Tired';

  @override
  String get moodReset => 'Reset';

  @override
  String get goalCompletedPraise => 'Nice work! Goal checked off.';

  @override
  String get addReflectionButton => 'Add study note';
}
