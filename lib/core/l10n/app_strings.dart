import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppLocale { en, ta }

final localeProvider = NotifierProvider<LocaleController, AppLocale>(
  LocaleController.new,
);

class LocaleController extends Notifier<AppLocale> {
  @override
  AppLocale build() => AppLocale.en;

  void setLocale(AppLocale locale) {
    state = locale;
  }
}

class AppStrings {
  const AppStrings(this.locale);

  final AppLocale locale;

  static AppStrings of(WidgetRef ref) => AppStrings(ref.watch(localeProvider));

  bool get isTamil => locale == AppLocale.ta;

  Locale get flutterLocale => isTamil ? const Locale('ta') : const Locale('en');

  String get navHome => isTamil ? 'முகப்பு' : 'Home';
  String get navStats => isTamil ? 'புள்ளிவிவரம்' : 'Stats';
  String get navSettings => isTamil ? 'அமைப்புகள்' : 'Settings';

  String get greeting => isTamil ? 'வணக்கம்' : 'Hi, there';
  String get goalPromptLine1 => isTamil ? 'இன்றைய உங்கள்\n' : 'What is your\n';
  String get goalPromptLine2 => isTamil ? 'இலக்கு என்ன?' : 'goal for today?';
  String get chooseGoal => isTamil ? 'இலக்கைத் தேர்ந்தெடு' : 'Choose a goal';

  String get settingsTitle => isTamil ? 'அமைப்புகள்' : 'Settings';
  String get appearance => isTamil ? 'தோற்றம்' : 'Appearance';
  String get languageLabel => isTamil ? 'மொழி' : 'Language';
  String get backupLabel =>
      isTamil ? 'உள்ளூர் காப்பு / மீட்டமைப்பு' : 'Local Backup & Restore';
}
