import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';

/// Opaque, high-contrast card surface (with subtle 1px directional rim in dark mode).
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(AppRadii.card)),
    this.tintColor,
    this.borderColor,
    this.borderWidth = 1.0,
    this.blurSigma = 0.0,
    this.padding,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final Color? tintColor;
  final Color? borderColor;
  final double borderWidth;
  final double blurSigma;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseTint = tintColor ?? colors.bgSurface;
    final resolvedBorder =
        borderColor ??
        (isDark ? Colors.white.withValues(alpha: 0.12) : colors.borderSubtle);

    final inner = padding != null
        ? Padding(padding: padding!, child: child)
        : child;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isDark ? baseTint.withValues(alpha: 0.62) : baseTint,
        borderRadius: borderRadius,
        border: Border.all(color: resolvedBorder, width: borderWidth),
      ),
      child: inner,
    );
  }
}
