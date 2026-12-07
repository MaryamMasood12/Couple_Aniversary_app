import 'package:flutter/material.dart';

class TiltedSunsetCard extends StatelessWidget {
  final double width;
  final double height;

  const TiltedSunsetCard({
    super.key,
    this.width = 135,
    this.height = 152,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: 0.12, // ~7 degrees clockwise
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white, width: 3.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 14,
              offset: const Offset(2, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Sunset Couple Image (bundled asset with fallback)
              Image.asset(
                'assets/images/sunset_vibes.webp',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: const Color(0xFFE58F65),
                  child: const Center(
                    child: Icon(Icons.favorite_rounded, color: Colors.white, size: 36),
                  ),
                ),
              ),

              // Top-Right Heart Outline
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.favorite_border_rounded,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
