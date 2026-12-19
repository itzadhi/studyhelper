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

  @override
  String get statusOn => 'இயக்கத்தில்';

  @override
  String get statusOff => 'நிறுத்தம்';

  @override
  String get statusSetup => 'அமைக்கவும்';

  @override
  String get localVpn => 'உள்ளூர் VPN';

  @override
  String get fiveMinLimit => '5 நிமிட வரம்பு';

  @override
  String get nightStreakWord => 'இரவு தொடர்ச்சி';

  @override
  String get yourTimeDetoxed => 'உங்கள் டிடாக்ஸ் நேரம்';

  @override
  String get todayLabel => 'இன்று';

  @override
  String get internetBlocked7Days => 'இணையத் தடை (7 நாட்கள்)';

  @override
  String get internetBlockerVpnTitle => 'இணையத் தடுப்பான் (உள்ளூர் VPN)';

  @override
  String get contributeGithub => 'GitHub-இல் பங்களிக்கவும்';

  @override
  String get suggestFeature => 'புதிய வசதியை பரிந்துரைக்கவும்';

  @override
  String get reportBug => 'பிழையைப் புகாரளிக்கவும்';

  @override
  String get scheduleLabel => 'அட்டவணை';

  @override
  String get openLabel => 'திற';

  @override
  String get protectedLabel => 'பாதுகாக்கப்பட்டது';

  @override
  String get coolingOffLabel => 'காத்திருப்பு காலம்';

  @override
  String get unlockWindowLabel => 'திறக்கும் நேரம்';

  @override
  String get offTapToLockIn => 'நிறுத்தம் · பூட்ட தட்டவும்';

  @override
  String get historyLabel => 'வரலாறு';

  @override
  String get checkLabel => 'சரிபார்';

  @override
  String appsCountLabel(int count) {
    return '$count செயலிகள்';
  }

  @override
  String groupsCountLabel(int count) {
    return '$count குழுக்கள்';
  }

  @override
  String grantedCountLabel(int count) {
    return '$count/6 அனுமதி';
  }

  @override
  String get focusScoreLabel => 'கவன மதிப்பெண்';

  @override
  String get overnightPillar => 'இரவு';

  @override
  String get focusPillar => 'கவனம்';

  @override
  String get detoxPillar => 'டிடாக்ஸ்';

  @override
  String get focusScoreExplainerTitle => 'கவன மதிப்பெண் என்றால் என்ன?';

  @override
  String get focusScoreExplainerBody =>
      'இரவு நேர பூட்டு தொடர்ச்சி, கவனம் & அதிகப் பயன்பாட்டுத் தடை அமைப்புகள் மற்றும் கண்காணிக்கப்படும் செயலிகளின் கட்டுப்பாடு ஆகியவற்றை 100% ஆஃப்லைனில் கணக்கிடுகிறது.';

  @override
  String get screenTimeLabel => 'திரை நேரம்';

  @override
  String get distractingAppsLabel => 'கவனச்சிதறல் செயலிகள்';

  @override
  String get avgLabel => 'சராசரி';

  @override
  String get buildingBaseline => '7-நாள் அடிப்படை உருவாகிறது';

  @override
  String get sanctuaryTagline => 'உங்கள் அமைதியான படிப்பு இடம்';

  @override
  String get pipGreeting => 'பிப் உங்கள் மேசையில் காவலாக உள்ளது';

  @override
  String get reflectionSheetTitle => 'சிறு படிப்புக் குறிப்பு';

  @override
  String get reflectionMoodPrompt => 'இந்த அமர்வு எப்படி இருந்தது?';

  @override
  String get reflectionNoteHint =>
      'ஒரு எண்ணம் அல்லது அடுத்த படியை எழுதுங்கள் (விருப்பம்)';

  @override
  String get reflectionSaveAction => 'குறிப்பைச் சேமி';

  @override
  String get reflectionSkipAction => 'இப்போது தவிர்';

  @override
  String get recentStudyNotesTitle => 'சமீபத்திய படிப்புக் குறிப்புகள்';

  @override
  String get recentStudyNotesEmpty =>
      'ஒரு கவன அமர்வை முடியுங்கள் அல்லது உங்கள் சிந்தனைகளை இங்கே பார்க்க ஒரு குறிப்பைச் சேர்க்கவும்.';

  @override
  String get gentleBoundaryBanner =>
      'மென்மையான எல்லை · குற்ற உணர்வு இன்றி கவனிக்க இடம்';

  @override
  String get completedTodayLabel => 'இன்று முடிந்தது';

  @override
  String get moodCalm => 'அமைதி';

  @override
  String get moodFocused => 'கவனம்';

  @override
  String get moodTired => 'சோர்வு';

  @override
  String get moodReset => 'புத்துணர்ச்சி';

  @override
  String get goalCompletedPraise => 'நன்று! இலக்கு முடிந்தது.';

  @override
  String get addReflectionButton => 'படிப்புக் குறிப்பு சேர்';
}
