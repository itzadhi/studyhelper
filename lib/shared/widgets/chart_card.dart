import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:studyhelper/core/theme/app_theme.dart';

class ChartCard extends StatelessWidget {
  const ChartCard({
    super.key,
    required this.title,
    required this.headlineValue,
    required this.headlineSuffix,
    required this.hourlyMinutes,
    this.onActionTap,
  });

  final String title;
  final String headlineValue;
  final String headlineSuffix;
  final List<int> hourlyMinutes;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final spots = <FlSpot>[
      for (var i = 0; i < hourlyMinutes.length; i++)
        FlSpot(i.toDouble(), (hourlyMinutes[i] / 60.0).clamp(0.0, 4.0)),
    ];
    if (spots.isEmpty) {
      spots.addAll(const [FlSpot(0, 0), FlSpot(23, 0)]);
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: colors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          headlineValue,
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          headlineSuffix,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (onActionTap != null)
                Material(
                  color: colors.textPrimary,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: onActionTap,
                    customBorder: const CircleBorder(),
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: Icon(
                        Icons.refresh_rounded,
                        size: 18,
                        color: colors.bgCanvas,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 150,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: (spots.length - 1).toDouble().clamp(1, 23),
                minY: 0,
                maxY: 4,
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => colors.bgSurfaceAlt,
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final hour24 = spot.x.toInt();
                        final hour12 = hour24 == 0
                            ? 12
                            : (hour24 > 12 ? hour24 - 12 : hour24);
                        final amPm = hour24 < 12 ? 'AM' : 'PM';
                        final mins = (spot.y * 60).round();
                        final h = mins ~/ 60;
                        final m = mins % 60;
                        final label = h > 0 ? '${h}h ${m}m' : '${m}m';
                        return LineTooltipItem(
                          '$hour12:00 $amPm • $label',
                          TextStyle(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 2,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: colors.borderSubtle,
                    strokeWidth: 1,
                    dashArray: [4, 4],
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: 2,
                      getTitlesWidget: (value, _) {
                        return Text(
                          '${value.toInt()}h',
                          style: TextStyle(
                            fontSize: 11,
                            color: colors.textSecondary,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    preventCurveOverShooting: true,
                    color: colors.accentSky,
                    barWidth: 2.5,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          colors.accentSky.withValues(alpha: 0.45),
                          colors.accentSky.withValues(alpha: 0.04),
                        ],
                      ),
                    ),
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
