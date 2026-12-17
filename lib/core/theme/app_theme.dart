import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks the active Material 3 theme mode (defaults to dark "Study" mood).
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.dark);

abstract final class AppRadii {
  static const double card = 24.0;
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
    required this.accentLavender,
    required this.accentSky,
    required this.accentBlush,
    required this.accentMint,
    required this.borderSubtle,
  });

  final Color bgCanvas;
  final Color bgSurface;
  final Color bgSurfaceAlt;
  final Color textPrimary;
  final Color textSecondary;
  final Color accentLavender;
  final Color accentSky;
  final Color accentBlush;
  final Color accentMint;
  final Color borderSubtle;

  static const dark = AppColors(
    bgCanvas: Color(0xFF12100E),
    bgSurface: Color(0xFF1C1917),
    bgSurfaceAlt: Color(0xFF25211E),
    textPrimary: Color(0xFFF5EFEA),
    textSecondary: Color(0xFFA89F96),
    accentLavender: Color(0xFFC7B8EA),
    accentSky: Color(0xFF9EC5E8),
    accentBlush: Color(0xFFEBB4C0),
    accentMint: Color(0xFFA8D5BA),
    borderSubtle: Color(0xFF2E2925),
  );

  static const light = AppColors(
    bgCanvas: Color(0xFFF7F6FA),
    bgSurface: Color(0xFFFFFFFF),
    bgSurfaceAlt: Color(0xFFEFEBF7),
    textPrimary: Color(0xFF18161B),
    textSecondary: Color(0xFF6B6573),
    accentLavender: Color(0xFFD7C4F8),
    accentSky: Color(0xFF9ED2F6),
    accentBlush: Color(0xFFFBC4D0),
    accentMint: Color(0xFFB5E5C8),
    borderSubtle: Color(0xFFE4DFEC),
  );

  @override
  AppColors copyWith({
    Color? bgCanvas,
    Color? bgSurface,
    Color? bgSurfaceAlt,
    Color? textPrimary,
    Color? textSecondary,
    Color? accentLavender,
    Color? accentSky,
    Color? accentBlush,
    Color? accentMint,
    Color? borderSubtle,
  }) {
    return AppColors(
      bgCanvas: bgCanvas ?? this.bgCanvas,
      bgSurface: bgSurface ?? this.bgSurface,
      bgSurfaceAlt: bgSurfaceAlt ?? this.bgSurfaceAlt,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      accentLavender: accentLavender ?? this.accentLavender,
      accentSky: accentSky ?? this.accentSky,
      accentBlush: accentBlush ?? this.accentBlush,
      accentMint: accentMint ?? this.accentMint,
      borderSubtle: borderSubtle ?? this.borderSubtle,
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
      accentLavender: Color.lerp(accentLavender, other.accentLavender, t)!,
      accentSky: Color.lerp(accentSky, other.accentSky, t)!,
      accentBlush: Color.lerp(accentBlush, other.accentBlush, t)!,
      accentMint: Color.lerp(accentMint, other.accentMint, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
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
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: colors.bgCanvas,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.accentLavender,
        onPrimary: colors.bgCanvas,
        secondary: colors.accentSky,
        onSecondary: colors.bgCanvas,
        error: colors.accentBlush,
        onError: colors.bgCanvas,
        surface: colors.bgSurface,
        onSurface: colors.textPrimary,
      ),
      extensions: [colors],
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w300,
          letterSpacing: -0.5,
          color: colors.textPrimary,
          height: 1.2,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w500,
          color: colors.textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: colors.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: colors.textSecondary,
          height: 1.4,
        ),
      ),
    );
  }
}
