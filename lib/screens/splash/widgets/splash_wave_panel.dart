import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Scalloped ivory/blush pink bottom wave panel with loading indicator
class SplashWavePanel extends StatelessWidget {
  final double height;

  const SplashWavePanel({
    super.key,
    this.height = 145,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Background soft translucent wave layer
          Positioned.fill(
            child: CustomPaint(
              painter: _SplashWaveBackdropPainter(),
            ),
          ),

          // Main ivory/blush pink scalloped wave
          Positioned.fill(
            child: ClipPath(
              clipper: _SplashWaveClipper(),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xF5FFF5F8),
                      Color(0xFAFFEBF1),
                      Color(0xFFFFE1EA),
                    ],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 24),

                    // Animated circular loading indicator in rose red
                    const SizedBox(
                      width: 32,
                      height: 32,
                      child: CircularProgressIndicator(
                        strokeWidth: 3.2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFFD82558),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Loading text
                    Text(
                      'Loading Amazing Prompts...',
                      style: GoogleFonts.outfit(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF4A2B35),
                        letterSpacing: 0.3,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Heart Divider: — ♡ —
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 38,
                          height: 1.0,
                          color: const Color(0xFFD9A0AF),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          CupertinoIcons.heart,
                          size: 13,
                          color: Color(0xFFD82558),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 38,
                          height: 1.0,
                          color: const Color(0xFFD9A0AF),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Gentle arched crest wave clipper
class _SplashWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, 32);
    path.cubicTo(
      size.width * 0.28, 2,
      size.width * 0.72, 4,
      size.width, 30,
    );
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// Translucent rose wave layer behind the main panel
class _SplashWaveBackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0x50F43F67), Color(0x20F43F67)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path();
    path.moveTo(0, 48);
    path.cubicTo(
      size.width * 0.32, 10,
      size.width * 0.76, 16,
      size.width, 42,
    );
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
