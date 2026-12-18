import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/shared/widgets/doodle_background.dart';

class MascotHeader extends StatelessWidget {
  const MascotHeader({
    super.key,
    required this.headerColor,
    required this.mascotAccent,
    required this.mascotVariant,
    required this.topBar,
    required this.eyebrow,
    required this.heading,
    this.bottomChild,
  });

  final Color headerColor;
  final Color mascotAccent;
  final MascotVariant mascotVariant;
  final Widget topBar;
  final String eyebrow;
  final Widget heading;
  final Widget? bottomChild;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topPadding = MediaQuery.paddingOf(context).top;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(AppRadii.hero),
      ),
      child: Container(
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
        ),
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            // Header mascot anchored right, slightly clipped by right & bottom edges.
            Positioned(
              right: -18,
              bottom: bottomChild != null ? 54 : -10,
              child: IgnorePointer(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 460),
                  curve: Curves.easeOutCubic,
                  builder: (context, t, child) {
                    return Opacity(
                      opacity: t,
                      child: Transform.translate(
                        offset: Offset(0, (1 - t) * 10),
                        child: Transform.scale(
                          scale: 0.94 + 0.06 * t,
                          child: child,
                        ),
                      ),
                    );
                  },
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (isDark)
                        Container(
                          width: 148,
                          height: 148,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                mascotAccent.withValues(alpha: 0.24),
                                mascotAccent.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),
                      MascotSvg(variant: mascotVariant, size: 136),
                    ],
                  ),
                ),
              ),
            ),
            // Foreground text & controls drawn above the mascot art.
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                topPadding + AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  topBar,
                  const SizedBox(height: AppSpacing.xl),
                  Padding(
                    padding: const EdgeInsets.only(right: 122),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          eyebrow,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: colors.textPrimary.withValues(
                                  alpha: 0.78,
                                ),
                              ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        heading,
                      ],
                    ),
                  ),
                  if (bottomChild != null) ...[
                    const SizedBox(height: AppSpacing.xl),
                    bottomChild!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
