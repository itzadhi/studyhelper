import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';
import 'package:studyhelper/l10n/app_localizations.dart';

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

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
