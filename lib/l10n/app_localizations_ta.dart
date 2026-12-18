// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appTitle => 'StudyHelper';

  @override
  String get navHome => 'முகப்பு';

  @override
  String get navStats => 'புள்ளிவிவரம்';

  @override
  String get navGroups => 'குழுக்கள்';

  @override
  String get navSettings => 'அமைப்புகள்';

  @override
  String get dailyCheckIn => 'தினசரி சரிபார்ப்பு';

  @override
  String get greeting => 'வணக்கம்';

  @override
  String get goalPromptLine1 => 'இன்றைய உங்கள்\n';

  @override
  String get goalPromptLine2 => 'இலக்கு என்ன?';

  @override
  String get chooseGoal => 'இலக்கைத் தேர்ந்தெடு';

  @override
  String get appMonitoring => 'செயலி கண்காணிப்பு';

  @override
  String get setAntiDoom => 'அதிகப் பயன்பாட்டுத்\nதடை';

  @override
  String get blockAllApps => 'அனைத்தையும்\nஇப்போது தடு';

  @override
  String get overnightBlockCard => 'இரவு நேரத் தடை';

  @override
  String nightStreakLabel(int count) {
    return '$count இரவு தொடர்ச்சி';
  }

  @override
  String get internetBlockCard => 'இணையத் தடை';

  @override
  String get settingsTitle => 'அமைப்புகள்';

  @override
  String get appearance => 'தோற்றம்';

  @override
  String get themeSystem => 'கணினி';

  @override
  String get themeLight => 'ஒளி';

  @override
  String get themeDark => 'இருள்';

  @override
  String get focusAndEngine => 'கவனம் & இயந்திரம்';

  @override
  String get antiDoomTitle => 'அதிகப் பயன்பாட்டுத் தடை';

  @override
  String get monitoredAppsTitle => 'கண்காணிக்கப்படும் செயலிகள்';

  @override
  String get overnightBlockTitle => 'இரவு நேரத் தடை';

  @override
  String get restrictionGroupsTitle => 'கட்டுப்பாட்டு குழுக்கள்';

  @override
  String get appSettingsTitle => 'செயலி அமைப்புகள்';

  @override
  String get protectionTitle => '30-நாள் பாதுகாப்பு';

  @override
  String get invincibleWindowTitle => 'மாற்ற முடியாத நேரம்';

  @override
  String get permissionsTitle => 'அனுமதிகள் & இயந்திரம்';

  @override
  String get languageLabel => 'மொழி';

  @override
  String get languageSystem => 'கணினி இயல்புநிலை';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTamil => 'தமிழ்';

  @override
  String get backupLabel => 'உள்ளூர் காப்பு / மீட்டமைப்பு';

  @override
  String get invisibleWindowTitle => 'மறைக்கப்பட்ட சாளரம்';

  @override
  String get oemBatteryTitle => 'பேட்டரி & தானியங்கி தொடக்கம்';

  @override
  String get communitySupportTitle => 'சமூகம் & ஆதரவு';

  @override
  String get whatsNewTitle => 'புதியவை & மாற்றங்கள்';

  @override
  String get blockOverlayReturnHome => 'முகப்புக்குச் செல்';

  @override
  String get blockOverlayEmergency => 'அவசர திறப்பு';

  @override
  String get blockOverlayBreathe =>
      'மெதுவாக மூச்சு விடுங்கள்... கட்டுப்பாடு உங்கள் கையில்.';

  @override
  String lockedOutsideWindow(String time) {
    return 'மாற்ற முடியாத நேரத்திற்கு வெளியே பூட்டப்பட்டுள்ளது. $time மணிக்கு திறக்கும்.';
  }
}
