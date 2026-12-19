import 'dart:async';
import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/core/l10n/app_strings.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/cooldown/application/cooldown_controller.dart';
import 'package:studyhelper/features/focus_session/application/focus_session_controller.dart';
import 'package:studyhelper/features/internet_blocker/application/internet_blocker_controller.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';
import 'package:studyhelper/features/overnight/application/overnight_controller.dart';
import 'package:studyhelper/features/stats/application/usage_stats_controller.dart';
import 'package:studyhelper/features/stats/presentation/widgets/focus_score_card.dart';
import 'package:studyhelper/shared/widgets/app_icon_badge.dart';
import 'package:studyhelper/shared/widgets/chart_card.dart';
import 'package:studyhelper/shared/widgets/doodle_card.dart';
import 'package:studyhelper/shared/widgets/opal_milestone_gems.dart';

class StatsTab extends ConsumerStatefulWidget {
  const StatsTab({super.key, this.onOpenSettings});

  final VoidCallback? onOpenSettings;

  @override
  ConsumerState<StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends ConsumerState<StatsTab>
    with WidgetsBindingObserver {
  bool _showTimeline = true;
  Timer? _autoRefreshTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Refresh silently when Stats opens and every 15s while visible.
    Future.microtask(
      () => ref.read(usageStatsProvider.notifier).refreshSilently(),
    );
    _autoRefreshTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => ref.read(usageStatsProvider.notifier).refreshSilently(),
    );
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(usageStatsProvider.notifier).refreshSilently();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final statsAsync = ref.watch(usageStatsProvider);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            108 + MediaQuery.paddingOf(context).bottom,
          ),
          sliver: SliverList.list(
            children: [
              Text(
                context.l10n.navStats,
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontSize: 32, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.lg),
              statsAsync.when(
                data: (snapshot) {
                  if (!snapshot.hasUsageAccess) {
                    return _GrantUsageAccessCard(
                      colors: colors,
                      onGrant: () => ref
                          .read(permissionStatusProvider.notifier)
                          .request(PermissionType.usageAccess),
                    );
                  }

                  final overnight = ref
                      .watch(overnightConfigProvider)
                      .valueOrNull;
                  final focus = ref.watch(focusSessionProvider).valueOrNull;
                  final antiDoom = ref
                      .watch(antiDoomConfigProvider)
                      .valueOrNull;
                  final nightStreak = overnight?.nightStreak ?? 0;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FocusScoreCard(
                        summary: FocusScoreSummary.compute(
                          snapshot: snapshot,
                          overnight: overnight,
                          focus: focus,
                          antiDoom: antiDoom,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _TimeSavedCard(snapshot: snapshot, colors: colors),
                      const SizedBox(height: AppSpacing.lg),
                      _WeeklyFocusReportCard(
                        snapshot: snapshot,
                        overnight: overnight,
                        focus: focus,
                        antiDoom: antiDoom,
                        colors: colors,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _FocusMilestonesCard(
                        nightStreak: nightStreak,
                        colors: colors,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      ChartCard(
                        title: context.l10n.yourTimeDetoxed,
                        headlineValue: formatDurationSeconds(
                          snapshot.todayTotalSeconds,
                        ),
                        headlineSuffix: context.l10n.todayLabel,
                        hourlyMinutes: snapshot.todayHourlyMinutes,
                        onActionTap: () =>
                            ref.read(usageStatsProvider.notifier).refresh(),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (snapshot.weeklyPoints.isNotEmpty) ...[
                        _WeeklyBarCard(
                          points: snapshot.weeklyPoints,
                          colors: colors,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                      Consumer(
                        builder: (context, ref, _) {
                          final stats =
                              ref.watch(vpnAttemptStatsProvider).valueOrNull ??
                              const <VpnAttemptStat>[];
                          if (stats.isEmpty) return const SizedBox.shrink();
                          final totalAttempts = stats.fold<int>(
                            0,
                            (sum, s) => sum + s.attemptCount,
                          );
                          final totalMins =
                              (stats.fold<int>(
                                        0,
                                        (sum, s) => sum + s.blockedSeconds,
                                      ) /
                                      60)
                                  .round();
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.lg,
                            ),
                            child: DoodleCard(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.l10n.internetBlocked7Days,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    '$totalAttempts blocked attempts · ~${totalMins}m offline (counts only, zero destinations)',
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(color: colors.textSecondary),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  for (final item in stats.take(5))
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 2,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.packageName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                          ),
                                          Text(
                                            '${item.attemptCount} (${item.dayKey})',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: colors.accentCobalt,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      Text(
                        _showTimeline ? "Today's Timeline" : 'App Breakdown',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment<bool>(
                              value: true,
                              label: Text('Timeline'),
                            ),
                            ButtonSegment<bool>(
                              value: false,
                              label: Text('Apps'),
                            ),
                          ],
                          selected: {_showTimeline},
                          onSelectionChanged: (set) =>
                              setState(() => _showTimeline = set.first),
                          showSelectedIcon: false,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (_showTimeline) ...[
                        if (snapshot.todaySessions.isEmpty)
                          Text(
                            'No app sessions recorded yet today.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          )
                        else
                          for (final session in snapshot.todaySessions) ...[
                            _TimelineSessionTile(
                              session: session,
                              colors: colors,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                      ] else ...[
                        if (snapshot.appUsages.isEmpty)
                          Text(
                            'No foreground app usage recorded yet today.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          )
                        else
                          for (final app in snapshot.appUsages) ...[
                            _AppUsageTile(app: app, colors: colors),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                      ],
                    ],
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (err, _) => Text(
                  'Failed to load usage stats: $err',
                  style: TextStyle(color: colors.accentCoral),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimeSavedCard extends StatelessWidget {
  const _TimeSavedCard({required this.snapshot, required this.colors});

  final UsageStatsSnapshot snapshot;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final points = snapshot.weeklyPoints;
    final thisWeekMins = points.isNotEmpty
        ? points.fold<int>(0, (sum, p) => sum + p.totalMinutes)
        : (snapshot.todayTotalSeconds / 60).round();

    final priorDays = points.length > 1
        ? points.take(points.length - 1).map((p) => p.totalMinutes).toList()
        : const <int>[];
    final usualDailyAvg = priorDays.isEmpty
        ? null
        : priorDays.reduce((a, b) => a + b) / priorDays.length;
    final usualTotalMins = usualDailyAvg == null
        ? null
        : (usualDailyAvg * points.length).round();

    final deltaMins = usualTotalMins == null
        ? null
        : usualTotalMins - thisWeekMins;
    final savedTime = deltaMins != null && deltaMins >= 0;
    final ringAccent = deltaMins == null
        ? colors.accentCobalt
        : (savedTime ? colors.accentMint : colors.accentCoral);
    final ringProgress = (usualTotalMins == null || usualTotalMins <= 0)
        ? 0.0
        : (thisWeekMins / usualTotalMins).clamp(0.0, 1.0);
    final statusHeadline = deltaMins == null
        ? 'BUILDING BASELINE'
        : (deltaMins == 0
              ? 'ON PAR WITH USUAL'
              : (savedTime
                    ? '${_formatCompactMinutes(deltaMins)} LESS THAN USUAL'
                    : '${_formatCompactMinutes(deltaMins.abs())} MORE THAN USUAL'));

    return DoodleCard(
      borderRadius: AppRadii.hero,
      glowColor: ringAccent,
      glowAlignment: const Alignment(-0.7, -0.75),
      glowRadius: 1.25,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Row(
        children: [
          Semantics(
            label: usualTotalMins == null
                ? 'This week ${_formatCompactMinutes(thisWeekMins)}'
                : 'Time Saved ring. Usually ${_formatCompactMinutes(usualTotalMins)}, this week ${_formatCompactMinutes(thisWeekMins)}',
            child: SizedBox(
              width: 112,
              height: 112,
              child: CustomPaint(
                painter: _TimeSavedRingPainter(
                  progress: ringProgress,
                  trackColor: colors.borderSubtle,
                  accentColor: ringAccent,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(ringProgress * 100).round()}%',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        usualTotalMins == null ? 'tracked' : 'of usual',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.textSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Time Saved',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpacing.xs),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: ringAccent.withValues(alpha: isDark ? 0.16 : 0.12),
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Text(
                    statusHeadline,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                      color: ringAccent,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _ComparisonMetricRow(
                  label: 'Usually',
                  value: usualTotalMins == null
                      ? '—'
                      : _formatCompactMinutes(usualTotalMins),
                  color: colors.textSecondary,
                ),
                const SizedBox(height: AppSpacing.xs),
                _ComparisonMetricRow(
                  label: 'This week',
                  value: _formatCompactMinutes(thisWeekMins),
                  color: colors.textPrimary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparisonMetricRow extends StatelessWidget {
  const _ComparisonMetricRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: context.appColors.textSecondary),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _TimeSavedRingPainter extends CustomPainter {
  const _TimeSavedRingPainter({
    required this.progress,
    required this.trackColor,
    required this.accentColor,
  });

  final double progress;
  final Color trackColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - 12) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10,
    );

    final clamped = progress.clamp(0.0, 1.0);
    if (clamped > 0.005) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * clamped,
        false,
        Paint()
          ..color = accentColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TimeSavedRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.accentColor != accentColor;
}

class _WeeklyFocusReportCard extends StatelessWidget {
  const _WeeklyFocusReportCard({
    required this.snapshot,
    required this.overnight,
    required this.focus,
    required this.antiDoom,
    required this.colors,
  });

  final UsageStatsSnapshot snapshot;
  final OvernightConfig? overnight;
  final FocusSessionState? focus;
  final AntiDoomConfig? antiDoom;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final priorDays = snapshot.weeklyPoints.length > 1
        ? snapshot.weeklyPoints
              .take(snapshot.weeklyPoints.length - 1)
              .map((p) => p.totalMinutes)
              .toList()
        : const <int>[];
    final avgMins = priorDays.isEmpty
        ? null
        : (priorDays.reduce((a, b) => a + b) / priorDays.length).round();
    final activeRules = [
      overnight?.enabled ?? false,
      focus?.active ?? false,
      antiDoom?.enabled ?? false,
    ].where((enabled) => enabled).length;
    final streak = overnight?.nightStreak ?? 0;

    return DoodleCard(
      glowColor: OpalPalette.violet(isDark),
      glowAlignment: const Alignment(0.85, -0.85),
      glowRadius: 1.3,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.summarize_outlined,
                size: 18,
                color: OpalPalette.violet(isDark),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Weekly Focus Report',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '${snapshot.weeklyPoints.length}d window',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: colors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _ReportMetricTile(
                  label: 'Daily Avg',
                  value: avgMins == null ? '—' : _formatCompactMinutes(avgMins),
                  colors: colors,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _ReportMetricTile(
                  label: 'Active Rules',
                  value: '$activeRules / 3',
                  colors: colors,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _ReportMetricTile(
                  label: 'Streak',
                  value: '${streak}d',
                  colors: colors,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReportMetricTile extends StatelessWidget {
  const _ReportMetricTile({
    required this.label,
    required this.value,
    required this.colors,
  });

  final String label;
  final String value;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: colors.bgSurfaceAlt,
        borderRadius: BorderRadius.circular(AppRadii.tile),
        border: Border.all(color: colors.borderSubtle, width: 1.0),
      ),
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: colors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _FocusMilestonesCard extends StatelessWidget {
  const _FocusMilestonesCard({required this.nightStreak, required this.colors});

  final int nightStreak;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return DoodleCard(
      glowColor: colors.accentAmber,
      glowAlignment: const Alignment(0.8, -0.8),
      glowRadius: 1.25,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Focus Milestones',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '🔥 $nightStreak day streak',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          OpalMilestoneGems(
            currentStreakDays: nightStreak,
            onGemTap: (gem) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    gem.unlocked
                        ? '${gem.title} (${gem.label}) unlocked — keep your streak going!'
                        : '${gem.title} unlocks at a ${gem.label} overnight streak.',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

String _formatCompactMinutes(int mins) {
  final safe = mins < 0 ? 0 : mins;
  final h = safe ~/ 60;
  final m = safe % 60;
  if (h == 0) return '${m}m';
  if (m == 0) return '${h}h';
  return '${h}h ${m}m';
}

class _GrantUsageAccessCard extends StatelessWidget {
  const _GrantUsageAccessCard({required this.colors, required this.onGrant});

  final AppColors colors;
  final VoidCallback onGrant;

  @override
  Widget build(BuildContext context) {
    return DoodleCard(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        children: [
          Icon(Icons.bar_chart_rounded, size: 42, color: colors.accentTeal),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Usage Access Required',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Grant Usage Access so StudyHelper can read local UsageEvents and build your daily and weekly charts.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: onGrant,
            style: FilledButton.styleFrom(
              backgroundColor: colors.accentCobalt,
              foregroundColor: colors.onAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
            ),
            child: const Text('Grant Usage Access'),
          ),
        ],
      ),
    );
  }
}

class _WeeklyBarCard extends StatelessWidget {
  const _WeeklyBarCard({required this.points, required this.colors});

  final List<DailyUsagePoint> points;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final maxMinutes = points
        .map((p) => p.totalMinutes)
        .fold<int>(60, (a, b) => a > b ? a : b);

    return DoodleCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Last 7 Days', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 140,
            child: BarChart(
              BarChartData(
                maxY: (maxMinutes * 1.15).toDouble(),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => colors.bgSurfaceAlt,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final mins = rod.toY.round();
                      final h = mins ~/ 60;
                      final m = mins % 60;
                      final label = h > 0 ? '${h}h ${m}m' : '${m}m';
                      return BarTooltipItem(
                        '${points[groupIndex].dayLabel}: $label',
                        TextStyle(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      );
                    },
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      getTitlesWidget: (value, _) {
                        if (value != value.roundToDouble()) {
                          return const SizedBox.shrink();
                        }
                        final idx = value.toInt();
                        if (idx < 0 || idx >= points.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            points[idx].dayLabel,
                            style: TextStyle(
                              fontSize: 11,
                              color: colors.textSecondary,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: [
                  for (var i = 0; i < points.length; i++)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: points[i].totalMinutes.toDouble(),
                          color: i == points.length - 1
                              ? colors.accentCobalt
                              : colors.accentCobalt.withValues(alpha: 0.42),
                          width: 18,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(8),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineSessionTile extends StatelessWidget {
  const _TimelineSessionTile({required this.session, required this.colors});

  final UsageSession session;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final start = DateTime.fromMillisecondsSinceEpoch(session.startMillis);
    final end = DateTime.fromMillisecondsSinceEpoch(session.endMillis);
    final durationSec = ((session.endMillis - session.startMillis) ~/ 1000)
        .clamp(1, 86400);

    return DoodleCard(
      borderRadius: AppRadii.tile,
      borderColor: session.isMonitored
          ? colors.accentCobalt.withValues(alpha: 0.55)
          : colors.borderSubtle,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          AppIconBadge(
            iconBytes: session.iconBytes,
            size: 38,
            label: session.appName,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.appName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '${_formatTime(start)} – ${_formatTime(end)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 12,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            formatDurationSeconds(durationSec),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final hour12 = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final min = dt.minute.toString().padLeft(2, '0');
    final amPm = dt.hour < 12 ? 'AM' : 'PM';
    return '$hour12:$min $amPm';
  }
}

class _AppUsageTile extends StatelessWidget {
  const _AppUsageTile({required this.app, required this.colors});

  final AppUsageSummary app;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return DoodleCard(
      fillColor: colors.bgSurface,
      borderRadius: AppRadii.tile,
      borderColor: app.isMonitored
          ? colors.accentCobalt.withValues(alpha: 0.55)
          : colors.borderSubtle,
      onTap: () => context.push(
        '/app-restrictions/${Uri.encodeComponent(app.packageName)}',
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          AppIconBadge(iconBytes: app.iconBytes, size: 38, label: app.appName),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  app.appName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (app.isMonitored)
                  Text(
                    'Monitored',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: colors.accentAmber,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            formatDurationSeconds(app.totalSeconds),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
