import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Subtle stationery margin motifs drawn inside sketchbook cards.
enum DoodleMotif { notebook, hourglass, spark, mug }

/// Positioned, theme-aware margin doodle motif. Never uses DecorationImage.
class DoodleMotifBackground extends StatelessWidget {
  const DoodleMotifBackground({
    super.key,
    required this.motif,
    this.size = 84,
    this.left,
    this.right,
    this.top,
    this.bottom,
    this.opacity,
    this.color,
  });

  final DoodleMotif motif;
  final double size;
  final double? left;
  final double? right;
  final double? top;
  final double? bottom;
  final double? opacity;
  final Color? color;

  String _assetPath(bool isDark) {
    final variant = isDark ? 'dark' : 'light';
    return 'assets/illustrations/motif_${motif.name}_$variant.svg';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveOpacity = opacity ?? (isDark ? 0.24 : 0.20);

    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: Opacity(
            opacity: effectiveOpacity,
            child: SvgPicture.asset(
              _assetPath(isDark),
              width: size,
              height: size,
              fit: BoxFit.contain,
              colorFilter: color == null
                  ? null
                  : ColorFilter.mode(color!, BlendMode.srcIn),
            ),
          ),
        ),
      ),
    );
  }
}
