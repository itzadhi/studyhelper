import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';

/// Frosted glass container in dark mode; clean flat surface in light mode.
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(AppRadii.card)),
    this.tintColor,
    this.borderColor,
    this.borderWidth = 1.0,
    this.blurSigma = 18.0,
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
        (isDark ? Colors.white.withValues(alpha: 0.16) : colors.borderSubtle);

    final inner = padding != null
        ? Padding(padding: padding!, child: child)
        : child;

    if (!isDark) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: baseTint,
          borderRadius: borderRadius,
          border: Border.all(color: resolvedBorder, width: borderWidth),
        ),
        child: inner,
      );
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            border: Border.all(color: resolvedBorder, width: borderWidth),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                baseTint.withValues(alpha: 0.42),
                Colors.white.withValues(alpha: 0.05),
              ],
            ),
          ),
          child: inner,
        ),
      ),
    );
  }
}
