import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';

class AnniversaryWeddingTabs extends StatelessWidget {
  final int selectedIndex; // 0 = Anniversary (ID: 3), 1 = Wedding (ID: 1)
  final ValueChanged<int> onTabSelected;

  const AnniversaryWeddingTabs({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF28151F) : const Color(0xFFFDE8EE),
          borderRadius: BorderRadius.circular(24),
        ),
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            // Tab 1: Anniversary
            Expanded(
              child: GestureDetector(
                onTap: () => onTabSelected(0),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    color: selectedIndex == 0 ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: selectedIndex == 0
                        ? const [
                            BoxShadow(
                              color: Color(0x35F43F67),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Double Rings Icon
                      CustomPaint(
                        size: const Size(20, 16),
                        painter: _DoubleRingsPainter(
                          color: selectedIndex == 0 ? Colors.white : AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Anniversary',
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: selectedIndex == 0 ? FontWeight.w700 : FontWeight.w600,
                          color: selectedIndex == 0
                              ? Colors.white
                              : (isDark ? const Color(0xFFE0C4CD) : const Color(0xFF7A2035)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Tab 2: Wedding
            Expanded(
              child: GestureDetector(
                onTap: () => onTabSelected(1),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    color: selectedIndex == 1 ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: selectedIndex == 1
                        ? const [
                            BoxShadow(
                              color: Color(0x35F43F67),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Single Diamond Ring Icon
                      CustomPaint(
                        size: const Size(18, 18),
                        painter: _SingleDiamondRingPainter(
                          color: selectedIndex == 1 ? Colors.white : AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Wedding',
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: selectedIndex == 1 ? FontWeight.w700 : FontWeight.w600,
                          color: selectedIndex == 1
                              ? Colors.white
                              : (isDark ? const Color(0xFFE0C4CD) : const Color(0xFF7A2035)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom painter for interlocking double wedding rings
class _DoubleRingsPainter extends CustomPainter {
  final Color color;

  _DoubleRingsPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    // Left Ring
    canvas.drawCircle(Offset(size.width * 0.38, size.height * 0.5), 6.0, paint);

    // Right Ring (interlocking)
    canvas.drawCircle(Offset(size.width * 0.62, size.height * 0.5), 6.0, paint);
  }

  @override
  bool shouldRepaint(covariant _DoubleRingsPainter oldDelegate) => oldDelegate.color != color;
}

/// Custom painter for single diamond wedding ring
class _SingleDiamondRingPainter extends CustomPainter {
  final Color color;

  _SingleDiamondRingPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    // Ring band
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.58), 5.5, ringPaint);

    // Diamond at the top
    final diamondPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(size.width * 0.5, size.height * 0.05);
    path.lineTo(size.width * 0.62, size.height * 0.22);
    path.lineTo(size.width * 0.5, size.height * 0.34);
    path.lineTo(size.width * 0.38, size.height * 0.22);
    path.close();
    canvas.drawPath(path, diamondPaint);
  }

  @override
  bool shouldRepaint(covariant _SingleDiamondRingPainter oldDelegate) => oldDelegate.color != color;
}
