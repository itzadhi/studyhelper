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

/// Cached obsidian + top slate-mist radial spotlight behind dark-mode routes.
class _DarkGlassBackdrop extends StatelessWidget {
  const _DarkGlassBackdrop();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ObsidianSpotlightPainter(baseColor: AppColors.dark.bgCanvas),
      child: const SizedBox.expand(),
    );
  }
}

class _ObsidianSpotlightPainter extends CustomPainter {
  const _ObsidianSpotlightPainter({required this.baseColor});

  final Color baseColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = baseColor);

    final center = Offset(size.width * 0.5, size.height * 0.14);
    final radius = size.longestSide * 0.68;
    final spotlight = RadialGradient(
      colors: [
        const Color(0xFF242B33),
        const Color(0xFF12161B),
        baseColor.withValues(alpha: 0.0),
      ],
      stops: const [0.0, 0.48, 1.0],
    );
    final paint = Paint()
      ..isAntiAlias = true
      ..shader = spotlight.createShader(
        Rect.fromCircle(center: center, radius: radius),
      );
    canvas.drawRect(rect, paint);
  }

  @override
  bool shouldRepaint(covariant _ObsidianSpotlightPainter oldDelegate) =>
      oldDelegate.baseColor != baseColor;
}
