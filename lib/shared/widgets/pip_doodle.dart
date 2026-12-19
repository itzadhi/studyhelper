import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Poses for Pip, the Desk-Lamp & Ink-Spark study companion.
enum PipPose { waving, reading, timer, shield, resting, celebrating }

/// Renders the theme-aware vector illustration for Pip.
class PipDoodle extends StatelessWidget {
  const PipDoodle({
    super.key,
    required this.pose,
    this.size = 128,
    this.semanticLabel,
    this.excludeFromSemantics = false,
  });

  final PipPose pose;
  final double size;
  final String? semanticLabel;
  final bool excludeFromSemantics;

  String _assetPath(bool isDark) {
    final variant = isDark ? 'dark' : 'light';
    return 'assets/illustrations/pip_${pose.name}_$variant.svg';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: size,
      height: size,
      child: SvgPicture.asset(
        _assetPath(isDark),
        width: size,
        height: size,
        fit: BoxFit.contain,
        semanticsLabel: semanticLabel,
        excludeFromSemantics: excludeFromSemantics,
      ),
    );
  }
}
