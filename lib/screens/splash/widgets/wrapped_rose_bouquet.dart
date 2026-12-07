import 'package:flutter/material.dart';

class WrappedRoseBouquet extends StatelessWidget {
  final double size;

  const WrappedRoseBouquet({
    super.key,
    this.size = 140,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 1.25,
      height: size,
      child: CustomPaint(
        painter: _WrappedRoseBouquetPainter(),
      ),
    );
  }
}

class _WrappedRoseBouquetPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // 1. Pink Wrapping Paper (Flared cone / cone wrapping)
    final wrapPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFFDDE5),
          Color(0xFFFBBCCB),
          Color(0xFFEFA2B5),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final wrapPath = Path();
    wrapPath.moveTo(size.width * 0.15, size.height * 0.65);
    wrapPath.lineTo(size.width * 0.02, size.height * 0.28);
    wrapPath.cubicTo(
      size.width * 0.1, size.height * 0.2,
      size.width * 0.35, size.height * 0.22,
      size.width * 0.55, size.height * 0.32,
    );
    wrapPath.lineTo(size.width * 0.35, size.height * 0.88);
    wrapPath.close();
    canvas.drawPath(wrapPath, wrapPaint);

    // Subtle paper folds
    final foldPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(size.width * 0.08, size.height * 0.25),
      Offset(size.width * 0.24, size.height * 0.72),
      foldPaint,
    );

    // 2. Green leaves & Baby's breath
    final leafPaint = Paint()..color = const Color(0xFF38683B);
    _drawLeaf(canvas, Offset(size.width * 0.22, size.height * 0.35), 14, -0.4, leafPaint);
    _drawLeaf(canvas, Offset(size.width * 0.45, size.height * 0.32), 15, 0.5, leafPaint);

    final babyPaint = Paint()..color = Colors.white;
    for (final pt in [
      Offset(size.width * 0.16, size.height * 0.32),
      Offset(size.width * 0.24, size.height * 0.28),
      Offset(size.width * 0.32, size.height * 0.25),
      Offset(size.width * 0.48, size.height * 0.35),
    ]) {
      canvas.drawCircle(pt, 2.2, babyPaint);
    }

    // 3. Cluster of Velvety Red Roses
    _drawVelvetRose(canvas, Offset(size.width * 0.22, size.height * 0.45), 24);
    _drawVelvetRose(canvas, Offset(size.width * 0.34, size.height * 0.36), 22);
    _drawVelvetRose(canvas, Offset(size.width * 0.44, size.height * 0.48), 20);
    _drawVelvetRose(canvas, Offset(size.width * 0.32, size.height * 0.56), 25);
    _drawVelvetRose(canvas, Offset(size.width * 0.18, size.height * 0.58), 21);

    // 4. Red Satin Ribbon Bow tied around the bouquet
    _drawRibbonBow(canvas, Offset(size.width * 0.18, size.height * 0.75));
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

    canvas.drawCircle(center, radius, Paint()..shader = roseShader);

    final petalLinePaint = Paint()
      ..color = const Color(0xFFFF527B).withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    final swirl = Path();
    swirl.addArc(Rect.fromCircle(center: center, radius: radius * 0.65), 0.5, 3.2);
    swirl.addArc(Rect.fromCircle(center: center, radius: radius * 0.4), 2.2, 3.5);
    swirl.addArc(Rect.fromCircle(center: center, radius: radius * 0.2), 4.0, 3.0);
    canvas.drawPath(swirl, petalLinePaint);
  }

  void _drawRibbonBow(Canvas canvas, Offset center) {
    canvas.save();
    canvas.translate(center.dx, center.dy);

    // Left Ribbon Loop
    final loopPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFD41544), Color(0xFF7A051C)],
      ).createShader(const Rect.fromLTWH(-20, -10, 40, 20));

    final leftLoop = Path();
    leftLoop.addOval(const Rect.fromLTWH(-20, -10, 18, 12));
    canvas.drawPath(leftLoop, loopPaint);

    final rightLoop = Path();
    rightLoop.addOval(const Rect.fromLTWH(2, -10, 18, 12));
    canvas.drawPath(rightLoop, loopPaint);

    // Ribbon Tails
    final tailPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFB50E34), Color(0xFF650417)],
      ).createShader(const Rect.fromLTWH(-15, 0, 30, 22));

    final tail1 = Path();
    tail1.moveTo(-5, 0);
    tail1.lineTo(-14, 18);
    tail1.lineTo(-6, 16);
    tail1.close();
    canvas.drawPath(tail1, tailPaint);

    final tail2 = Path();
    tail2.moveTo(5, 0);
    tail2.lineTo(14, 18);
    tail2.lineTo(6, 16);
    tail2.close();
    canvas.drawPath(tail2, tailPaint);

    // Center Knot
    final knotPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFF3366), Color(0xFF8B0723)],
      ).createShader(const Rect.fromLTWH(-5, -5, 10, 10));
    canvas.drawCircle(Offset.zero, 5, knotPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
