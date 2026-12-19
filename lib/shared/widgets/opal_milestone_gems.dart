import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';

/// Milestone metadata for a single translucent faceted Focus Gem.
@immutable
class OpalMilestoneGem {
  const OpalMilestoneGem({
    required this.days,
    required this.label,
    required this.title,
    required this.unlocked,
    required this.color,
  });

  final int days;
  final String label;
  final String title;
  final bool unlocked;
  final Color color;
}

/// Horizontal row of translucent faceted Focus Gems (`1d`, `3d`, `7d`, `14d`,
/// `30d`) with subtle radial glow when unlocked and muted obsidian facets when
/// locked.
class OpalMilestoneGems extends StatelessWidget {
  const OpalMilestoneGems({
    super.key,
    required this.currentStreakDays,
    this.milestones,
    this.onGemTap,
  });

  final int currentStreakDays;
  final List<OpalMilestoneGem>? milestones;
  final ValueChanged<OpalMilestoneGem>? onGemTap;

  List<OpalMilestoneGem> _defaultMilestones(AppColors colors, bool isDark) {
    return [
      OpalMilestoneGem(
        days: 1,
        label: '1d',
        title: 'Spark',
        unlocked: currentStreakDays >= 1,
        color: colors.accentTeal,
      ),
      OpalMilestoneGem(
        days: 3,
        label: '3d',
        title: 'Ember',
        unlocked: currentStreakDays >= 3,
        color: colors.accentAmber,
      ),
      OpalMilestoneGem(
        days: 7,
        label: '7d',
        title: 'Prism',
        unlocked: currentStreakDays >= 7,
        color: colors.accentCobalt,
      ),
      OpalMilestoneGem(
        days: 14,
        label: '14d',
        title: 'Quartz',
        unlocked: currentStreakDays >= 14,
        color: OpalPalette.violet(isDark),
      ),
      OpalMilestoneGem(
        days: 30,
        label: '30d',
        title: 'Opal',
        unlocked: currentStreakDays >= 30,
        color: colors.accentMint,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = milestones ?? _defaultMilestones(colors, isDark);

    return LayoutBuilder(
      builder: (context, constraints) {
        const minTileWidth = 60.0;
        final fitsInline =
            constraints.maxWidth >=
            items.length * minTileWidth + (items.length - 1) * 6;

        final tiles = [
          for (var i = 0; i < items.length; i++)
            _GemTile(
              gem: items[i],
              tierIndex: i,
              colors: colors,
              isDark: isDark,
              onTap: onGemTap == null
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      onGemTap!(items[i]);
                    },
            ),
        ];

        if (fitsInline) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [for (final tile in tiles) Expanded(child: tile)],
          );
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.sm),
                SizedBox(width: 66, child: tiles[i]),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _GemTile extends StatelessWidget {
  const _GemTile({
    required this.gem,
    required this.tierIndex,
    required this.colors,
    required this.isDark,
    this.onTap,
  });

  final OpalMilestoneGem gem;
  final int tierIndex;
  final AppColors colors;
  final bool isDark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final stateText = gem.unlocked ? 'unlocked' : 'locked';

    return Semantics(
      label: '${gem.title} ${gem.label} milestone, $stateText',
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.tile),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 48,
                height: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (gem.unlocked)
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              gem.color.withValues(alpha: isDark ? 0.34 : 0.24),
                              gem.color.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    CustomPaint(
                      size: const Size(38, 38),
                      painter: _FacetedGemPainter(
                        color: gem.unlocked ? gem.color : colors.borderStrong,
                        unlocked: gem.unlocked,
                        isDark: isDark,
                        sides: switch (tierIndex % 5) {
                          0 => 4, // Diamond
                          1 => 6, // Hex prism
                          2 => 8, // Emerald octagon
                          3 => 5, // Pentagon crystal
                          _ => 10, // Crown opal
                        },
                      ),
                    ),
                    if (!gem.unlocked)
                      Icon(
                        Icons.lock_rounded,
                        size: 12,
                        color: colors.textSecondary.withValues(alpha: 0.72),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                gem.label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: gem.unlocked ? FontWeight.w800 : FontWeight.w600,
                  color: gem.unlocked
                      ? colors.textPrimary
                      : colors.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                gem.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  color: gem.unlocked
                      ? gem.color
                      : colors.textSecondary.withValues(alpha: 0.7),
                  fontWeight: gem.unlocked ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FacetedGemPainter extends CustomPainter {
  const _FacetedGemPainter({
    required this.color,
    required this.unlocked,
    required this.isDark,
    required this.sides,
  });

  final Color color;
  final bool unlocked;
  final bool isDark;
  final int sides;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width * 0.45;
    final innerR = outerR * 0.56;
    const startAngle = -math.pi / 2;

    List<Offset> polygon(double radius, double rotation) {
      return List.generate(sides, (i) {
        final angle = startAngle + rotation + (2 * math.pi * i / sides);
        return Offset(
          center.dx + radius * math.cos(angle),
          center.dy + radius * math.sin(angle),
        );
      });
    }

    final outer = polygon(outerR, 0);
    final inner = polygon(innerR, math.pi / sides * 0.0);

    // Base mineral facets alternating light / dark for crisp crystal refraction
    for (var i = 0; i < sides; i++) {
      final next = (i + 1) % sides;
      final facet = Path()
        ..moveTo(outer[i].dx, outer[i].dy)
        ..lineTo(outer[next].dx, outer[next].dy)
        ..lineTo(inner[next].dx, inner[next].dy)
        ..lineTo(inner[i].dx, inner[i].dy)
        ..close();

      final shade = i / sides;
      final lightnessShift = shade < 0.35
          ? 0.28
          : (shade < 0.65 ? -0.05 : -0.22);
      final facetColor = unlocked
          ? _shiftLuminance(color, lightnessShift).withValues(alpha: 0.78)
          : color.withValues(alpha: isDark ? 0.22 + (i % 2) * 0.08 : 0.14);

      canvas.drawPath(facet, Paint()..color = facetColor);
      canvas.drawPath(
        facet,
        Paint()
          ..color = (unlocked ? Colors.white : color).withValues(
            alpha: unlocked ? 0.36 : 0.22,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.75,
      );
    }

    // Center table facet with specular gradient
    final table = Path()..addPolygon(inner, true);
    canvas.drawPath(
      table,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: unlocked
              ? [
                  Colors.white.withValues(alpha: 0.62),
                  color.withValues(alpha: 0.72),
                  _shiftLuminance(color, -0.22).withValues(alpha: 0.85),
                ]
              : [
                  color.withValues(alpha: isDark ? 0.26 : 0.16),
                  color.withValues(alpha: isDark ? 0.12 : 0.08),
                ],
        ).createShader(Rect.fromCircle(center: center, radius: innerR)),
    );

    // Outer mineral rim
    final outline = Path()..addPolygon(outer, true);
    canvas.drawPath(
      outline,
      Paint()
        ..color = unlocked
            ? Colors.white.withValues(alpha: 0.55)
            : color.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );
  }

  static Color _shiftLuminance(Color c, double delta) {
    final hsl = HSLColor.fromColor(c);
    return hsl
        .withLightness((hsl.lightness + delta).clamp(0.08, 0.92))
        .toColor();
  }

  @override
  bool shouldRepaint(covariant _FacetedGemPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.unlocked != unlocked ||
      oldDelegate.isDark != isDark ||
      oldDelegate.sides != sides;
}
