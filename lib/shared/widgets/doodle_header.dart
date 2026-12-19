import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/shared/widgets/pip_doodle.dart';

/// Top sketchbook hero header with right-anchored Pip companion, mixed-weight
/// geometric heading, optional status chip, and optional interactive GoalBar.
/// Uses solid paper/chalk surfaces only (zero background images or blur).
class DoodleHeader extends StatelessWidget {
  const DoodleHeader({
    super.key,
    required this.eyebrow,
    required this.titleRegular,
    required this.titleBold,
    this.pose = PipPose.waving,
    this.goalBar,
    this.trailingChip,
    this.bottomMargin = AppSpacing.sm,
  });

  final String eyebrow;
  final String titleRegular;
  final String titleBold;
  final PipPose pose;
  final Widget? goalBar;
  final Widget? trailingChip;
  final double bottomMargin;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final topInset = MediaQuery.paddingOf(context).top;
    final pipSize = goalBar != null ? 124.0 : 108.0;

    return Container(
      margin: EdgeInsets.only(bottom: bottomMargin),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colors.bgSurface, colors.bgCanvas],
          stops: const [0.78, 1.0],
        ),
        border: Border(
          bottom: BorderSide(color: colors.borderSubtle, width: 1.5),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          topInset + AppSpacing.md,
          AppSpacing.xl,
          AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (trailingChip != null) ...[
                        trailingChip!,
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm + 2,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: colors.cardButter,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                          border: Border.all(
                            color: colors.borderStrong,
                            width: 1.2,
                          ),
                        ),
                        child: Text(
                          eyebrow,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text.rich(
                        TextSpan(
                          style: Theme.of(context).textTheme.headlineMedium,
                          children: [
                            TextSpan(text: titleRegular),
                            TextSpan(
                              text: titleBold,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                PipDoodle(
                  pose: pose,
                  size: pipSize,
                  excludeFromSemantics: true,
                ),
              ],
            ),
            if (goalBar != null) ...[
              const SizedBox(height: AppSpacing.md),
              goalBar!,
            ],
          ],
        ),
      ),
    );
  }
}
