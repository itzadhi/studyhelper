import 'package:flutter/material.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/shared/widgets/circle_arrow_button.dart';
import 'package:studyhelper/shared/widgets/lumi_mascot.dart';
import 'package:studyhelper/shared/widgets/timer_chip.dart';

class BlockCard extends StatelessWidget {
  const BlockCard({
    super.key,
    required this.title,
    required this.cardColor,
    required this.accentColor,
    required this.doodleVariant,
    required this.onTap,
    this.chipLabel,
  });

  final String title;
  final Color cardColor;
  final Color accentColor;
  final int doodleVariant;
  final VoidCallback onTap;
  final String? chipLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final doodleColor = isDark
        ? accentColor.withValues(alpha: 0.65)
        : colors.textPrimary.withValues(alpha: 0.48);

    return Material(
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(
          color: isDark
              ? accentColor.withValues(alpha: 0.22)
              : Colors.transparent,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 168,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Stack(
              children: [
                Positioned(
                  left: -4,
                  bottom: -6,
                  child: CalmDoodle(
                    size: 74,
                    strokeColor: doodleColor,
                    variant: doodleVariant,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: isDark ? accentColor : colors.textPrimary,
                        height: 1.22,
                      ),
                    ),
                    const Spacer(),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: chipLabel != null
                          ? TimerChip(label: chipLabel!)
                          : const CircleArrowButton(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class StreakCard extends StatelessWidget {
  const StreakCard({super.key, required this.streakCount, required this.onTap});

  final int streakCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final doodleColor = isDark
        ? colors.accentLavender.withValues(alpha: 0.68)
        : colors.textPrimary.withValues(alpha: 0.48);

    return Material(
      color: colors.cardLavender,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(
          color: isDark
              ? colors.accentLavender.withValues(alpha: 0.22)
              : Colors.transparent,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 136,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  bottom: -6,
                  child: CloudyDoodle(size: 72, strokeColor: doodleColor),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        'Overnight Block',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: isDark
                                  ? colors.accentLavender
                                  : colors.textPrimary,
                            ),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '$streakCount',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              'Night Streak',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: colors.textPrimary),
                            ),
                          ],
                        ),
                        const CircleArrowButton(),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
