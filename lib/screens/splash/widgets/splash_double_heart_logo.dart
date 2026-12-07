import 'package:flutter/material.dart';

class SplashDoubleHeartLogo extends StatelessWidget {
  final double size;

  const SplashDoubleHeartLogo({
    super.key,
    this.size = 110,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 1.3,
      height: size,
      child: CustomPaint(
        painter: _SplashDoubleHeartPainter(),
      ),
    );
  }
}

class _SplashDoubleHeartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2 + 5;

    // Draw Bottom Sweeping Ribbons
    final ribbonPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFE62557), Color(0xFFC41643), Color(0xFF8B0723)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final leftRibbon = Path();
    leftRibbon.moveTo(centerX - 10, centerY + 18);
    leftRibbon.cubicTo(
      centerX - 35, centerY + 28,
      centerX - 55, centerY + 12,
      centerX - 75, centerY + 22,
    );
    canvas.drawPath(leftRibbon, ribbonPaint);

    final rightRibbon = Path();
    rightRibbon.moveTo(centerX + 10, centerY + 18);
    rightRibbon.cubicTo(
      centerX + 35, centerY + 28,
      centerX + 55, centerY + 12,
      centerX + 75, centerY + 22,
    );
    canvas.drawPath(rightRibbon, ribbonPaint);

    // Draw Left 3D Heart (Slightly larger, tilted left)
    _draw3DHeart(
      canvas,
      center: Offset(centerX - 16, centerY - 8),
      scale: 1.15,
      rotation: -0.18,
    );

    // Draw Right 3D Heart (Overlapping, tilted right)
    _draw3DHeart(
      canvas,
      center: Offset(centerX + 18, centerY - 2),
      scale: 1.12,
      rotation: 0.16,
    );

    // Two Mini Floating Hearts above right heart
    _drawMiniHeart(canvas, Offset(centerX + 26, centerY - 38), 7, 0.1);
    _drawMiniHeart(canvas, Offset(centerX + 40, centerY - 42), 9, 0.25);
  }

  void _draw3DHeart(
    Canvas canvas, {
    required Offset center,
    required double scale,
    required double rotation,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    canvas.scale(scale);

    const s = 18.0;

    // Heart Shadow
    final shadowPaint = Paint()
      ..color = const Color(0x358B0723)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.0;

    final heartPath = _getHeartPath(s);
    canvas.save();
    canvas.translate(0, 3);
    canvas.drawPath(heartPath, shadowPaint);
    canvas.restore();

    // Heart 3D Gradient Stroke (Tubular look)
    final heartStrokePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFF6690),
          Color(0xFFF43F67),
          Color(0xFFD41544),
          Color(0xFF8B0723),
        ],
      ).createShader(const Rect.fromLTWH(-s, -s, s * 2, s * 2))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(heartPath, heartStrokePaint);

    // Specular Highlight Stroke on Upper Arches
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final leftHighlight = Path();
    leftHighlight.moveTo(-s * 0.7, -s * 0.2);
    leftHighlight.cubicTo(-s * 0.7, -s * 0.65, -s * 0.25, -s * 0.65, 0, -s * 0.15);
    canvas.drawPath(leftHighlight, highlightPaint);

    final rightHighlight = Path();
    rightHighlight.moveTo(s * 0.7, -s * 0.2);
    rightHighlight.cubicTo(s * 0.7, -s * 0.65, s * 0.25, -s * 0.65, 0, -s * 0.15);
    canvas.drawPath(rightHighlight, highlightPaint);

    canvas.restore();
  }

  Path _getHeartPath(double s) {
    final path = Path();
    path.moveTo(0, s * 0.35);
    path.cubicTo(-s * 0.85, -s * 0.65, -s * 1.1, s * 0.2, 0, s * 1.05);
    path.moveTo(0, s * 0.35);
    path.cubicTo(s * 0.85, -s * 0.65, s * 1.1, s * 0.2, 0, s * 1.05);
    return path;
  }

  void _drawMiniHeart(Canvas canvas, Offset pos, double size, double angle) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(angle);

    final paint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFF5C8A), Color(0xFFD41544)],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: size));

    final half = size / 2;
    final path = Path();
    path.moveTo(0, half * 0.35);
    path.cubicTo(-half * 0.9, -half * 0.6, -half * 1.1, half * 0.15, 0, half * 1.0);
    path.moveTo(0, half * 0.35);
    path.cubicTo(half * 0.9, -half * 0.6, half * 1.1, half * 0.15, 0, half * 1.0);

    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
