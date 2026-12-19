import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';

/// Card surface with translucent tint in dark mode and opaque fill in light mode.
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(AppRadii.card)),
    this.tintColor,
    this.surfaceAlpha,
    this.borderColor,
    this.borderWidth = 1.0,
    this.padding,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final Color? tintColor;
  final double? surfaceAlpha;
  final Color? borderColor;
  final double borderWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseTint = tintColor ?? colors.bgSurface;
    final resolvedAlpha = surfaceAlpha ?? (isDark ? 0.80 : 1.0);
    final resolvedColor = resolvedAlpha < 1.0
        ? baseTint.withValues(alpha: resolvedAlpha)
        : baseTint;
    final resolvedBorder = borderColor ?? colors.borderSubtle;

    final inner = padding != null
        ? Padding(padding: padding!, child: child)
        : child;

    return ClipRRect(
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: resolvedColor,
          borderRadius: borderRadius,
          border: Border.all(color: resolvedBorder, width: borderWidth),
        ),
        child: inner,
      ),
    );
  }
}
