import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';

/// Initial theme mode read synchronously before first frame (via main.dart).
final initialThemeModeProvider = Provider<ThemeMode>((ref) => ThemeMode.system);

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ref.read(initialThemeModeProvider);

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    final pigeonMode = switch (mode) {
      ThemeMode.system => AppThemeMode.system,
      ThemeMode.light => AppThemeMode.light,
      ThemeMode.dark => AppThemeMode.dark,
    };
    try {
      await ref.read(hostApiProvider).setThemeMode(pigeonMode);
    } catch (_) {
      // Ignore in widget tests without a platform channel.
    }
  }

  Future<void> toggleDarkLight() async {
    await setMode(state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
  }
}

abstract final class AppRadii {
  static const double card = 24.0;
  static const double hero = 28.0;
  static const double tile = 16.0;
  static const double pill = 999.0;
}

abstract final class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double xxxl = 32.0;
}

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.bgCanvas,
    required this.bgSurface,
    required this.bgSurfaceAlt,
    required this.textPrimary,
    required this.textSecondary,
    required this.borderSubtle,
    required this.borderStrong,
    required this.cardButter,
    required this.cardSage,
    required this.cardSky,
    required this.cardPeach,
    required this.cardPeriwinkle,
    required this.accentCobalt,
    required this.accentTeal,
    required this.accentCoral,
    required this.accentAmber,
    required this.accentMint,
    required this.onAccent,
    required this.circleButtonBg,
    required this.circleButtonFg,
    required this.navBg,
    required this.navBorder,
    required this.navInactiveBg,
    required this.navInactiveFg,
    required this.navActiveBg,
    required this.navActiveFg,
  });

  final Color bgCanvas;
  final Color bgSurface;
  final Color bgSurfaceAlt;
  final Color textPrimary;
  final Color textSecondary;
  final Color borderSubtle;
  final Color borderStrong;

  // Highlighter card fills (Warm Paper in Light, Chalkboard Tints in Dark)
  final Color cardButter;
  final Color cardSage;
  final Color cardSky;
  final Color cardPeach;
  final Color cardPeriwinkle;

  // High-contrast ink/chalk accents (WCAG AA >= 4.5:1 with onAccent)
  final Color accentCobalt;
  final Color accentTeal;
  final Color accentCoral;
  final Color accentAmber;
  final Color accentMint;
  final Color onAccent;

  final Color circleButtonBg;
  final Color circleButtonFg;

  final Color navBg;
  final Color navBorder;
  final Color navInactiveBg;
  final Color navInactiveFg;
  final Color navActiveBg;
  final Color navActiveFg;

  /// Light Mode: "Warm Sketchbook Paper" (#FAF7F0 canvas, #1C1B18 pen ink).
  static const light = AppColors(
    bgCanvas: Color(0xFFFAF7F0),
    bgSurface: Color(0xFFFFFFFF),
    bgSurfaceAlt: Color(0xFFF2ECE1),
    textPrimary: Color(0xFF1C1B18),
    textSecondary: Color(0xFF57534E),
    borderSubtle: Color(0xFFDFD8C8),
    borderStrong: Color(0xFF292524),
    cardButter: Color(0xFFFFF1B8),
    cardSage: Color(0xFFD4F0DE),
    cardSky: Color(0xFFD2ECFA),
    cardPeach: Color(0xFFFFE0D4),
    cardPeriwinkle: Color(0xFFE0E3FC),
    accentCobalt: Color(0xFF2B4CE0),
    accentTeal: Color(0xFF0F766E),
    accentCoral: Color(0xFFC2412D),
    accentAmber: Color(0xFF9A5B04),
    accentMint: Color(0xFF15803D),
    onAccent: Color(0xFFFFFFFF),
    circleButtonBg: Color(0xFF1C1B18),
    circleButtonFg: Color(0xFFFAF7F0),
    navBg: Color(0xFFFFFFFF),
    navBorder: Color(0xFF292524),
    navInactiveBg: Color(0xFFF2ECE1),
    navInactiveFg: Color(0xFF1C1B18),
    navActiveBg: Color(0xFF2B4CE0),
    navActiveFg: Color(0xFFFFFFFF),
  );

  /// Dark Mode: "Midnight Sketchpad" (#14161A slate chalkboard, #F5F2EB chalk).
  static const dark = AppColors(
    bgCanvas: Color(0xFF14161A),
    bgSurface: Color(0xFF1D2026),
    bgSurfaceAlt: Color(0xFF262A33),
    textPrimary: Color(0xFFF5F2EB),
    textSecondary: Color(0xFFB3B0A6),
    borderSubtle: Color(0xFF333844),
    borderStrong: Color(0xFF525A6D),
    cardButter: Color(0xFF2B2516),
    cardSage: Color(0xFF172921),
    cardSky: Color(0xFF172536),
    cardPeach: Color(0xFF2E1E1B),
    cardPeriwinkle: Color(0xFF212036),
    accentCobalt: Color(0xFF8AA6FF),
    accentTeal: Color(0xFF5EEAD4),
    accentCoral: Color(0xFFFCA58E),
    accentAmber: Color(0xFFFDE047),
    accentMint: Color(0xFF86EFAC),
    onAccent: Color(0xFF111318),
    circleButtonBg: Color(0xFFF5F2EB),
    circleButtonFg: Color(0xFF14161A),
    navBg: Color(0xFF1D2026),
    navBorder: Color(0xFF525A6D),
    navInactiveBg: Color(0xFF262A33),
    navInactiveFg: Color(0xFFB3B0A6),
    navActiveBg: Color(0xFF8AA6FF),
    navActiveFg: Color(0xFF111318),
  );

  @override
  AppColors copyWith({
    Color? bgCanvas,
    Color? bgSurface,
    Color? bgSurfaceAlt,
    Color? textPrimary,
    Color? textSecondary,
    Color? borderSubtle,
    Color? borderStrong,
    Color? cardButter,
    Color? cardSage,
    Color? cardSky,
    Color? cardPeach,
    Color? cardPeriwinkle,
    Color? accentCobalt,
    Color? accentTeal,
    Color? accentCoral,
    Color? accentAmber,
    Color? accentMint,
    Color? onAccent,
    Color? circleButtonBg,
    Color? circleButtonFg,
    Color? navBg,
    Color? navBorder,
    Color? navInactiveBg,
    Color? navInactiveFg,
    Color? navActiveBg,
    Color? navActiveFg,
  }) {
    return AppColors(
      bgCanvas: bgCanvas ?? this.bgCanvas,
      bgSurface: bgSurface ?? this.bgSurface,
      bgSurfaceAlt: bgSurfaceAlt ?? this.bgSurfaceAlt,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderStrong: borderStrong ?? this.borderStrong,
      cardButter: cardButter ?? this.cardButter,
      cardSage: cardSage ?? this.cardSage,
      cardSky: cardSky ?? this.cardSky,
      cardPeach: cardPeach ?? this.cardPeach,
      cardPeriwinkle: cardPeriwinkle ?? this.cardPeriwinkle,
      accentCobalt: accentCobalt ?? this.accentCobalt,
      accentTeal: accentTeal ?? this.accentTeal,
      accentCoral: accentCoral ?? this.accentCoral,
      accentAmber: accentAmber ?? this.accentAmber,
      accentMint: accentMint ?? this.accentMint,
      onAccent: onAccent ?? this.onAccent,
      circleButtonBg: circleButtonBg ?? this.circleButtonBg,
      circleButtonFg: circleButtonFg ?? this.circleButtonFg,
      navBg: navBg ?? this.navBg,
      navBorder: navBorder ?? this.navBorder,
      navInactiveBg: navInactiveBg ?? this.navInactiveBg,
      navInactiveFg: navInactiveFg ?? this.navInactiveFg,
      navActiveBg: navActiveBg ?? this.navActiveBg,
      navActiveFg: navActiveFg ?? this.navActiveFg,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      bgCanvas: Color.lerp(bgCanvas, other.bgCanvas, t)!,
      bgSurface: Color.lerp(bgSurface, other.bgSurface, t)!,
      bgSurfaceAlt: Color.lerp(bgSurfaceAlt, other.bgSurfaceAlt, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      cardButter: Color.lerp(cardButter, other.cardButter, t)!,
      cardSage: Color.lerp(cardSage, other.cardSage, t)!,
      cardSky: Color.lerp(cardSky, other.cardSky, t)!,
      cardPeach: Color.lerp(cardPeach, other.cardPeach, t)!,
      cardPeriwinkle: Color.lerp(cardPeriwinkle, other.cardPeriwinkle, t)!,
      accentCobalt: Color.lerp(accentCobalt, other.accentCobalt, t)!,
      accentTeal: Color.lerp(accentTeal, other.accentTeal, t)!,
      accentCoral: Color.lerp(accentCoral, other.accentCoral, t)!,
      accentAmber: Color.lerp(accentAmber, other.accentAmber, t)!,
      accentMint: Color.lerp(accentMint, other.accentMint, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      circleButtonBg: Color.lerp(circleButtonBg, other.circleButtonBg, t)!,
      circleButtonFg: Color.lerp(circleButtonFg, other.circleButtonFg, t)!,
      navBg: Color.lerp(navBg, other.navBg, t)!,
      navBorder: Color.lerp(navBorder, other.navBorder, t)!,
      navInactiveBg: Color.lerp(navInactiveBg, other.navInactiveBg, t)!,
      navInactiveFg: Color.lerp(navInactiveFg, other.navInactiveFg, t)!,
      navActiveBg: Color.lerp(navActiveBg, other.navActiveBg, t)!,
      navActiveFg: Color.lerp(navActiveFg, other.navActiveFg, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}

abstract final class AppTheme {
  static ThemeData dark() => _build(AppColors.dark, Brightness.dark);

  static ThemeData light() => _build(AppColors.light, Brightness.light);

  static ThemeData _build(AppColors colors, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.accentCobalt,
      onPrimary: colors.onAccent,
      primaryContainer: colors.cardPeriwinkle,
      onPrimaryContainer: colors.textPrimary,
      secondary: colors.accentTeal,
      onSecondary: colors.onAccent,
      secondaryContainer: colors.cardSage,
      onSecondaryContainer: colors.textPrimary,
      tertiary: colors.accentAmber,
      onTertiary: colors.onAccent,
      tertiaryContainer: colors.cardButter,
      onTertiaryContainer: colors.textPrimary,
      error: colors.accentCoral,
      onError: colors.onAccent,
      surface: colors.bgSurface,
      onSurface: colors.textPrimary,
      onSurfaceVariant: colors.textSecondary,
      surfaceContainerHighest: colors.bgSurfaceAlt,
      outline: colors.borderStrong,
      outlineVariant: colors.borderSubtle,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: colors.bgCanvas,
      canvasColor: colors.bgCanvas,
      colorScheme: colorScheme,
      splashColor: colors.accentCobalt.withValues(alpha: 0.12),
      highlightColor: colors.accentCobalt.withValues(alpha: 0.06),
      dividerColor: colors.borderSubtle,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.bgCanvas,
        foregroundColor: colors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.bgSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: BorderSide(color: colors.borderStrong, width: 1.5),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.bgSurface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: colors.borderStrong,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.hero),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.bgSurfaceAlt,
        contentTextStyle: TextStyle(color: colors.textPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.tile),
          side: BorderSide(color: colors.borderStrong, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.accentCobalt,
          foregroundColor: colors.onAccent,
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.pill),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.textPrimary,
          side: BorderSide(color: colors.borderStrong, width: 1.5),
          minimumSize: const Size(0, 46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.pill),
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.onAccent
              : colors.textSecondary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.accentCobalt
              : colors.bgSurfaceAlt,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.transparent
              : colors.borderStrong,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.bgSurfaceAlt,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.tile),
          borderSide: BorderSide(color: colors.borderSubtle, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.tile),
          borderSide: BorderSide(color: colors.borderSubtle, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.tile),
          borderSide: BorderSide(color: colors.accentCobalt, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.tile),
          borderSide: BorderSide(color: colors.accentCoral, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.tile),
          borderSide: BorderSide(color: colors.accentCoral, width: 1.5),
        ),
      ),
      extensions: [colors],
    );

    return base.copyWith(
      textTheme: base.textTheme
          .apply(fontFamilyFallback: const ['NotoSansTamil'])
          .copyWith(
            headlineMedium: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w400,
              letterSpacing: -0.5,
              color: colors.textPrimary,
              height: 1.24,
              fontFamilyFallback: const ['NotoSansTamil'],
            ),
            headlineSmall: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.25,
              color: colors.textPrimary,
              height: 1.25,
              fontFamilyFallback: const ['NotoSansTamil'],
            ),
            titleLarge: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
              fontFamilyFallback: const ['NotoSansTamil'],
            ),
            titleMedium: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
              fontFamilyFallback: const ['NotoSansTamil'],
            ),
            titleSmall: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
              height: 1.35,
              fontFamilyFallback: const ['NotoSansTamil'],
            ),
            bodyLarge: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: colors.textPrimary,
              height: 1.45,
              fontFamilyFallback: const ['NotoSansTamil'],
            ),
            bodyMedium: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
              height: 1.45,
              fontFamilyFallback: const ['NotoSansTamil'],
            ),
            bodySmall: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
              height: 1.4,
              fontFamilyFallback: const ['NotoSansTamil'],
            ),
            labelLarge: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
              height: 1.25,
              fontFamilyFallback: const ['NotoSansTamil'],
            ),
            labelSmall: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
              color: colors.textSecondary,
              height: 1.25,
              fontFamilyFallback: const ['NotoSansTamil'],
            ),
          ),
    );
  }
}
