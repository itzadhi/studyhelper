import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';

enum AppLocale { system, en, ta }

final localeProvider = NotifierProvider<LocaleController, AppLocale>(
  LocaleController.new,
);

class LocaleController extends Notifier<AppLocale> {
  bool _loaded = false;

  @override
  AppLocale build() {
    if (!_loaded) {
      _loaded = true;
      _loadSaved();
    }
    return AppLocale.en;
  }

  Future<void> _loadSaved() async {
    try {
      final code = await ref.read(hostApiProvider).getLocale();
      if (code == 'ta' && state != AppLocale.ta) {
        state = AppLocale.ta;
      } else if (code == 'system' && state != AppLocale.system) {
        state = AppLocale.system;
      }
    } catch (_) {
      // Ignore in widget tests without a platform channel.
    }
  }

  Future<void> setLocale(AppLocale locale) async {
    state = locale;
    try {
      await ref.read(hostApiProvider).setLocale(locale.name);
    } catch (_) {
      // Ignore in widget tests.
    }
  }
}

class AppStrings {
  const AppStrings(this.locale);

  final AppLocale locale;

  static AppStrings of(WidgetRef ref) => AppStrings(ref.watch(localeProvider));

  bool get isTamil {
    if (locale == AppLocale.ta) return true;
    if (locale == AppLocale.system) {
      return WidgetsBinding.instance.platformDispatcher.locale.languageCode ==
          'ta';
    }
    return false;
  }

  Locale? get flutterLocale => switch (locale) {
    AppLocale.system => null,
    AppLocale.en => const Locale('en'),
    AppLocale.ta => const Locale('ta'),
  };

  String get navHome => isTamil ? 'முகப்பு' : 'Home';
  String get navStats => isTamil ? 'புள்ளிவிவரம்' : 'Stats';
  String get navSettings => isTamil ? 'அமைப்புகள்' : 'Settings';

  String get greeting => isTamil ? 'வணக்கம்' : 'Hi, there';
  String get goalPromptLine1 => isTamil ? 'இன்றைய உங்கள்\n' : 'What is your\n';
  String get goalPromptLine2 => isTamil ? 'இலக்கு என்ன?' : 'goal for today?';
  String get chooseGoal => isTamil ? 'இலக்கைத் தேர்ந்தெடு' : 'Choose a goal';

  String get setAntiDoom =>
      isTamil ? 'அதிகப் பயன்பாட்டுத்\nதடை' : 'Set Anti-Doom\nScrolling';
  String get blockAllApps =>
      isTamil ? 'அனைத்தையும்\nஇப்போது தடு' : 'Block All Apps\nNow';

  String get settingsTitle => isTamil ? 'அமைப்புகள்' : 'Settings';
  String get appearance => isTamil ? 'தோற்றம்' : 'Appearance';
  String get themeSystem => isTamil ? 'கணினி' : 'System';
  String get themeLight => isTamil ? 'ஒளி' : 'Light';
  String get themeDark => isTamil ? 'இருள்' : 'Dark';

  String get focusAndEngine => isTamil ? 'கவனம் & இயந்திரம்' : 'Focus & Engine';
  String get antiDoomTitle =>
      isTamil ? 'அதிகப் பயன்பாட்டுத் தடை' : 'Anti-Doom Scrolling';
  String get monitoredAppsTitle =>
      isTamil ? 'கண்காணிக்கப்படும் செயலிகள்' : 'Monitored apps';
  String get overnightBlockTitle =>
      isTamil ? 'இரவு நேரத் தடை' : 'Overnight block';
  String get appSettingsTitle => isTamil ? 'செயலி அமைப்புகள்' : 'App settings';
  String get protectionTitle =>
      isTamil ? '30-நாள் பாதுகாப்பு' : '30-Day Protection';
  String get invincibleWindowTitle =>
      isTamil ? 'மாற்ற முடியாத நேரம்' : 'Invincible Window';
  String get permissionsTitle =>
      isTamil ? 'அனுமதிகள் & இயந்திரம்' : 'Permissions & Engine';
  String get languageLabel => isTamil ? 'மொழி' : 'Language';
  String get backupLabel =>
      isTamil ? 'உள்ளூர் காப்பு / மீட்டமைப்பு' : 'Local Backup & Restore';
  String get oemBatteryTitle =>
      isTamil ? 'பேட்டரி & தானியங்கி தொடக்கம்' : 'OEM Battery & Autostart';
}
