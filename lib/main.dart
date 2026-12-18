import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyhelper/app/app.dart';
import 'package:studyhelper/app/router.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var initialMode = ThemeMode.dark;
  try {
    final saved = await StudyHelperHostApi().getThemeMode();
    initialMode = switch (saved) {
      AppThemeMode.system => ThemeMode.system,
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark => ThemeMode.dark,
    };
  } catch (_) {
    // Fallback to dark "Study" mood if channel is unavailable.
  }

  runApp(
    ProviderScope(
      overrides: [
        initialThemeModeProvider.overrideWithValue(initialMode),
        initialRouteProvider.overrideWithValue('/home'),
      ],
      child: const StudyHelperApp(),
    ),
  );
}
