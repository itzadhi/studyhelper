import 'package:flutter/material.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/shared/widgets/lumi_mascot.dart';

class MascotHeader extends StatelessWidget {
  const MascotHeader({
    super.key,
    required this.headerColor,
    required this.mascotAccent,
    required this.topBar,
    required this.eyebrow,
    required this.heading,
    this.bottomChild,
  });

  final Color headerColor;
  final Color mascotAccent;
  final Widget topBar;
  final String eyebrow;
  final Widget heading;
  final Widget? bottomChild;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topPadding = MediaQuery.paddingOf(context).top;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        topPadding + AppSpacing.md,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: isDark ? null : headerColor,
        gradient: isDark
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  headerColor,
                  Color.lerp(headerColor, colors.bgCanvas, 0.72)!,
                  colors.bgCanvas,
                ],
                stops: const [0.0, 0.78, 1.0],
              )
            : null,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppRadii.hero),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          topBar,
          const SizedBox(height: AppSpacing.xl),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      eyebrow,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.textPrimary.withValues(alpha: 0.78),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    heading,
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Stack(
                alignment: Alignment.center,
                children: [
                  if (isDark)
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            mascotAccent.withValues(alpha: 0.28),
                            mascotAccent.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  LumiMascot(size: 88, accentColor: mascotAccent),
                ],
              ),
            ],
          ),
          if (bottomChild != null) ...[
            const SizedBox(height: AppSpacing.lg),
            bottomChild!,
          ],
        ],
      ),
    );
  }
}
