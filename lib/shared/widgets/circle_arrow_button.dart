import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';

class CircleArrowButton extends StatelessWidget {
  const CircleArrowButton({
    super.key,
    this.onTap,
    this.size = 36,
    this.icon = Icons.north_east_rounded,
    this.semanticLabel,
  });

  final VoidCallback? onTap;
  final double size;
  final IconData icon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final button = Material(
      color: colors.circleButtonBg,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: size * 0.48, color: colors.circleButtonFg),
        ),
      ),
    );
    if (semanticLabel == null) return button;
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      child: button,
    );
  }
}
