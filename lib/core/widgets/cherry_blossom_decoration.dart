import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Cherry blossoms in the top-left corner
/// Reusable across Splash, Onboarding, Categories, Templates, and Settings
class CherryBlossomDecoration extends StatelessWidget {
  final double size;

  const CherryBlossomDecoration({
    super.key,
    this.size = 140,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CherryBlossomPainter(),
      ),
    );
  }
}

class _CherryBlossomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final branchPaint = Paint()
      ..color = const Color(0xFF5A3825)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final branch = Path();
    branch.moveTo(-10, 20);
    branch.cubicTo(30, 30, 60, 60, 95, 80);
    canvas.drawPath(branch, branchPaint);

    final subBranch1 = Path();
    subBranch1.moveTo(35, 35);
    subBranch1.lineTo(55, 20);
    canvas.drawPath(subBranch1, branchPaint);

    final subBranch2 = Path();
    subBranch2.moveTo(70, 65);
    subBranch2.lineTo(90, 50);
    canvas.drawPath(subBranch2, branchPaint);

    _drawBlossom(canvas, const Offset(15, 25), 16);
    _drawBlossom(canvas, const Offset(35, 45), 18);
    _drawBlossom(canvas, const Offset(55, 18), 14);
    _drawBlossom(canvas, const Offset(70, 58), 20);
    _drawBlossom(canvas, const Offset(90, 48), 15);
    _drawBlossom(canvas, const Offset(95, 80), 16);
  }

  void _drawBlossom(Canvas canvas, Offset center, double blossomSize) {
    canvas.save();
    canvas.translate(center.dx, center.dy);

    final petalPaint = Paint()
      ..color = const Color(0xFFFFB7C5).withValues(alpha: 0.88)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 5; i++) {
      final angle = (i * 2 * math.pi / 5);
      canvas.save();
      canvas.rotate(angle);

      final petalPath = Path();
      petalPath.moveTo(0, 0);
      petalPath.quadraticBezierTo(blossomSize * 0.25, -blossomSize * 0.5, 0, -blossomSize * 0.6);
      petalPath.quadraticBezierTo(-blossomSize * 0.25, -blossomSize * 0.5, 0, 0);
      canvas.drawPath(petalPath, petalPaint);

      canvas.restore();
    }

    final centerPaint = Paint()
      ..color = const Color(0xFFF43F67).withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset.zero, blossomSize * 0.15, centerPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
