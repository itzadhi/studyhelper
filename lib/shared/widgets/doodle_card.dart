import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/shared/widgets/doodle_motif_background.dart';

/// Solid sketchbook index card with a crisp 1.5dp ink border and optional
/// margin motif. Never uses glassmorphism, blur, or DecorationImage.
class DoodleCard extends StatelessWidget {
  const DoodleCard({
    super.key,
    required this.child,
    this.fillColor,
    this.borderColor,
    this.borderWidth = 1.5,
    this.borderRadius,
    this.padding,
    this.strongBorder = false,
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
    final radius = borderRadius ?? AppRadii.card;
    final effectiveFill = fillColor ?? colors.bgSurface;
    final effectiveBorder =
        borderColor ??
        (strongBorder ? colors.borderStrong : colors.borderSubtle);

    Widget content = padding != null
        ? Padding(padding: padding!, child: child)
        : child;

    if (motif != null) {
      content = Stack(
        clipBehavior: Clip.hardEdge,
        children: [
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
