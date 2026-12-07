import 'package:flutter/material.dart';

/// Reusable Rose Bouquet Decoration used on the bottom corner of Onboarding and Splash
class RoseBouquetDecoration extends StatelessWidget {
  const RoseBouquetDecoration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      height: 120,
      child: CustomPaint(
        painter: _RoseBouquetPainter(),
      ),
    );
  }
}

class _RoseBouquetPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Green leaves
    final leafPaint = Paint()..color = const Color(0xFF437A47);
    _drawLeaf(canvas, Offset(35, size.height - 70), 16, -0.6, leafPaint);
    _drawLeaf(canvas, Offset(75, size.height - 40), 18, 0.4, leafPaint);
    _drawLeaf(canvas, Offset(15, size.height - 30), 14, -0.2, leafPaint);

    // Baby's breath white accents
    final babyPaint = Paint()..color = Colors.white;
    for (final pt in [
      Offset(45, size.height - 75),
      Offset(52, size.height - 82),
      Offset(62, size.height - 72),
      Offset(25, size.height - 65),
      Offset(85, size.height - 50),
    ]) {
      canvas.drawCircle(pt, 2.5, babyPaint);
    }

    // Main velvety red roses
    _drawVelvetRose(canvas, Offset(25, size.height - 20), 28);
    _drawVelvetRose(canvas, Offset(58, size.height - 45), 24);
    _drawVelvetRose(canvas, Offset(68, size.height - 15), 22);
    _drawVelvetRose(canvas, Offset(15, size.height - 55), 18);
  }

  void _drawLeaf(Canvas canvas, Offset pos, double size, double angle, Paint paint) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(angle);
    final path = Path();
    path.moveTo(0, -size);
    path.quadraticBezierTo(size * 0.4, 0, 0, size);
    path.quadraticBezierTo(-size * 0.4, 0, 0, -size);
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  void _drawVelvetRose(Canvas canvas, Offset center, double radius) {
    final roseShader = RadialGradient(
      colors: const [
        Color(0xFFE61947),
        Color(0xFFA80E30),
        Color(0xFF6B061D),
      ],
      stops: const [0.0, 0.65, 1.0],
    ).createShader(Rect.fromCircle(center: center, radius: radius));

    final paint = Paint()..shader = roseShader;
    canvas.drawCircle(center, radius, paint);

    final petalLinePaint = Paint()
      ..color = const Color(0xFFFF4D79).withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final swirl = Path();
    swirl.addArc(Rect.fromCircle(center: center, radius: radius * 0.65), 0.5, 3.2);
    swirl.addArc(Rect.fromCircle(center: center, radius: radius * 0.4), 2.2, 3.5);
    swirl.addArc(Rect.fromCircle(center: center, radius: radius * 0.2), 4.0, 3.0);
    canvas.drawPath(swirl, petalLinePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
