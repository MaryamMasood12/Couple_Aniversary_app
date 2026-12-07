import 'package:flutter/material.dart';

class CurvedUnderlinePainter extends CustomPainter {
  final Color color;

  const CurvedUnderlinePainter({
    this.color = const Color(0xFFD82558),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(size.width * 0.15, size.height * 0.5);
    path.cubicTo(
      size.width * 0.35, size.height * 0.9,
      size.width * 0.65, size.height * 0.1,
      size.width * 0.85, size.height * 0.6,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
