import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';

/// Copy and share button row for prompt detail
class PromptActionButtons extends StatelessWidget {
  final VoidCallback onCopy;
  final VoidCallback onShare;
  final bool isCopied;

  const PromptActionButtons({
    super.key,
    required this.onCopy,
    required this.onShare,
    this.isCopied = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onCopy,
            icon: Icon(isCopied ? Icons.check_rounded : Icons.copy_rounded, size: 18),
            label: Text(isCopied ? 'Copied!' : 'Copy Prompt'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        IconButton.filledTonal(
          onPressed: onShare,
          icon: const Icon(Icons.share_rounded),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.1),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.all(14),
          ),
        ),
      ],
    );
  }
}
