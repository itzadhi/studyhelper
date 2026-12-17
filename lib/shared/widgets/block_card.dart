import 'package:flutter/material.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/shared/widgets/circle_arrow_button.dart';
import 'package:studyhelper/shared/widgets/doodle_background.dart';
import 'package:studyhelper/shared/widgets/timer_chip.dart';

class BlockCard extends StatelessWidget {
  const BlockCard({
    super.key,
    required this.title,
    required this.cardColor,
    required this.accentColor,
    required this.doodleKind,
    required this.onTap,
    this.chipLabel,
  });

  final String title;
  final Color cardColor;
  final Color accentColor;
  final DoodleKind doodleKind;
  final VoidCallback onTap;
  final String? chipLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              // Layer 1: Cropped hand-drawn SVG doodle at bottom-left (~70% card height)
              DoodleBackground(
                kind: doodleKind,
                size: 118,
                left: -14,
                bottom: -14,
                opacity: isDark ? 0.40 : 0.42,
              ),
              // Layer 2: Title + action chip / button above the doodle
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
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
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              DoodleBackground(
                kind: DoodleKind.cloud,
                size: 102,
                left: -10,
                bottom: -16,
                opacity: isDark ? 0.40 : 0.42,
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Row(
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
