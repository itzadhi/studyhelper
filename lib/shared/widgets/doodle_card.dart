import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/shared/widgets/doodle_motif_background.dart';

/// Atmospheric Opal card with a crisp hairline border, optional localized
/// radial glow, and optional margin motif.
class DoodleCard extends StatelessWidget {
  const DoodleCard({
    super.key,
    required this.child,
    this.fillColor,
    this.borderColor,
    this.borderWidth = 1.0,
    this.borderRadius,
    this.padding,
    this.strongBorder = false,
    this.glowColor,
    this.glowAlignment = const Alignment(0.75, -0.85),
    this.glowRadius = 1.25,
    this.motif,
    this.motifColor,
    this.motifSize = 84,
    this.motifLeft = -12,
    this.motifRight,
    this.motifBottom = -12,
    this.motifOpacity,
    this.onTap,
  });

  final Widget child;
  final Color? fillColor;
  final Color? borderColor;
  final double borderWidth;
  final double? borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool strongBorder;
  final Color? glowColor;
  final AlignmentGeometry glowAlignment;
  final double glowRadius;
  final DoodleMotif? motif;
  final Color? motifColor;
  final double motifSize;
  final double? motifLeft;
  final double? motifRight;
  final double? motifBottom;
  final double? motifOpacity;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = borderRadius ?? AppRadii.card;
    final effectiveFill = fillColor ?? colors.bgSurface;
    final effectiveBorder =
        borderColor ??
        (strongBorder ? colors.borderStrong : colors.borderSubtle);

    Widget content = padding != null
        ? Padding(padding: padding!, child: child)
        : child;

    if (glowColor != null || motif != null) {
      content = Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          if (glowColor != null)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: glowAlignment,
                      radius: glowRadius,
                      colors: [
                        glowColor!.withValues(alpha: isDark ? 0.16 : 0.10),
                        glowColor!.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (motif != null)
            DoodleMotifBackground(
              motif: motif!,
              size: motifSize,
              left: motifRight != null ? null : motifLeft,
              right: motifRight,
              bottom: motifBottom,
              opacity: motifOpacity,
              color: motifColor,
            ),
          content,
        ],
      );
    }

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: effectiveBorder, width: borderWidth),
    );

    if (onTap == null) {
      return Material(
        color: effectiveFill,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: content,
      );
    }

    return Material(
      color: effectiveFill,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap!();
        },
        borderRadius: BorderRadius.circular(radius),
        child: content,
      ),
    );
  }
}
