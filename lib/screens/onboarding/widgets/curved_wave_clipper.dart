import 'package:flutter/material.dart';

/// Gentle arched curve for the bottom of the hero photo
class CurvedPhotoClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 35);

    // Arch gently upward in the center
    final firstControlPoint = Offset(size.width * 0.25, size.height - 50);
    final firstEndPoint = Offset(size.width * 0.5, size.height - 35);
    path.quadraticBezierTo(
      firstControlPoint.dx,
      firstControlPoint.dy,
      firstEndPoint.dx,
      firstEndPoint.dy,
    );

    final secondControlPoint = Offset(size.width * 0.75, size.height - 20);
    final secondEndPoint = Offset(size.width, size.height - 40);
    path.quadraticBezierTo(
      secondControlPoint.dx,
      secondControlPoint.dy,
      secondEndPoint.dx,
      secondEndPoint.dy,
    );

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// Translucent pink ribbon swoosh painter below the image
class RibbonWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Ribbon layer 1 (subtle soft pink)
    final paint1 = Paint()
      ..color = const Color(0x33F43F67)
      ..style = PaintingStyle.fill;

    final path1 = Path();
    path1.moveTo(0, size.height * 0.4);
    path1.cubicTo(
      size.width * 0.2, size.height * 0.15,
      size.width * 0.6, size.height * 0.65,
      size.width, size.height * 0.25,
    );
    path1.lineTo(size.width, size.height * 0.6);
    path1.cubicTo(
      size.width * 0.6, size.height * 0.95,
      size.width * 0.2, size.height * 0.45,
      0, size.height * 0.7,
    );
    path1.close();
    canvas.drawPath(path1, paint1);

    // Ribbon layer 2 (brighter translucent blush highlight)
    final paint2 = Paint()
      ..color = const Color(0x4DFCE4EA)
      ..style = PaintingStyle.fill;

    final path2 = Path();
    path2.moveTo(0, size.height * 0.55);
    path2.cubicTo(
      size.width * 0.35, size.height * 0.25,
      size.width * 0.7, size.height * 0.8,
      size.width, size.height * 0.45,
    );
    path2.lineTo(size.width, size.height);
    path2.lineTo(0, size.height);
    path2.close();
    canvas.drawPath(path2, paint2);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
