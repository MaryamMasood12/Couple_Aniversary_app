import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:couple_anniversary_app/core/models/category_model.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';
import 'package:couple_anniversary_app/screens/categories/widgets/category_image_helper.dart';

class MainCategoryCard extends StatelessWidget {
  final CategoryModel category;
  final VoidCallback onTap;

  const MainCategoryCard({
    super.key,
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Format multi-line title like the reference image ("Sunset\nDate")
    final formattedName = _formatName(category.name);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 78,
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFFDE8EE)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12F43F67),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Category Thumbnail
            CategoryImageHelper.buildThumbnail(
              category,
              width: 58,
              height: 64,
              borderRadius: 14,
            ),

            const SizedBox(width: 8),

            // Category Title + Prompts Count + Arrow Button
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Title
                  Text(
                    formattedName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      fontStyle: FontStyle.italic,
                      color: const Color(0xFF211A1D),
                      height: 1.12,
                    ),
                  ),

                  const SizedBox(height: 5),

                  // Pill Badge + Arrow Button Row
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Pill badge with actual API prompt count
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.pillActiveBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${category.promptsCount} Prompts',
                            style: GoogleFonts.outfit(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFD82558),
                            ),
                          ),
                        ),

                        const SizedBox(width: 5),

                        // Circular pink arrow button
                        Container(
                          width: 22,
                          height: 22,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE62557),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            CupertinoIcons.arrow_right,
                            color: Colors.white,
                            size: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatName(String name) {
    final words = name.trim().split(' ');
    if (words.length == 2) {
      return '${words[0]}\n${words[1]}';
    }
    return name;
  }
}
