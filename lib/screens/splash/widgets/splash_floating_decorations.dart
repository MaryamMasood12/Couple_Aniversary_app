import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/screens/onboarding/widgets/floating_petals_painter.dart';

/// Floating 3D glossy hearts and falling rose petals for Splash Screen
class SplashFloatingDecorations extends StatelessWidget {
  final double animationValue;

  const SplashFloatingDecorations({
    super.key,
    this.animationValue = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Top-left Cherry Blossom branch
        const Positioned(
          top: 0,
          left: 0,
          child: CherryBlossomDecoration(),
        ),

        // Floating 3D Hearts & Rose Petals layer
        Positioned.fill(
          child: CustomPaint(
            painter: _SplashHeartsAndPetalsPainter(
              animationValue: animationValue,
            ),
          ),
        ),
      ],
    );
  }
}

class _SplashHeartsAndPetalsPainter extends CustomPainter {
  final double animationValue;

  _SplashHeartsAndPetalsPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Floating 3D Glossy Hearts
    final hearts = [
      _HeartData(size.width * 0.06, size.height * 0.29 + animationValue * 3.5, 16, -0.18),
      _HeartData(size.width * 0.08, size.height * 0.42 - animationValue * 4.0, 24, 0.22),
      _HeartData(size.width * 0.19, size.height * 0.46 + animationValue * 2.8, 14, -0.15),
      _HeartData(size.width * 0.92, size.height * 0.42 - animationValue * 3.6, 20, 0.25),
      _HeartData(size.width * 0.80, size.height * 0.48 + animationValue * 4.2, 13, -0.2),
      _HeartData(size.width * 0.95, size.height * 0.62 - animationValue * 3.0, 18, 0.15),
    ];

    for (final h in hearts) {
      _drawGlossyHeart(canvas, Offset(h.x, h.y), h.size, h.angle);
    }

    // 2. Floating Rose Petals
    final petals = [
      _PetalData(size.width * 0.05, size.height * 0.54 + animationValue * 2.0, 14, 0.4, 0.85),
      _PetalData(size.width * 0.06, size.height * 0.65 - animationValue * 2.5, 17, -0.5, 0.9),
      _PetalData(size.width * 0.96, size.height * 0.72 + animationValue * 3.0, 19, 0.6, 0.88),
      _PetalData(size.width * 0.85, size.height * 0.85 - animationValue * 1.5, 18, -0.3, 0.9),
      _PetalData(size.width * 0.53, size.height * 0.84 + animationValue * 2.2, 16, 0.45, 0.85),
    ];

    for (final p in petals) {
      _drawRosePetal(canvas, Offset(p.x, p.y), p.size, p.angle, p.opacity);
    }
  }

  void _drawGlossyHeart(Canvas canvas, Offset center, double size, double angle) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    final half = size / 2;

    // Shadow
    final shadowPaint = Paint()
      ..color = const Color(0x35D82558)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    final shadowPath = _createHeartPath(half);
    canvas.save();
    canvas.translate(0, 2.5);
    canvas.drawPath(shadowPath, shadowPaint);
    canvas.restore();

    // 3D Heart Gradient
    final heartPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.45),
        radius: 0.85,
        colors: const [
          Color(0xFFFF6694),
          Color(0xFFE62557),
          Color(0xFF9E0B2D),
        ],
      ).createShader(Rect.fromLTWH(-half, -half, size, size));

    final heartPath = _createHeartPath(half);
    canvas.drawPath(heartPath, heartPaint);

    // Specular Highlight
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.65)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(-half * 0.35, -half * 0.4), half * 0.22, highlightPaint);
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

    // Highlight ridge
    final ridgePaint = Paint()
      ..color = Colors.white.withValues(alpha: opacity * 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(0, -petalSize * 0.4),
      Offset(0, petalSize * 0.3),
      ridgePaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SplashHeartsAndPetalsPainter oldDelegate) =>
      oldDelegate.animationValue != animationValue;
}

class _HeartData {
  final double x;
  final double y;
  final double size;
  final double angle;

  _HeartData(this.x, this.y, this.size, this.angle);
}

class _PetalData {
  final double x;
  final double y;
  final double size;
  final double angle;
  final double opacity;

  _PetalData(this.x, this.y, this.size, this.angle, this.opacity);
}
