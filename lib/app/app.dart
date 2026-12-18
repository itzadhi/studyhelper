import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyhelper/app/router.dart';
import 'package:studyhelper/core/l10n/app_strings.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/l10n/app_localizations.dart';

class StudyHelperApp extends ConsumerWidget {
  const StudyHelperApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final appLocale = ref.watch(localeProvider);
    final router = ref.watch(routerProvider);
    final platformBrightness = MediaQuery.platformBrightnessOf(context);
    final isDark =
        themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            platformBrightness == Brightness.dark);

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        systemNavigationBarIconBrightness: isDark
            ? Brightness.light
            : Brightness.dark,
      ),
    );

    return MaterialApp.router(
      title: 'StudyHelper',
      debugShowCheckedModeBanner: false,
      locale: switch (appLocale) {
        AppLocale.system => null,
        AppLocale.en => const Locale('en'),
        AppLocale.ta => const Locale('ta'),
      },
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) {
        if (!isDark) return child ?? const SizedBox.shrink();
        return Stack(
          fit: StackFit.expand,
          children: [
            const RepaintBoundary(child: _DarkGlassBackdrop()),
            ?child,
          ],
        );
      },
    );
  }
}

/// Cached frosted-glass ambient backdrop behind dark-mode routes.
class _DarkGlassBackdrop extends StatelessWidget {
  const _DarkGlassBackdrop();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.dark.bgCanvas,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -120,
            left: -80,
            child: _GlowOrb(
              color: AppColors.dark.accentLavender.withValues(alpha: 0.20),
              size: 360,
            ),
          ),
          Positioned(
            top: 220,
            right: -110,
            child: _GlowOrb(
              color: AppColors.dark.accentSky.withValues(alpha: 0.16),
              size: 340,
            ),
          ),
          Positioned(
            bottom: -100,
            left: -60,
            child: _GlowOrb(
              color: AppColors.dark.accentBlush.withValues(alpha: 0.14),
              size: 320,
            ),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.32),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0.0)]),
      ),
    );
  }
}
