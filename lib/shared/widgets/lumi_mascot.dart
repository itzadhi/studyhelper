import 'package:flutter/material.dart';
import 'package:studyhelper/core/theme/app_theme.dart';

/// Original friendly "Lumi" study-lantern sprout mascot drawn with vectors.
class LumiMascot extends StatelessWidget {
  const LumiMascot({super.key, this.size = 84, this.accentColor});

  final double size;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      label: 'StudyHelper calm mascot Lumi',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _LumiPainter(
            bodyColor: accentColor ?? colors.accentLavender,
            glowColor: (accentColor ?? colors.accentLavender).withValues(
              alpha: 0.25,
            ),
            inkColor: colors.bgCanvas,
            leafColor: colors.accentMint,
          ),
        ),
      ),
    );
  }
}

class _LumiPainter extends CustomPainter {
  const _LumiPainter({
    required this.bodyColor,
    required this.glowColor,
    required this.inkColor,
    required this.leafColor,
  });

  final Color bodyColor;
  final Color glowColor;
  final Color inkColor;
  final Color leafColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.5, h * 0.56);

    // Soft ambient halo
    canvas.drawCircle(center, w * 0.42, Paint()..color = glowColor);

    // Little sprout stem + leaf on top
    final stemPaint = Paint()
      ..color = leafColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.045
      ..strokeCap = StrokeCap.round;
    final stemPath = Path()
      ..moveTo(w * 0.5, h * 0.26)
      ..quadraticBezierTo(w * 0.5, h * 0.14, w * 0.58, h * 0.12);
    canvas.drawPath(stemPath, stemPaint);

    final leafPath = Path()
      ..moveTo(w * 0.58, h * 0.12)
      ..quadraticBezierTo(w * 0.72, h * 0.08, w * 0.68, h * 0.20)
      ..quadraticBezierTo(w * 0.60, h * 0.22, w * 0.58, h * 0.12);
    canvas.drawPath(leafPath, Paint()..color = leafColor);

    // Rounded lantern-pebble body
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: w * 0.62, height: h * 0.58),
      Radius.circular(w * 0.28),
    );
    canvas.drawRRect(bodyRect, Paint()..color = bodyColor);

    // Calm eyes
    final eyePaint = Paint()..color = inkColor;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.41, h * 0.53),
        width: w * 0.065,
        height: h * 0.095,
      ),
      eyePaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.59, h * 0.53),
        width: w * 0.065,
        height: h * 0.095,
      ),
      eyePaint,
    );

    // Gentle smile
    final smilePaint = Paint()
      ..color = inkColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.035
      ..strokeCap = StrokeCap.round;
    final smilePath = Path()
      ..moveTo(w * 0.44, h * 0.63)
      ..quadraticBezierTo(w * 0.5, h * 0.68, w * 0.56, h * 0.63);
    canvas.drawPath(smilePath, smilePaint);
  }

  @override
  bool shouldRepaint(covariant _LumiPainter oldDelegate) {
    return bodyColor != oldDelegate.bodyColor ||
        glowColor != oldDelegate.glowColor ||
        inkColor != oldDelegate.inkColor ||
        leafColor != oldDelegate.leafColor;
  }
}
