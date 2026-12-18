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
  String get invisibleWindowTitle => 'Invisible Window';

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
}
