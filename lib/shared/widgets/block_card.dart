import 'package:flutter/material.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/shared/widgets/lumi_mascot.dart';

class BlockCard extends StatelessWidget {
  const BlockCard({
    super.key,
    required this.title,
    required this.accentColor,
    required this.doodleVariant,
    required this.onTap,
    this.chipLabel,
  });

  final String title;
  final Color accentColor;
  final int doodleVariant;
  final VoidCallback onTap;
  final String? chipLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark
        ? Color.alphaBlend(
            accentColor.withValues(alpha: 0.18),
            colors.bgSurface,
          )
        : accentColor.withValues(alpha: 0.85);
    final doodleColor = isDark
        ? accentColor.withValues(alpha: 0.55)
        : colors.textPrimary.withValues(alpha: 0.45);

    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Container(
          height: 168,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(
              color: isDark
                  ? accentColor.withValues(alpha: 0.28)
                  : colors.borderSubtle,
            ),
          ),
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
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(height: 1.22),
                  ),
                  const Spacer(),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: chipLabel != null
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.xs + 2,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? colors.bgCanvas.withValues(alpha: 0.55)
                                  : colors.bgSurface.withValues(alpha: 0.72),
                              borderRadius: BorderRadius.circular(
                                AppRadii.pill,
                              ),
                              border: Border.all(
                                color: isDark
                                    ? colors.borderSubtle
                                    : colors.textPrimary.withValues(
                                        alpha: 0.22,
                                      ),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.timer_outlined,
                                  size: 13,
                                  color: colors.textPrimary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  chipLabel!,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: colors.textPrimary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.north_east_rounded,
                              size: 17,
                              color: colors.bgCanvas,
                            ),
                          ),
                  ),
                ],
              ),
            ],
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
    final cardBg = isDark
        ? Color.alphaBlend(
            colors.accentLavender.withValues(alpha: 0.18),
            colors.bgSurface,
          )
        : colors.accentLavender.withValues(alpha: 0.85);
    final doodleColor = isDark
        ? colors.accentLavender.withValues(alpha: 0.6)
        : colors.textPrimary.withValues(alpha: 0.45);

    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Container(
          height: 136,
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(
              color: isDark
                  ? colors.accentLavender.withValues(alpha: 0.28)
                  : colors.borderSubtle,
            ),
          ),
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
                      style: Theme.of(context).textTheme.titleMedium,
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
                              fontWeight: FontWeight.w600,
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
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: colors.textPrimary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.north_east_rounded,
                          size: 17,
                          color: colors.bgCanvas,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
