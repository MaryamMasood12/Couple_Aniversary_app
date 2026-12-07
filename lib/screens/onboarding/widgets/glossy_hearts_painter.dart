import 'package:flutter/material.dart';

class GlossyHeartsPainter extends CustomPainter {
  final double animationValue;

  const GlossyHeartsPainter({
    this.animationValue = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Floating 3D glossy hearts configurations
    final hearts = [
      _GlossyHeart(size.width * 0.31, size.height * 0.08 + animationValue * 4, 18, -0.15),
      _GlossyHeart(size.width * 0.62, size.height * 0.12 - animationValue * 3, 15, 0.2),
      _GlossyHeart(size.width * 0.88, size.height * 0.13 + animationValue * 5, 22, 0.25),
      _GlossyHeart(size.width * 0.08, size.height * 0.38 - animationValue * 4, 20, -0.2),
      _GlossyHeart(size.width * 0.94, size.height * 0.44 + animationValue * 3, 19, 0.18),
      _GlossyHeart(size.width * 0.93, size.height * 0.63 - animationValue * 4, 17, -0.15),
      _GlossyHeart(size.width * 0.06, size.height * 0.72 + animationValue * 4, 16, 0.2),
    ];

    for (final h in hearts) {
      _drawGlossyHeart(canvas, Offset(h.x, h.y), h.size, h.angle);
    }
  }

  void _drawGlossyHeart(Canvas canvas, Offset center, double size, double angle) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    final half = size / 2;

    // Shadow
    final shadowPaint = Paint()
      ..color = const Color(0x30D82558)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    final shadowPath = _createHeartPath(half);
    canvas.save();
    canvas.translate(0, 3);
    canvas.drawPath(shadowPath, shadowPaint);
    canvas.restore();

    // Heart 3D Gradient Base
    final heartPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.4),
        radius: 0.9,
        colors: const [
          Color(0xFFFF5C8A),
          Color(0xFFE62557),
          Color(0xFF9E0B2D),
        ],
      ).createShader(Rect.fromLTWH(-half, -half, size, size));

    final heartPath = _createHeartPath(half);
    canvas.drawPath(heartPath, heartPaint);

    // Glossy White Specular Reflection
    final glossPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..style = PaintingStyle.fill;

    final glossPath = Path();
    glossPath.moveTo(-half * 0.6, -half * 0.4);
    glossPath.quadraticBezierTo(-half * 0.4, -half * 0.8, -half * 0.1, -half * 0.5);
    glossPath.quadraticBezierTo(-half * 0.35, -half * 0.2, -half * 0.6, -half * 0.4);
    canvas.drawPath(glossPath, glossPaint);

    canvas.restore();
  }

  Path _createHeartPath(double s) {
    final path = Path();
    path.moveTo(0, s * 0.35);
    path.cubicTo(-s * 0.9, -s * 0.6, -s * 1.1, s * 0.15, 0, s * 1.0);
    path.moveTo(0, s * 0.35);
    path.cubicTo(s * 0.9, -s * 0.6, s * 1.1, s * 0.15, 0, s * 1.0);
    return path;
  }

  @override
  bool shouldRepaint(covariant GlossyHeartsPainter oldDelegate) =>
      oldDelegate.animationValue != animationValue;
}

class _GlossyHeart {
  final double x;
  final double y;
  final double size;
  final double angle;

  _GlossyHeart(this.x, this.y, this.size, this.angle);
}
