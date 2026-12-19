import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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

void _expectPalettePassesWcagAa(String modeName, AppColors c) {
  final surfaces = <String, Color>{
    'bgCanvas': c.bgCanvas,
    'bgSurface': c.bgSurface,
    'bgSurfaceAlt': c.bgSurfaceAlt,
  };
  for (final entry in surfaces.entries) {
    expect(
      _contrastRatio(c.textPrimary, entry.value),
      greaterThanOrEqualTo(4.5),
      reason: '$modeName textPrimary vs ${entry.key}',
    );
    expect(
      _contrastRatio(c.textSecondary, entry.value),
      greaterThanOrEqualTo(4.5),
      reason: '$modeName textSecondary vs ${entry.key}',
    );
  }

  final cards = <String, Color>{
    'cardButter': c.cardButter,
    'cardSage': c.cardSage,
    'cardSky': c.cardSky,
    'cardPeach': c.cardPeach,
    'cardPeriwinkle': c.cardPeriwinkle,
  };
  for (final entry in cards.entries) {
    expect(
      _contrastRatio(c.textPrimary, entry.value),
      greaterThanOrEqualTo(4.5),
      reason: '$modeName textPrimary vs ${entry.key}',
    );
    expect(
      _contrastRatio(c.textSecondary, entry.value),
      greaterThanOrEqualTo(4.5),
      reason: '$modeName textSecondary vs ${entry.key}',
    );
  }

  final accents = <String, Color>{
    'accentCobalt': c.accentCobalt,
    'accentTeal': c.accentTeal,
    'accentCoral': c.accentCoral,
    'accentAmber': c.accentAmber,
    'accentMint': c.accentMint,
  };
  for (final entry in accents.entries) {
    expect(
      _contrastRatio(c.onAccent, entry.value),
      greaterThanOrEqualTo(4.5),
      reason: '$modeName onAccent vs ${entry.key}',
    );
  }

  // PillNav contrast
  expect(
    _contrastRatio(c.navActiveBg, c.navBg),
    greaterThanOrEqualTo(3.0),
    reason: '$modeName navActiveBg vs navBg',
  );
  expect(
    _contrastRatio(c.navActiveFg, c.navActiveBg),
    greaterThanOrEqualTo(4.5),
    reason: '$modeName navActiveFg vs navActiveBg',
  );
  expect(
    _contrastRatio(c.navInactiveFg, c.navInactiveBg),
    greaterThanOrEqualTo(4.5),
    reason: '$modeName navInactiveFg vs navInactiveBg',
  );

  // Circle button contrast
  expect(
    _contrastRatio(c.circleButtonFg, c.circleButtonBg),
    greaterThanOrEqualTo(4.5),
    reason: '$modeName circleButtonFg vs circleButtonBg',
  );
}

void main() {
  test('Dark theme token pairs pass WCAG AA (4.5:1 body, 3:1 UI)', () {
    _expectPalettePassesWcagAa('dark', AppColors.dark);
  });

  test('Light theme token pairs pass WCAG AA (4.5:1 body, 3:1 UI)', () {
    _expectPalettePassesWcagAa('light', AppColors.light);
  });

  test('StudyHelperApp has zero DecorationImage, dark_bg.jpg, mascot_dragon, or LumiMascot references', () {
    final libDir = Directory('lib');
    expect(libDir.existsSync(), isTrue);

    const bannedTokens = <String>[
      'DecorationImage',
      'dark_bg.jpg',
      'mascot_dragon',
      'LumiMascot',
    ];
    final lineComment = RegExp(r'^\s*//.*$', multiLine: true);
    final blockComment = RegExp(r'/\*[\s\S]*?\*/');

    final dartFiles = libDir
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

    for (final file in dartFiles) {
      final raw = file.readAsStringSync();
      final codeOnly = raw
          .replaceAll(blockComment, '')
          .replaceAll(lineComment, '');
      for (final token in bannedTokens) {
        expect(
          codeOnly.contains(token),
          isFalse,
          reason: '${file.path} still references $token',
        );
      }
    }
  });
}
