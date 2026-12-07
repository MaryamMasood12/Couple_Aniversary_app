import 'package:flutter/material.dart';

/// Reusable Floating Petals Overlay
/// Can be used with CustomPaint or as a full Positioned widget
class FloatingPetalsOverlay extends StatelessWidget {
  const FloatingPetalsOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(
          painter: FloatingPetalsPainter(),
        ),
      ),
    );
  }
}

class FloatingPetalsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final petals = [
      _Petal(size.width * 0.12, size.height * 0.18, 14, 0.4, 0.85),
      _Petal(size.width * 0.05, size.height * 0.28, 18, -0.6, 0.9),
      _Petal(size.width * 0.10, size.height * 0.38, 16, 0.8, 0.8),
      _Petal(size.width * 0.88, size.height * 0.19, 13, -0.3, 0.75),
      _Petal(size.width * 0.94, size.height * 0.32, 16, 0.5, 0.85),
      _Petal(size.width * 0.90, size.height * 0.48, 19, -0.7, 0.8),
      _Petal(size.width * 0.04, size.height * 0.74, 15, 0.3, 0.7),
      _Petal(size.width * 0.95, size.height * 0.70, 16, -0.4, 0.65),
    ];

    for (final p in petals) {
      _drawRosePetal(
        canvas,
        Offset(p.x, p.y),
        p.size,
        p.angle,
        p.opacity,
      );
    }
  }

  void _drawRosePetal(
    Canvas canvas,
    Offset position,
    double petalSize,
    double angle,
    double opacity,
  ) {
    canvas.save();
    canvas.translate(position.dx, position.dy);
    canvas.rotate(angle);

    final petalPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFF43F67).withValues(alpha: opacity),
          const Color(0xFFC71A43).withValues(alpha: opacity * 0.95),
        ],
        radius: 0.8,
      ).createShader(Rect.fromLTWH(-petalSize / 2, -petalSize / 2, petalSize, petalSize));

    final path = Path();
    path.moveTo(0, -petalSize * 0.6);
    path.cubicTo(
      petalSize * 0.5, -petalSize * 0.5,
      petalSize * 0.6, petalSize * 0.4,
      0, petalSize * 0.6,
    );
    path.cubicTo(
      -petalSize * 0.6, petalSize * 0.4,
      -petalSize * 0.5, -petalSize * 0.5,
      0, -petalSize * 0.6,
    );

    canvas.drawPath(path, petalPaint);

    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: opacity * 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final highlightPath = Path();
    highlightPath.moveTo(-petalSize * 0.15, -petalSize * 0.3);
    highlightPath.quadraticBezierTo(
      0, 0,
      -petalSize * 0.1, petalSize * 0.3,
    );
    canvas.drawPath(highlightPath, highlightPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Petal {
  final double x;
  final double y;
  final double size;
  final double angle;
  final double opacity;

  _Petal(this.x, this.y, this.size, this.angle, this.opacity);
}
