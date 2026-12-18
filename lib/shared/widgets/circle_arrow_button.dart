import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';

class CircleArrowButton extends StatelessWidget {
  const CircleArrowButton({
    super.key,
    this.onTap,
    this.size = 36,
    this.icon = Icons.north_east_rounded,
  });

  final VoidCallback? onTap;
  final double size;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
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
  }
}
