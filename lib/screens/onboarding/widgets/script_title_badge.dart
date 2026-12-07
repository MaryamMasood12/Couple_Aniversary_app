import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ScriptTitleBadge extends StatelessWidget {
  const ScriptTitleBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'AI Romantic',
          style: GoogleFonts.caveat(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF26181E),
            height: 1.0,
          ),
        ),
        Text(
          'Photoshoot',
          style: GoogleFonts.caveat(
            fontSize: 27,
            fontWeight: FontWeight.w700,
            color: const Color(0xFFD82558),
            height: 1.0,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Prompts',
              style: GoogleFonts.caveat(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFD82558),
                height: 1.0,
              ),
            ),
            const SizedBox(width: 4),
            Transform.rotate(
              angle: 0.2,
              child: const Icon(
                Icons.favorite_border_rounded,
                size: 16,
                color: Color(0xFFD82558),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
