import 'dart:async';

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

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FocusScoreCard(
                        summary: FocusScoreSummary.compute(
                          snapshot: snapshot,
                          overnight: ref
                              .watch(overnightConfigProvider)
                              .valueOrNull,
                          focus: ref.watch(focusSessionProvider).valueOrNull,
                          antiDoom: ref
                              .watch(antiDoomConfigProvider)
                              .valueOrNull,
                        ),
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
                          final isDark =
                              Theme.of(context).brightness == Brightness.dark;
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.lg,
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              decoration: BoxDecoration(
                                color: colors.bgSurface.withValues(
                                  alpha: isDark ? 0.68 : 1.0,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppRadii.card,
                                ),
                                border: Border.all(color: colors.borderSubtle),
                              ),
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
                                                  color: colors.accentLavender,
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
                  style: TextStyle(color: colors.accentBlush),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GrantUsageAccessCard extends StatelessWidget {
  const _GrantUsageAccessCard({required this.colors, required this.onGrant});

  final AppColors colors;
  final VoidCallback onGrant;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: colors.bgSurface.withValues(alpha: isDark ? 0.68 : 1.0),
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Column(
        children: [
          Icon(Icons.bar_chart_rounded, size: 42, color: colors.accentSky),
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
              backgroundColor: colors.accentLavender,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final maxMinutes = points
        .map((p) => p.totalMinutes)
        .fold<int>(60, (a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: colors.bgSurface.withValues(alpha: isDark ? 0.68 : 1.0),
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: colors.borderSubtle),
      ),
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
                              ? colors.accentLavender
                              : colors.accentLavender.withValues(alpha: 0.42),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final start = DateTime.fromMillisecondsSinceEpoch(session.startMillis);
    final end = DateTime.fromMillisecondsSinceEpoch(session.endMillis);
    final durationSec = ((session.endMillis - session.startMillis) ~/ 1000)
        .clamp(1, 86400);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: colors.bgSurface.withValues(alpha: isDark ? 0.68 : 1.0),
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(
          color: session.isMonitored
              ? colors.accentLavender.withValues(alpha: 0.55)
              : colors.borderSubtle,
        ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: colors.bgSurface.withValues(alpha: isDark ? 0.68 : 1.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(
          color: app.isMonitored
              ? colors.accentLavender.withValues(alpha: 0.55)
              : colors.borderSubtle,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(
          '/app-restrictions/${Uri.encodeComponent(app.packageName)}',
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              AppIconBadge(
                iconBytes: app.iconBytes,
                size: 38,
                label: app.appName,
              ),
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
                          color: colors.accentPeriwinkle,
                        ),
                      ),
                  ],
                ),
              ),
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
        ),
      ),
    );
  }
}
