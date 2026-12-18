import 'package:material_ui/material_ui.dart';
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

/// Original line-art sleeping cloud doodle for the Overnight Block card.
class CloudyDoodle extends StatelessWidget {
  const CloudyDoodle({super.key, this.size = 64, required this.strokeColor});

  final double size;
  final Color strokeColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.72,
      child: CustomPaint(painter: _CloudyPainter(strokeColor: strokeColor)),
    );
  }
}

/// Original line-art calm sprout/clock doodle for BlockCards.
class CalmDoodle extends StatelessWidget {
  const CalmDoodle({
    super.key,
    this.size = 62,
    required this.strokeColor,
    this.variant = 0,
  });

  final double size;
  final Color strokeColor;
  final int variant;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CalmDoodlePainter(strokeColor: strokeColor, variant: variant),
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

    canvas.drawCircle(center, w * 0.42, Paint()..color = glowColor);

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

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: w * 0.62, height: h * 0.58),
      Radius.circular(w * 0.28),
    );
    canvas.drawRRect(bodyRect, Paint()..color = bodyColor);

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
  bool shouldRepaint(covariant _LumiPainter oldDelegate) =>
      bodyColor != oldDelegate.bodyColor ||
      glowColor != oldDelegate.glowColor ||
      inkColor != oldDelegate.inkColor ||
      leafColor != oldDelegate.leafColor;
}

class _CloudyPainter extends CustomPainter {
  const _CloudyPainter({required this.strokeColor});

  final Color strokeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final cloud = Path()
      ..moveTo(w * 0.22, h * 0.84)
      ..lineTo(w * 0.78, h * 0.84)
      ..cubicTo(w * 0.94, h * 0.84, w * 0.96, h * 0.56, w * 0.80, h * 0.50)
      ..cubicTo(w * 0.82, h * 0.22, w * 0.50, h * 0.14, w * 0.38, h * 0.34)
      ..cubicTo(w * 0.16, h * 0.28, w * 0.04, h * 0.54, w * 0.12, h * 0.72)
      ..cubicTo(w * 0.14, h * 0.80, w * 0.18, h * 0.84, w * 0.22, h * 0.84);
    canvas.drawPath(cloud, p);

    // Sleeping closed eyes
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.38, h * 0.58),
        width: w * 0.12,
        height: h * 0.09,
      ),
      0.1,
      2.9,
      false,
      p,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.58, h * 0.58),
        width: w * 0.12,
        height: h * 0.09,
      ),
      0.1,
      2.9,
      false,
      p,
    );
  }

  @override
  bool shouldRepaint(covariant _CloudyPainter oldDelegate) =>
      strokeColor != oldDelegate.strokeColor;
}

class _CalmDoodlePainter extends CustomPainter {
  const _CalmDoodlePainter({required this.strokeColor, required this.variant});

  final Color strokeColor;
  final int variant;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round;

    if (variant == 0) {
      // Friendly calm flower-buddy outline
      canvas.drawCircle(Offset(w * 0.45, h * 0.55), w * 0.24, p);
      for (var i = 0; i < 6; i++) {
        final angle = i * 1.047;
        final cx =
            w * 0.45 + w * 0.29 * (i.isEven ? 1 : 0.95) * (angle == 0 ? 1 : 0);
        // Petals around the center
        canvas.drawCircle(
          Offset(
            w * 0.45 + w * 0.27 * _cos(angle),
            h * 0.55 + h * 0.27 * _sin(angle),
          ),
          w * 0.10,
          p,
        );
        if (cx < -1) {} // no-op
      }
      canvas.drawCircle(
        Offset(w * 0.39, h * 0.52),
        1.8,
        p..style = PaintingStyle.fill,
      );
      canvas.drawCircle(Offset(w * 0.51, h * 0.52), 1.8, p);
      p.style = PaintingStyle.stroke;
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(w * 0.45, h * 0.58),
          width: w * 0.14,
          height: h * 0.10,
        ),
        0.2,
        2.7,
        false,
        p,
      );
    } else {
      // Friendly calm bunny-ear study buddy outline
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.46, h * 0.64),
          width: w * 0.48,
          height: h * 0.44,
        ),
        p,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.36, h * 0.30),
          width: w * 0.14,
          height: h * 0.32,
        ),
        p,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.56, h * 0.30),
          width: w * 0.14,
          height: h * 0.32,
        ),
        p,
      );
      canvas.drawCircle(
        Offset(w * 0.39, h * 0.61),
        1.8,
        p..style = PaintingStyle.fill,
      );
      canvas.drawCircle(Offset(w * 0.53, h * 0.61), 1.8, p);
      p.style = PaintingStyle.stroke;
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(w * 0.46, h * 0.67),
          width: w * 0.12,
          height: h * 0.08,
        ),
        0.2,
        2.7,
        false,
        p,
      );
    }
  }

  double _cos(double rad) {
    // Simple 4-term Taylor cos for small angles wrapped
    var x = rad % 6.2831853;
    if (x > 3.1415926) x -= 6.2831853;
    final x2 = x * x;
    return 1 - x2 / 2 + (x2 * x2) / 24 - (x2 * x2 * x2) / 720;
  }

  double _sin(double rad) => _cos(rad - 1.5707963);

  @override
  bool shouldRepaint(covariant _CalmDoodlePainter oldDelegate) =>
      strokeColor != oldDelegate.strokeColor || variant != oldDelegate.variant;
}
