import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyhelper/core/theme/app_theme.dart';

double _relativeLuminance(Color c) {
  double channel(int v) {
    final s = v / 255.0;
    return s <= 0.03928
        ? s / 12.92
        : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
  }

  final r = channel((c.r * 255).round());
  final g = channel((c.g * 255).round());
  final b = channel((c.b * 255).round());
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double _contrastRatio(Color fg, Color bg) {
  final l1 = _relativeLuminance(fg);
  final l2 = _relativeLuminance(bg);
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  test('Dark theme token pairs pass WCAG AA (4.5:1 body, 3:1 large)', () {
    const c = AppColors.dark;
    expect(
      _contrastRatio(c.textPrimary, c.bgCanvas),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrastRatio(c.textPrimary, c.bgSurface),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrastRatio(c.textPrimary, c.bgSurfaceAlt),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrastRatio(c.textSecondary, c.bgCanvas),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrastRatio(c.textSecondary, c.bgSurface),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrastRatio(c.onAccent, c.accentLavender),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrastRatio(c.circleButtonFg, c.circleButtonBg),
      greaterThanOrEqualTo(4.5),
    );

    // Tinted dark cards with light pastel text/icons
    expect(
      _contrastRatio(c.accentLavender, c.cardLavender),
      greaterThanOrEqualTo(3.0),
    );
    expect(
      _contrastRatio(c.accentBlush, c.cardPink),
      greaterThanOrEqualTo(3.0),
    );
    expect(
      _contrastRatio(c.accentPeriwinkle, c.cardPeriwinkle),
      greaterThanOrEqualTo(3.0),
    );
    expect(_contrastRatio(c.textPrimary, c.cardSky), greaterThanOrEqualTo(4.5));
  });

  test('Light theme token pairs pass WCAG AA (4.5:1 body, 3:1 large)', () {
    const c = AppColors.light;
    expect(
      _contrastRatio(c.textPrimary, c.bgCanvas),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrastRatio(c.textPrimary, c.bgSurface),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrastRatio(c.textSecondary, c.bgCanvas),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrastRatio(c.textSecondary, c.bgSurface),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrastRatio(c.textPrimary, c.cardLavender),
      greaterThanOrEqualTo(4.5),
    );
    expect(_contrastRatio(c.textPrimary, c.cardSky), greaterThanOrEqualTo(4.5));
    expect(
      _contrastRatio(c.textPrimary, c.cardPink),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrastRatio(c.textPrimary, c.cardPeriwinkle),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrastRatio(c.circleButtonFg, c.circleButtonBg),
      greaterThanOrEqualTo(4.5),
    );
  });
}
