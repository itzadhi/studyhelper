import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';

/// Initial theme mode read synchronously before first frame (via main.dart).
final initialThemeModeProvider = Provider<ThemeMode>((ref) => ThemeMode.dark);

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
  static const double card = 28.0;
  static const double hero = 32.0;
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
    required this.cardLavender,
    required this.cardSky,
    required this.cardPink,
    required this.cardPeriwinkle,
    required this.accentLavender,
    required this.accentSky,
    required this.accentBlush,
    required this.accentPeriwinkle,
    required this.accentMint,
    required this.onAccent,
    required this.circleButtonBg,
    required this.circleButtonFg,
    required this.navBg,
    required this.navBorder,
    required this.navInactiveBg,
    required this.navInactiveFg,
    required this.navActiveBg,
  });

  final Color bgCanvas;
  final Color bgSurface;
  final Color bgSurfaceAlt;
  final Color textPrimary;
  final Color textSecondary;
  final Color borderSubtle;
  final Color borderStrong;

  // Card surfaces (flat pastel in Light, deep warm-tinted in Dark)
  final Color cardLavender;
  final Color cardSky;
  final Color cardPink;
  final Color cardPeriwinkle;

  // High-contrast accents (for text/icons/borders/buttons)
  final Color accentLavender;
  final Color accentSky;
  final Color accentBlush;
  final Color accentPeriwinkle;
  final Color accentMint;
  final Color onAccent;

  final Color circleButtonBg;
  final Color circleButtonFg;

  final Color navBg;
  final Color navBorder;
  final Color navInactiveBg;
  final Color navInactiveFg;
  final Color navActiveBg;

  /// Warm dark theme harmonized with dark_bg.jpg: #000000 canvas, #151210 surfaces, #A58EFF lavender, #3DD6F5 cyan.
  static const dark = AppColors(
    bgCanvas: Color(0xFF000000),
    bgSurface: Color(0xFF151210),
    bgSurfaceAlt: Color(0xFF201B18),
    textPrimary: Color(0xFFF3F3F7),
    textSecondary: Color(0xFFA4A6B3),
    borderSubtle: Color(0x26FFFFFF),
    borderStrong: Color(0x36FFFFFF),
    cardLavender: Color(0xFF1F1933),
    cardSky: Color(0xFF112330),
    cardPink: Color(0xFF2C171E),
    cardPeriwinkle: Color(0xFF181D36),
    accentLavender: Color(0xFFA58EFF),
    accentSky: Color(0xFF3DD6F5),
    accentBlush: Color(0xFFFF7A59),
    accentPeriwinkle: Color(0xFF9EA8F8),
    accentMint: Color(0xFF4BE3A3),
    onAccent: Color(0xFF000000),
    circleButtonBg: Color(0xFFF3F3F7),
    circleButtonFg: Color(0xFF000000),
    navBg: Color(0xFF151210),
    navBorder: Color(0x2EFFFFFF),
    navInactiveBg: Color(0xFF221D1A),
    navInactiveFg: Color(0xFFA4A6B3),
    navActiveBg: Color(0xFFA58EFF),
  );

  /// Cool-tinted pastel Light palette.
  static const light = AppColors(
    bgCanvas: Color(0xFFEFEFF4),
    bgSurface: Color(0xFFFFFFFF),
    bgSurfaceAlt: Color(0xFFE5E6F0),
    textPrimary: Color(0xFF1A1220),
    textSecondary: Color(0xFF4E495D),
    borderSubtle: Color(0xFFD8D9E6),
    borderStrong: Color(0xFFC8CADB),
    cardLavender: Color(0xFFD5B9F2),
    cardSky: Color(0xFF9ED1EA),
    cardPink: Color(0xFFFFC1D1),
    cardPeriwinkle: Color(0xFFBFC6F2),
    accentLavender: Color(0xFF5E3ED9),
    accentSky: Color(0xFF076A96),
    accentBlush: Color(0xFFB8325A),
    accentPeriwinkle: Color(0xFF5A65BA),
    accentMint: Color(0xFF237A4B),
    onAccent: Color(0xFFFFFFFF),
    circleButtonBg: Color(0xFF1A1220),
    circleButtonFg: Color(0xFFFFFFFF),
    navBg: Color(0xFF1A1220),
    navBorder: Color(0xFF2D2536),
    navInactiveBg: Color(0xFF2D2536),
    navInactiveFg: Color(0xFFEFEFF4),
    navActiveBg: Color(0xFF7A5AF8),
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
    Color? cardLavender,
    Color? cardSky,
    Color? cardPink,
    Color? cardPeriwinkle,
    Color? accentLavender,
    Color? accentSky,
    Color? accentBlush,
    Color? accentPeriwinkle,
    Color? accentMint,
    Color? onAccent,
    Color? circleButtonBg,
    Color? circleButtonFg,
    Color? navBg,
    Color? navBorder,
    Color? navInactiveBg,
    Color? navInactiveFg,
    Color? navActiveBg,
  }) {
    return AppColors(
      bgCanvas: bgCanvas ?? this.bgCanvas,
      bgSurface: bgSurface ?? this.bgSurface,
      bgSurfaceAlt: bgSurfaceAlt ?? this.bgSurfaceAlt,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderStrong: borderStrong ?? this.borderStrong,
      cardLavender: cardLavender ?? this.cardLavender,
      cardSky: cardSky ?? this.cardSky,
      cardPink: cardPink ?? this.cardPink,
      cardPeriwinkle: cardPeriwinkle ?? this.cardPeriwinkle,
      accentLavender: accentLavender ?? this.accentLavender,
      accentSky: accentSky ?? this.accentSky,
      accentBlush: accentBlush ?? this.accentBlush,
      accentPeriwinkle: accentPeriwinkle ?? this.accentPeriwinkle,
      accentMint: accentMint ?? this.accentMint,
      onAccent: onAccent ?? this.onAccent,
      circleButtonBg: circleButtonBg ?? this.circleButtonBg,
      circleButtonFg: circleButtonFg ?? this.circleButtonFg,
      navBg: navBg ?? this.navBg,
      navBorder: navBorder ?? this.navBorder,
      navInactiveBg: navInactiveBg ?? this.navInactiveBg,
      navInactiveFg: navInactiveFg ?? this.navInactiveFg,
      navActiveBg: navActiveBg ?? this.navActiveBg,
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
      cardLavender: Color.lerp(cardLavender, other.cardLavender, t)!,
      cardSky: Color.lerp(cardSky, other.cardSky, t)!,
      cardPink: Color.lerp(cardPink, other.cardPink, t)!,
      cardPeriwinkle: Color.lerp(cardPeriwinkle, other.cardPeriwinkle, t)!,
      accentLavender: Color.lerp(accentLavender, other.accentLavender, t)!,
      accentSky: Color.lerp(accentSky, other.accentSky, t)!,
      accentBlush: Color.lerp(accentBlush, other.accentBlush, t)!,
      accentPeriwinkle: Color.lerp(
        accentPeriwinkle,
        other.accentPeriwinkle,
        t,
      )!,
      accentMint: Color.lerp(accentMint, other.accentMint, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      circleButtonBg: Color.lerp(circleButtonBg, other.circleButtonBg, t)!,
      circleButtonFg: Color.lerp(circleButtonFg, other.circleButtonFg, t)!,
      navBg: Color.lerp(navBg, other.navBg, t)!,
      navBorder: Color.lerp(navBorder, other.navBorder, t)!,
      navInactiveBg: Color.lerp(navInactiveBg, other.navInactiveBg, t)!,
      navInactiveFg: Color.lerp(navInactiveFg, other.navInactiveFg, t)!,
      navActiveBg: Color.lerp(navActiveBg, other.navActiveBg, t)!,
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
      primary: colors.accentLavender,
      onPrimary: colors.onAccent,
      primaryContainer: colors.cardLavender,
      onPrimaryContainer: colors.textPrimary,
      secondary: colors.accentSky,
      onSecondary: colors.onAccent,
      secondaryContainer: colors.cardSky,
      onSecondaryContainer: colors.textPrimary,
      error: colors.accentBlush,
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
      scaffoldBackgroundColor: isDark ? Colors.transparent : colors.bgCanvas,
      colorScheme: colorScheme,
      splashColor: colors.accentLavender.withValues(alpha: 0.14),
      highlightColor: colors.accentLavender.withValues(alpha: 0.08),
      dividerColor: colors.borderSubtle,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? Colors.transparent : colors.bgCanvas,
        foregroundColor: colors.textPrimary,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.bgSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: BorderSide(color: colors.borderSubtle),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.bgSurface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: colors.borderSubtle,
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
          side: BorderSide(color: colors.borderSubtle),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.accentLavender,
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
          side: BorderSide(color: colors.borderSubtle),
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
              ? colors.accentLavender
              : colors.bgSurfaceAlt,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.transparent
              : colors.borderSubtle,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.bgSurfaceAlt,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.tile),
          borderSide: BorderSide(color: colors.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.tile),
          borderSide: BorderSide(color: colors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.tile),
          borderSide: BorderSide(color: colors.accentLavender, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.tile),
          borderSide: BorderSide(color: colors.accentBlush),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.tile),
          borderSide: BorderSide(color: colors.accentBlush, width: 1.5),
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
