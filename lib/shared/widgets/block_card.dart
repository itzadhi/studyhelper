import 'package:flutter/material.dart';
import 'package:studyhelper/core/theme/app_theme.dart';

class BlockCard extends StatelessWidget {
  const BlockCard({
    super.key,
    required this.title,
    required this.accentColor,
    required this.icon,
    required this.onTap,
    this.chipLabel,
  });

  final String title;
  final Color accentColor;
  final IconData icon;
  final VoidCallback onTap;
  final String? chipLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark
        ? Color.alphaBlend(
            accentColor.withValues(alpha: 0.16),
            colors.bgSurface,
          )
        : accentColor.withValues(alpha: 0.78);

    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Container(
          height: 164,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(
              color: isDark
                  ? accentColor.withValues(alpha: 0.28)
                  : colors.borderSubtle,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(height: 1.25),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Icon(
                    icon,
                    size: 40,
                    color: isDark
                        ? accentColor.withValues(alpha: 0.78)
                        : Color.lerp(accentColor, colors.textPrimary, 0.55),
                  ),
                  if (chipLabel != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs + 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.bgCanvas.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        border: Border.all(color: colors.borderSubtle),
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
                  else
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: colors.textPrimary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.north_east_rounded,
                        size: 16,
                        color: colors.bgCanvas,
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
            colors.accentLavender.withValues(alpha: 0.16),
            colors.bgSurface,
          )
        : colors.accentLavender.withValues(alpha: 0.78);

    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(
              color: isDark
                  ? colors.accentLavender.withValues(alpha: 0.28)
                  : colors.borderSubtle,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Overnight Block',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Icon(
                      Icons.nights_stay_outlined,
                      size: 36,
                      color: isDark
                          ? colors.accentLavender.withValues(alpha: 0.82)
                          : Color.lerp(
                              colors.accentLavender,
                              colors.textPrimary,
                              0.55,
                            ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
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
                          fontFeatures: const [FontFeature.tabularFigures()],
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
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: colors.textPrimary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.north_east_rounded,
                      size: 16,
                      color: colors.bgCanvas,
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
