import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:couple_anniversary_app/core/models/category_model.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';

class CategoryImageHelper {
  // Bundled local assets for instant high-speed offline display
  static const Map<int, String> _assetImages = {
    85: 'assets/images/sunset_vibes.webp', // Sunset Date
    82: 'assets/images/studio_couple.webp', // Studio Editorial
    83: 'assets/images/lake_sunset.webp', // Cinematic Couple
  };

  // Curated high quality romantic photography fallback per category
  static const Map<int, String> _networkFallbacks = {
    84: 'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?q=80&w=400', // Travel Romance (Paris)
    88: 'https://images.unsplash.com/photo-1519741497674-611481863552?q=80&w=400', // Pre-Wedding
    78: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?q=80&w=400', // Beach Couple
    90: 'https://images.unsplash.com/photo-1517256064527-09c73fc73e38?q=80&w=400', // Cafe Date
    96: 'https://images.unsplash.com/photo-1533105079780-92b9be482077?q=80&w=400', // Rooftop Date
    94: 'https://images.unsplash.com/photo-1610030469983-98e550d6193c?q=80&w=400', // Desi Couple
    95: 'https://images.unsplash.com/photo-1583939003579-730e3918a45a?q=80&w=400', // Nikkah Couple
    79: 'https://images.unsplash.com/photo-1522673607200-164d1b6ce486?q=80&w=400', // Latin Couple
    80: 'https://images.unsplash.com/photo-1609234656388-0ff363383899?q=80&w=400', // Arabic Couple
    91: 'https://images.unsplash.com/photo-1529333166437-7750a6dd5a70?q=80&w=400', // Persian Couple
    92: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=400', // Afro Couple
    97: 'https://images.unsplash.com/photo-1515934751635-c81c6bc9a2d8?q=80&w=400', // Urban Couple
    89: 'https://images.unsplash.com/photo-1518199266791-5375a83190b7?q=80&w=400', // Romantic Date
  };

  static Widget buildThumbnail(
    CategoryModel category, {
    double width = 56,
    double height = 56,
    double borderRadius = 14,
  }) {
    final assetPath = _assetImages[category.id];
    final fallbackUrl = _networkFallbacks[category.id];

    // 1. If local asset exists for this category, prefer local asset for instant zero-latency loading
    if (assetPath != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.asset(
          assetPath,
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildPlaceholder(width, height, borderRadius),
        ),
      );
    }

    // 2. If API provided image URL
    final imageUrl = category.fullImageUrl.isNotEmpty ? category.fullImageUrl : fallbackUrl;

    if (imageUrl != null && imageUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          width: width,
          height: height,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            width: width,
            height: height,
            color: const Color(0xFFF9EDF1),
            child: const Center(
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          errorWidget: (context, url, error) => _buildPlaceholder(width, height, borderRadius),
        ),
      );
    }

    return _buildPlaceholder(width, height, borderRadius);
  }

  static Widget _buildPlaceholder(double width, double height, double borderRadius) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFFDE8EE),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: const Center(
        child: Icon(
          Icons.favorite_rounded,
          color: AppColors.primary,
          size: 22,
        ),
      ),
    );
  }
}
