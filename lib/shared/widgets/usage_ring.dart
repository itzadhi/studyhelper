import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';

class UsageRing extends StatelessWidget {
  const UsageRing({
    super.key,
    required this.progress,
    this.size = 44,
    this.strokeWidth = 5,
    this.color,
    this.child,
  });

  final double progress;
  final double size;
  final double strokeWidth;
  final Color? color;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            strokeWidth: strokeWidth,
            strokeCap: StrokeCap.round,
            color: color ?? colors.accentLavender,
            backgroundColor: colors.bgSurfaceAlt,
          ),
          ?child,
        ],
      ),
    );
  }
}
