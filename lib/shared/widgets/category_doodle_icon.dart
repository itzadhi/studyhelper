import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/changelog/domain/changelog_models.dart';

class CategoryDoodleIcon extends StatelessWidget {
  const CategoryDoodleIcon({super.key, required this.category, this.size = 24});

  final ChangelogCategory category;
  final double size;

  static Color accentFor(BuildContext context, ChangelogCategory cat) {
    final c = context.appColors;
    return switch (cat) {
      ChangelogCategory.added => c.accentLavender,
      ChangelogCategory.changed => c.accentSky,
      ChangelogCategory.fixed => c.accentBlush,
      ChangelogCategory.security => c.accentPeriwinkle,
      ChangelogCategory.performance => c.accentSky,
      ChangelogCategory.removed => c.accentBlush,
      ChangelogCategory.deprecated => c.textSecondary,
      ChangelogCategory.docs => c.accentLavender,
    };
  }

  @override
  Widget build(BuildContext context) {
    final color = accentFor(context, category);
    return Container(
      width: size + 10,
      height: size + 10,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: CustomPaint(
        painter: _CategoryDoodlePainter(category: category, color: color),
      ),
    );
  }
}

class _CategoryDoodlePainter extends CustomPainter {
  _CategoryDoodlePainter({required this.category, required this.color});

  final ChangelogCategory category;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    switch (category) {
      case ChangelogCategory.added:
        // Sparkle / plus
        canvas.drawLine(Offset(cx, h * 0.25), Offset(cx, h * 0.75), p);
        canvas.drawLine(Offset(w * 0.25, cy), Offset(w * 0.75, cy), p);
        canvas.drawCircle(Offset(w * 0.76, h * 0.24), 1.3, p);
      case ChangelogCategory.changed:
        // Swap arrows
        canvas.drawLine(
          Offset(w * 0.26, h * 0.38),
          Offset(w * 0.74, h * 0.38),
          p,
        );
        canvas.drawLine(
          Offset(w * 0.62, h * 0.28),
          Offset(w * 0.74, h * 0.38),
          p,
        );
        canvas.drawLine(
          Offset(w * 0.74, h * 0.62),
          Offset(w * 0.26, h * 0.62),
          p,
        );
        canvas.drawLine(
          Offset(w * 0.38, h * 0.72),
          Offset(w * 0.26, h * 0.62),
          p,
        );
      case ChangelogCategory.fixed:
        // Cute doodle bug
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(cx, cy + 1),
            width: w * 0.38,
            height: h * 0.44,
          ),
          p,
        );
        canvas.drawLine(Offset(w * 0.22, cy), Offset(w * 0.31, cy), p);
        canvas.drawLine(Offset(w * 0.69, cy), Offset(w * 0.78, cy), p);
        canvas.drawLine(
          Offset(w * 0.38, h * 0.24),
          Offset(w * 0.32, h * 0.16),
          p,
        );
        canvas.drawLine(
          Offset(w * 0.62, h * 0.24),
          Offset(w * 0.68, h * 0.16),
          p,
        );
      case ChangelogCategory.security:
        // Shield
        final path = Path()
          ..moveTo(cx, h * 0.2)
          ..lineTo(w * 0.74, h * 0.32)
          ..quadraticBezierTo(w * 0.72, h * 0.65, cx, h * 0.8)
          ..quadraticBezierTo(w * 0.28, h * 0.65, w * 0.26, h * 0.32)
          ..close();
        canvas.drawPath(path, p);
      case ChangelogCategory.performance:
        // Lightning bolt
        final path = Path()
          ..moveTo(w * 0.56, h * 0.2)
          ..lineTo(w * 0.34, h * 0.54)
          ..lineTo(w * 0.52, h * 0.54)
          ..lineTo(w * 0.44, h * 0.8)
          ..lineTo(w * 0.68, h * 0.46)
          ..lineTo(w * 0.5, h * 0.46)
          ..close();
        canvas.drawPath(path, p);
      case ChangelogCategory.removed:
        // Trash bin
        canvas.drawLine(
          Offset(w * 0.28, h * 0.32),
          Offset(w * 0.72, h * 0.32),
          p,
        );
        canvas.drawRect(
          Rect.fromLTRB(w * 0.34, h * 0.32, w * 0.66, h * 0.76),
          p,
        );
      case ChangelogCategory.deprecated:
        // Hourglass
        canvas.drawLine(
          Offset(w * 0.32, h * 0.24),
          Offset(w * 0.68, h * 0.24),
          p,
        );
        canvas.drawLine(
          Offset(w * 0.32, h * 0.76),
          Offset(w * 0.68, h * 0.76),
          p,
        );
        canvas.drawLine(
          Offset(w * 0.34, h * 0.24),
          Offset(w * 0.66, h * 0.76),
          p,
        );
        canvas.drawLine(
          Offset(w * 0.66, h * 0.24),
          Offset(w * 0.34, h * 0.76),
          p,
        );
      case ChangelogCategory.docs:
        // Page with lines
        canvas.drawRect(Rect.fromLTRB(w * 0.3, h * 0.22, w * 0.7, h * 0.78), p);
        canvas.drawLine(
          Offset(w * 0.38, h * 0.42),
          Offset(w * 0.62, h * 0.42),
          p,
        );
        canvas.drawLine(
          Offset(w * 0.38, h * 0.56),
          Offset(w * 0.56, h * 0.56),
          p,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _CategoryDoodlePainter oldDelegate) =>
      oldDelegate.category != category || oldDelegate.color != color;
}
