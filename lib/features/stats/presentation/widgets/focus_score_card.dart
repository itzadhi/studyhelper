import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/core/l10n/app_strings.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/shared/widgets/glass_container.dart';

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

class FocusScoreCard extends StatelessWidget {
  const FocusScoreCard({super.key, required this.summary});

  final FocusScoreSummary summary;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final deltaMins = summary.sevenDayAvgMinutes == null
        ? null
        : summary.todayMinutes - summary.sevenDayAvgMinutes!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Semi-circle Focus Score gauge
        Semantics(
          label: '${l10n.focusScoreLabel}: ${summary.overallScore} / 100',
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Center(
              child: RepaintBoundary(
                child: SizedBox(
                  width: 210,
                  height: 122,
                  child: CustomPaint(
                    painter: _SemiGaugePainter(
                      progress: summary.overallScore / 100.0,
                      trackColor: colors.borderSubtle,
                      activeColor: colors.accentPeriwinkle,
                    ),
                    child: Align(
                      alignment: const Alignment(0, 0.45),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${summary.overallScore}',
                            style: TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.w800,
                              color: colors.textPrimary,
                              height: 1.0,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.focusScoreLabel,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        // 3 frosted-look pillar pills (intrinsic height for Tamil wrapping)
        Row(
          children: [
            Expanded(
              child: _FrostedPillarPill(
                icon: Icons.nights_stay_outlined,
                label: l10n.overnightPillar,
                score: summary.overnightScore,
                accent: colors.accentSky,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _FrostedPillarPill(
                icon: Icons.hourglass_bottom_rounded,
                label: l10n.focusPillar,
                score: summary.focusScore,
                accent: colors.accentLavender,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _FrostedPillarPill(
                icon: Icons.spa_outlined,
                label: l10n.detoxPillar,
                score: summary.detoxScore,
                accent: colors.accentMint,
                isDark: isDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        // Explainer + Screen Time & Distracting Apps comparison bars
        GlassContainer(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.focusScoreExplainerTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.focusScoreExplainerBody,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.textSecondary, height: 1.35),
              ),
              const SizedBox(height: AppSpacing.lg),
              _AvgComparisonRow(
                title: l10n.screenTimeLabel,
                valueLabel: _fmtMins(summary.todayMinutes),
                avgLabel: summary.sevenDayAvgMinutes == null
                    ? l10n.avgLabel
                    : '${l10n.avgLabel} ${_fmtMins(summary.sevenDayAvgMinutes!)}',
                ratio: summary.sevenDayAvgMinutes == null
                    ? 0.5
                    : (summary.todayMinutes /
                              math.max(1, summary.sevenDayAvgMinutes! * 2))
                          .clamp(0.08, 0.95),
                deltaLabel: deltaMins == null
                    ? l10n.buildingBaseline
                    : (deltaMins <= 0
                          ? '▼ ${_fmtMins(deltaMins.abs())}'
                          : '▲ ${_fmtMins(deltaMins)}'),
                deltaColor: deltaMins == null
                    ? colors.textSecondary
                    : (deltaMins <= 0 ? colors.accentMint : colors.accentBlush),
              ),
              const SizedBox(height: AppSpacing.md),
              _AvgComparisonRow(
                title: l10n.distractingAppsLabel,
                valueLabel: _fmtMins(summary.distractingMinutes),
                avgLabel: l10n.avgLabel,
                showAvgTick: false,
                ratio: summary.todayMinutes == 0
                    ? 0.08
                    : (summary.distractingMinutes /
                              math.max(1, summary.todayMinutes))
                          .clamp(0.08, 0.95),
                deltaLabel: summary.todayMinutes == 0
                    ? '0%'
                    : '${((summary.distractingMinutes / summary.todayMinutes) * 100).round()}%',
                deltaColor: summary.distractingMinutes <= 30
                    ? colors.accentMint
                    : colors.accentBlush,
              ),
            ],
          ),
        ),
      ],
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

class _FrostedPillarPill extends StatelessWidget {
  const _FrostedPillarPill({
    required this.icon,
    required this.label,
    required this.score,
    required this.accent,
    required this.isDark,
  });

  final IconData icon;
  final String label;
  final int score;
  final Color accent;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      label: '$label: $score',
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm + 2,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.pill),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.16)
                : colors.borderSubtle,
          ),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    Colors.white.withValues(alpha: 0.10),
                    colors.bgSurface.withValues(alpha: 0.92),
                  ]
                : [colors.bgSurface, colors.bgSurfaceAlt],
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 30,
              height: 30,
              child: CustomPaint(
                painter: _MiniRingPainter(
                  progress: score / 100.0,
                  trackColor: colors.borderSubtle,
                  activeColor: accent,
                ),
                child: Center(
                  child: Icon(icon, size: 15, color: colors.textPrimary),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                    ),
                  ),
                  Text(
                    '$score',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvgComparisonRow extends StatelessWidget {
  const _AvgComparisonRow({
    required this.title,
    required this.valueLabel,
    required this.avgLabel,
    required this.ratio,
    required this.deltaLabel,
    required this.deltaColor,
    this.showAvgTick = true,
  });

  final String title;
  final String valueLabel;
  final String avgLabel;
  final double ratio;
  final String deltaLabel;
  final Color deltaColor;
  final bool showAvgTick;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$title ',
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    TextSpan(
                      text: valueLabel,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
            Text(
              deltaLabel,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: deltaColor,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Stack(
          alignment: Alignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.pill),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 5,
                backgroundColor: colors.bgSurfaceAlt,
                valueColor: AlwaysStoppedAnimation<Color>(deltaColor),
              ),
            ),
            if (showAvgTick)
              Container(width: 2, height: 10, color: colors.textPrimary),
          ],
        ),
        if (showAvgTick) ...[
          const SizedBox(height: 2),
          Center(
            child: Text(
              avgLabel,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: colors.textSecondary, fontSize: 10),
            ),
          ),
        ],
      ],
    );
  }
}

class _SemiGaugePainter extends CustomPainter {
  const _SemiGaugePainter({
    required this.progress,
    required this.trackColor,
    required this.activeColor,
  });

  final double progress;
  final Color trackColor;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 12);
    final radius = size.width * 0.43;
    const stroke = 7.0;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, trackPaint);

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      rect,
      math.pi,
      math.pi * progress.clamp(0.0, 1.0),
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SemiGaugePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.activeColor != activeColor;
}

class _MiniRingPainter extends CustomPainter {
  const _MiniRingPainter({
    required this.progress,
    required this.trackColor,
    required this.activeColor,
  });

  final double progress;
  final Color trackColor;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final deflated = rect.deflate(2);
    canvas.drawArc(
      deflated,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    canvas.drawArc(
      deflated,
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.activeColor != activeColor;
}
