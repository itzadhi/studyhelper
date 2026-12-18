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
      color: const Color(0xFF05050A),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -110,
            left: -70,
            child: _GlowOrb(
              color: AppColors.dark.accentLavender.withValues(alpha: 0.34),
              size: 380,
            ),
          ),
          Positioned(
            top: 200,
            right: -100,
            child: _GlowOrb(
              color: AppColors.dark.accentSky.withValues(alpha: 0.28),
              size: 360,
            ),
          ),
          Positioned(
            bottom: -90,
            left: -40,
            child: _GlowOrb(
              color: AppColors.dark.accentBlush.withValues(alpha: 0.24),
              size: 340,
            ),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 34, sigmaY: 34),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.08),
                    Colors.black.withValues(alpha: 0.22),
                    Colors.white.withValues(alpha: 0.03),
                  ],
                ),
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
