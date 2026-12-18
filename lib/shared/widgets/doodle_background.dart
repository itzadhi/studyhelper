import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum DoodleKind { flower, bunnyMushroom, cloud }

enum MascotVariant {
  starPurple,
  starBlue,
  dragonPurple,
  dragonBlue,
  dragonSleeping,
  dragonGuarding,
  dragonCelebrating,
  dragonBook,
}

/// Renders a theme-aware SVG line-art doodle behind card content.
class DoodleBackground extends StatelessWidget {
  const DoodleBackground({
    super.key,
    required this.kind,
    required this.size,
    this.left = -12,
    this.bottom = -12,
    this.opacity = 0.42,
  });

  final DoodleKind kind;
  final double size;
  final double left;
  final double bottom;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final suffix = isDark ? 'dark' : 'light';
    final name = switch (kind) {
      DoodleKind.flower => 'doodle_flower_$suffix.svg',
      DoodleKind.bunnyMushroom => 'doodle_bunny_mushroom_$suffix.svg',
      DoodleKind.cloud => 'doodle_cloud_$suffix.svg',
    };

    return Positioned(
      left: left,
      bottom: bottom,
      child: IgnorePointer(
        child: Opacity(
          opacity: opacity,
          child: SvgPicture.asset(
            'assets/illustrations/$name',
            width: size,
            height: size,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

/// Renders the original spiky-star header mascot with theme-aware SVG art.
class MascotSvg extends StatelessWidget {
  const MascotSvg({super.key, required this.variant, this.size = 138});

  final MascotVariant variant;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final suffix = isDark ? 'dark' : 'light';
    final name = switch (variant) {
      MascotVariant.starPurple || MascotVariant.dragonPurple =>
        'mascot_dragon_purple_$suffix.svg',
      MascotVariant.starBlue || MascotVariant.dragonBlue =>
        'mascot_dragon_blue_$suffix.svg',
      MascotVariant.dragonSleeping => 'mascot_dragon_sleeping_$suffix.svg',
      MascotVariant.dragonGuarding => 'mascot_dragon_guarding_$suffix.svg',
      MascotVariant.dragonCelebrating =>
        'mascot_dragon_celebrating_$suffix.svg',
      MascotVariant.dragonBook => 'mascot_dragon_book_$suffix.svg',
    };

    return Semantics(
      label: 'StudyHelper mascot',
      child: SvgPicture.asset(
        'assets/illustrations/$name',
        width: size,
        height: size * 1.1,
        fit: BoxFit.contain,
      ),
    );
  }
}
