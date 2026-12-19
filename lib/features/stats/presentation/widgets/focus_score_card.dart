import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/core/l10n/app_strings.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/shared/widgets/doodle_card.dart';

class FocusScoreSummary {
  const FocusScoreSummary({
    required this.overallScore,
    required this.overnightScore,
    required this.focusScore,
    required this.detoxScore,
    required this.todayMinutes,
    required this.sevenDayAvgMinutes,
    required this.distractingMinutes,
  });

  final int overallScore;
  final int overnightScore;
  final int focusScore;
  final int detoxScore;
  final int todayMinutes;
  final int? sevenDayAvgMinutes;
  final int distractingMinutes;

  static FocusScoreSummary compute({
    required UsageStatsSnapshot snapshot,
    required OvernightConfig? overnight,
    required FocusSessionState? focus,
    required AntiDoomConfig? antiDoom,
  }) {
    if (!snapshot.hasUsageAccess) {
      return const FocusScoreSummary(
        overallScore: 0,
        overnightScore: 0,
        focusScore: 0,
        detoxScore: 0,
        todayMinutes: 0,
        sevenDayAvgMinutes: null,
        distractingMinutes: 0,
      );
    }

    final todayMins = (snapshot.todayTotalSeconds / 60).round();
    final monitoredSecs = snapshot.appUsages
        .where((a) => a.isMonitored)
        .fold<int>(0, (sum, a) => sum + a.totalSeconds);
    final distractingMins = (monitoredSecs / 60).round();

    // Detox restraint: penalize monitored usage gently on an asymptotic curve.
    final detox = (100.0 * math.exp(-distractingMins / 90.0)).round().clamp(
      10,
      100,
    );

    // Overnight boundary integrity: streak + enabled state.
    final streak = overnight?.nightStreak ?? 0;
    final overnightVal = (overnight?.enabled ?? false)
        ? (60 + math.min(40, streak * 8)).clamp(0, 100).toInt()
        : 50;

    // Focus commitment: active focus session or enabled anti-doom rules.
    var focusVal = 55;
    if (focus?.active ?? false) focusVal += 25;
    if (antiDoom?.enabled ?? false) focusVal += 20;
    focusVal = focusVal.clamp(0, 100);

    final overall = ((detox * 0.45) + (focusVal * 0.30) + (overnightVal * 0.25))
        .round()
        .clamp(0, 100);

    // Completed prior days for 7-day baseline (exclude today, last element).
    final priorDays = snapshot.weeklyPoints.length > 1
        ? snapshot.weeklyPoints
              .take(snapshot.weeklyPoints.length - 1)
              .map((p) => p.totalMinutes)
              .toList()
        : const <int>[];
    final avgMins = priorDays.isEmpty
        ? null
        : (priorDays.reduce((a, b) => a + b) / priorDays.length).round();

    return FocusScoreSummary(
      overallScore: overall,
      overnightScore: overnightVal,
      focusScore: focusVal,
      detoxScore: detox,
      todayMinutes: todayMins,
      sevenDayAvgMinutes: avgMins,
      distractingMinutes: distractingMins,
    );
  }
}

/// Opal-style Study Score card with a half-arc gradient gauge, delta marker,
/// connected sub-score pills (Overnight, Focus, Detox), and a 3-column summary.
class FocusScoreCard extends StatelessWidget {
  const FocusScoreCard({
    super.key,
    required this.summary,
    this.culpritIcons,
    this.culpritCount,
    this.scoreDelta,
  });

  final FocusScoreSummary summary;
  final List<Uint8List?>? culpritIcons;
  final int? culpritCount;
  final int? scoreDelta;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final deltaMins = summary.sevenDayAvgMinutes == null
        ? null
        : summary.todayMinutes - summary.sevenDayAvgMinutes!;

    final isPositiveTrend = scoreDelta != null
        ? scoreDelta! >= 0
        : (deltaMins == null ? summary.overallScore >= 60 : deltaMins <= 0);
    final trendLabel = scoreDelta != null
        ? '${scoreDelta! >= 0 ? '▲' : '▼'} ${scoreDelta!.abs()}'
        : (deltaMins == null
              ? (summary.overallScore >= 60 ? '▲' : '—')
              : (deltaMins <= 0
                    ? '▲ ${_fmtMins(deltaMins.abs())}'
                    : '▼ ${_fmtMins(deltaMins)}'));
    final trendColor = deltaMins == null && scoreDelta == null
        ? colors.textSecondary
        : (isPositiveTrend ? colors.accentMint : colors.accentCoral);

    return DoodleCard(
      borderRadius: AppRadii.hero,
      glowColor: colors.accentCobalt,
      glowAlignment: const Alignment(0, -0.85),
      glowRadius: 1.15,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Half-arc gradient gauge (0–100) with delta indicator
          Semantics(
            label: '${l10n.focusScoreLabel}: ${summary.overallScore} / 100',
            child: Center(
              child: RepaintBoundary(
                child: SizedBox(
                  width: 232,
                  height: 132,
                  child: CustomPaint(
                    painter: _OpalArcGaugePainter(
                      progress: summary.overallScore / 100.0,
                      trackColor: colors.borderSubtle,
                      gradientColors: [
                        colors.accentCoral,
                        colors.accentAmber,
                        colors.accentCobalt,
                        colors.accentMint,
                      ],
                      knobHaloColor: colors.bgSurface,
                    ),
                    child: Align(
                      alignment: const Alignment(0, 0.56),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: trendColor.withValues(
                                alpha: isDark ? 0.16 : 0.12,
                              ),
                              borderRadius: BorderRadius.circular(
                                AppRadii.pill,
                              ),
                            ),
                            child: Text(
                              trendLabel,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: trendColor,
                                height: 1.2,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${summary.overallScore}',
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1.5,
                              color: colors.textPrimary,
                              height: 1.0,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.focusScoreLabel,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: colors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Subtle connector lines from gauge base down to the 3 pillar pills
          SizedBox(
            height: 18,
            child: CustomPaint(
              painter: _PillarConnectorPainter(color: colors.borderStrong),
            ),
          ),
          // 3 pill sub-score badges
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _SubScorePill(
                    icon: Icons.nights_stay_rounded,
                    label: l10n.overnightPillar,
                    score: summary.overnightScore,
                    accent: colors.accentTeal,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _SubScorePill(
                    icon: Icons.hourglass_bottom_rounded,
                    label: l10n.focusPillar,
                    score: summary.focusScore,
                    accent: colors.accentCobalt,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _SubScorePill(
                    icon: Icons.spa_rounded,
                    label: l10n.detoxPillar,
                    score: summary.detoxScore,
                    accent: colors.accentMint,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Divider(color: colors.borderSubtle, height: 1, thickness: 1),
          const SizedBox(height: AppSpacing.lg),
          // 3-column at-a-glance row (Score, Focus Time, Culprits)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _MetricColumn(
                  title: 'Score',
                  value: '${summary.overallScore}',
                  subtitle: summary.sevenDayAvgMinutes == null
                      ? l10n.buildingBaseline
                      : (isPositiveTrend ? '▲ On track' : '▼ Slipping'),
                  valueColor: colors.textPrimary,
                  subtitleColor: trendColor,
                ),
              ),
              Container(
                width: 1,
                height: 46,
                color: colors.borderSubtle,
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              ),
              Expanded(
                child: _MetricColumn(
                  title: 'Focus Time',
                  value: _fmtMins(summary.todayMinutes),
                  subtitle: summary.sevenDayAvgMinutes == null
                      ? l10n.todayLabel
                      : '${l10n.avgLabel} ${_fmtMins(summary.sevenDayAvgMinutes!)}',
                  valueColor: colors.textPrimary,
                  subtitleColor: colors.textSecondary,
                ),
              ),
              Container(
                width: 1,
                height: 46,
                color: colors.borderSubtle,
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              ),
              Expanded(
                child: _CulpritsColumn(
                  title: 'Culprits',
                  icons: culpritIcons,
                  count: culpritCount,
                  subtitle: _fmtMins(summary.distractingMinutes),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _fmtMins(int mins) {
    final h = mins ~/ 60;
    final m = mins % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }
}

class _SubScorePill extends StatelessWidget {
  const _SubScorePill({
    required this.icon,
    required this.label,
    required this.score,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final int score;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Semantics(
      label: '$label: $score',
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: colors.bgSurfaceAlt,
          borderRadius: BorderRadius.circular(AppRadii.tile),
          border: Border.all(
            color: accent.withValues(alpha: isDark ? 0.35 : 0.28),
            width: 1.0,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 13, color: accent),
                const SizedBox(width: 4),
                Text(
                  '$score',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w600,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricColumn extends StatelessWidget {
  const _MetricColumn({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.valueColor,
    required this.subtitleColor,
  });

  final String title;
  final String value;
  final String subtitle;
  final Color valueColor;
  final Color subtitleColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: colors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: valueColor,
            letterSpacing: -0.3,
            height: 1.1,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: subtitleColor,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _CulpritsColumn extends StatelessWidget {
  const _CulpritsColumn({
    required this.title,
    required this.icons,
    required this.count,
    required this.subtitle,
  });

  final String title;
  final List<Uint8List?>? icons;
  final int? count;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasBytes = icons != null && icons!.isNotEmpty;
    final shownCount = hasBytes ? math.min(3, icons!.length) : 3;
    final fallbackIcons = [
      (icon: Icons.play_arrow_rounded, color: colors.accentCoral),
      (icon: Icons.forum_rounded, color: colors.accentCobalt),
      (icon: Icons.public_rounded, color: colors.accentAmber),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: colors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: shownCount * 15.0 + 9.0,
          height: 22,
          child: Stack(
            children: [
              for (var i = 0; i < shownCount; i++)
                Positioned(
                  left: i * 15.0,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: hasBytes
                          ? colors.bgSurfaceAlt
                          : fallbackIcons[i].color.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.bgSurface, width: 1.5),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child:
                        hasBytes && icons![i] != null && icons![i]!.isNotEmpty
                        ? Image.memory(
                            icons![i]!,
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                          )
                        : Icon(
                            fallbackIcons[i % fallbackIcons.length].icon,
                            size: 12,
                            color:
                                fallbackIcons[i % fallbackIcons.length].color,
                          ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          count != null && count! > 0 ? '$count · $subtitle' : subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: colors.textSecondary,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _OpalArcGaugePainter extends CustomPainter {
  const _OpalArcGaugePainter({
    required this.progress,
    required this.trackColor,
    required this.gradientColors,
    required this.knobHaloColor,
  });

  final double progress;
  final Color trackColor;
  final List<Color> gradientColors;
  final Color knobHaloColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 14);
    final radius = size.width * 0.43;
    const stroke = 11.0;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final clamped = progress.clamp(0.0, 1.0);

    // Subtle recessed track arc
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, trackPaint);

    // Delicate tick dots inside the arc
    final tickPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.fill;
    for (var i = 0; i <= 10; i++) {
      final angle = math.pi + (math.pi * i / 10);
      final pt = Offset(
        center.dx + (radius - 14) * math.cos(angle),
        center.dy + (radius - 14) * math.sin(angle),
      );
      canvas.drawCircle(pt, i % 5 == 0 ? 1.8 : 1.0, tickPaint);
    }

    if (clamped > 0.005) {
      final activePaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: gradientColors,
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, math.pi, math.pi * clamped, false, activePaint);
    }

    // Indicator knob along the arc edge
    final knobAngle = math.pi + math.pi * clamped;
    final knobCenter = Offset(
      center.dx + radius * math.cos(knobAngle),
      center.dy + radius * math.sin(knobAngle),
    );
    final knobColor = _sampleGradient(gradientColors, clamped);
    canvas.drawCircle(knobCenter, 7.5, Paint()..color = knobHaloColor);
    canvas.drawCircle(knobCenter, 4.5, Paint()..color = knobColor);
  }

  static Color _sampleGradient(List<Color> colors, double t) {
    if (colors.isEmpty) return const Color(0xFF7B9BFF);
    if (colors.length == 1 || t <= 0) return colors.first;
    if (t >= 1) return colors.last;
    final scaled = t * (colors.length - 1);
    final idx = scaled.floor();
    final frac = scaled - idx;
    return Color.lerp(colors[idx], colors[idx + 1], frac)!;
  }

  @override
  bool shouldRepaint(covariant _OpalArcGaugePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.knobHaloColor != knobHaloColor;
}

class _PillarConnectorPainter extends CustomPainter {
  const _PillarConnectorPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    final midX = size.width / 2;
    final colLeft = size.width / 6;
    final colRight = size.width * 5 / 6;
    final midY = size.height * 0.42;

    // Horizontal bus bar splitting down to each of the 3 pill badges
    canvas.drawLine(Offset(midX, 0), Offset(midX, size.height), paint);
    final path = Path()
      ..moveTo(colLeft, size.height)
      ..lineTo(colLeft, midY + 4)
      ..quadraticBezierTo(colLeft, midY, colLeft + 6, midY)
      ..lineTo(colRight - 6, midY)
      ..quadraticBezierTo(colRight, midY, colRight, midY + 4)
      ..lineTo(colRight, size.height);
    canvas.drawPath(path, paint);

    // Subtle anchor dots where connectors meet the pills
    final dotPaint = Paint()..color = color.withValues(alpha: 0.65);
    canvas.drawCircle(Offset(colLeft, size.height - 1.5), 1.6, dotPaint);
    canvas.drawCircle(Offset(midX, size.height - 1.5), 1.6, dotPaint);
    canvas.drawCircle(Offset(colRight, size.height - 1.5), 1.6, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _PillarConnectorPainter oldDelegate) =>
      oldDelegate.color != color;
}
