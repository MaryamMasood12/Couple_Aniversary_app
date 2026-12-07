import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';

class DoubleHeartRibbon extends StatelessWidget {
  final double width;
  final double height;

  const DoubleHeartRibbon({
    super.key,
    this.width = 160,
    this.height = 38,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _DoubleHeartRibbonPainter(),
      ),
    );
  }
}

class _DoubleHeartRibbonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final centerX = size.width / 2;
    final centerY = size.height / 2;

    // Draw Left Sweeping Ribbon
    final leftRibbon = Path();
    leftRibbon.moveTo(centerX - 36, centerY + 2);
    leftRibbon.cubicTo(
      centerX - 50, centerY + 8,
      centerX - 70, centerY - 6,
      centerX - 95, centerY + 4,
    );
    canvas.drawPath(leftRibbon, strokePaint);

    // Draw Right Sweeping Ribbon
    final rightRibbon = Path();
    rightRibbon.moveTo(centerX + 36, centerY + 2);
    rightRibbon.cubicTo(
      centerX + 50, centerY + 8,
      centerX + 70, centerY - 6,
      centerX + 95, centerY + 4,
    );
    canvas.drawPath(rightRibbon, strokePaint);

    // Draw First Heart (Left, tilted slightly left)
    _drawHeart(
      canvas,
      strokePaint,
      center: Offset(centerX - 7, centerY - 1),
      scale: 0.92,
      rotation: -0.15,
    );

    // Draw Second Heart (Right, overlapping, tilted slightly right)
    _drawHeart(
      canvas,
      strokePaint,
      center: Offset(centerX + 8, centerY + 1),
      scale: 1.05,
      rotation: 0.12,
    );
  }

  void _drawHeart(
    Canvas canvas,
    Paint paint, {
    required Offset center,
    required double scale,
    required double rotation,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    canvas.scale(scale);

    final path = Path();
    path.moveTo(0, 4);
    // Left curve
    path.cubicTo(-10, -7, -13, -1, 0, 11);
    // Right curve
    path.moveTo(0, 4);
    path.cubicTo(10, -7, 13, -1, 0, 11);

    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Floating Ribbon Heart in the upper-right corner of the hero image
class FloatingCornerHeart extends StatelessWidget {
  const FloatingCornerHeart({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 75,
      height: 45,
      child: CustomPaint(
        painter: _FloatingCornerHeartPainter(),
      ),
    );
  }
}

class _FloatingCornerHeartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final path = Path();
    // Heart shape
    path.moveTo(25, 12);
    path.cubicTo(14, 0, 8, 8, 25, 24);
    path.moveTo(25, 12);
    path.cubicTo(36, 0, 42, 8, 25, 24);

    // Curly ribbon tails
    path.moveTo(25, 24);
    path.cubicTo(35, 28, 50, 18, 70, 22);

    path.moveTo(18, 20);
    path.cubicTo(10, 26, 4, 22, 0, 28);

    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
