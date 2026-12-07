import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:couple_anniversary_app/core/models/prompt_model.dart';
import 'package:couple_anniversary_app/core/services/api_service.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';
import 'package:couple_anniversary_app/core/widgets/full_screen_image_viewer.dart';
import 'package:couple_anniversary_app/screens/prompt_generation/view/category_prompt_generate_screen.dart';

class PromptDetailScreen extends StatefulWidget {
  final PromptModel prompt;

  const PromptDetailScreen({
    super.key,
    required this.prompt,
  });

  @override
  State<PromptDetailScreen> createState() => _PromptDetailScreenState();
}

class _PromptDetailScreenState extends State<PromptDetailScreen> {
  late PromptModel _prompt;
  bool _isLiked = false;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _prompt = widget.prompt;
    _isLiked = _prompt.isLiked;
    _isFavorite = _prompt.isFavorite;
    // Add to history
    ApiService.addPromptToHistory(_prompt);
  }

  void _copyPrompt() {
    Clipboard.setData(ClipboardData(text: _prompt.promptText));
    setState(() {
      _prompt.copyCount++;
    });
    ApiService.postPromptStats(promptId: _prompt.id, action: 'copy');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Text('Prompt copied to clipboard! ❤️'),
          ],
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _sharePrompt() async {
    final text = '✨ AI Romantic Prompt:\n\n${_prompt.promptText}\n\nCreated with Anniversary Prompt App ❤️';
    try {
      final box = context.findRenderObject() as RenderBox?;
      await Share.share(
        text,
        subject: 'AI Romantic Prompt: ${_prompt.label}',
        sharePositionOrigin: box != null ? box.localToGlobal(Offset.zero) & box.size : null,
      );
    } catch (_) {
      // Fallback: Copy to clipboard if system share unavailable
      _copyPrompt();
    }
  }

  void _toggleLike() {
    setState(() {
      if (_isLiked) {
        _isLiked = false;
        _prompt.likes--;
      } else {
        _isLiked = true;
        _prompt.likes++;
        ApiService.postPromptStats(promptId: _prompt.id, action: 'like');
      }
      _prompt.isLiked = _isLiked;
    });
  }

  void _openFullScreen() {
    FullScreenImageViewer.open(
      context,
      imageUrl: _prompt.fullImageUrl,
      title: _prompt.label,
      subtitle: _prompt.categories.isNotEmpty ? _prompt.categories.first : null,
      shareText: '✨ AI Romantic Prompt:\n\n${_prompt.promptText}\n\nCreated with Anniversary Prompt App ❤️',
    );
  }

  void _toggleFavorite() {
    final newFav = ApiService.toggleFavoritePrompt(_prompt);
    setState(() {
      _isFavorite = newFav;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground(context),
      appBar: AppBar(
        title: Text(
          'AI Couple Prompt',
          style: TextStyle(
            color: AppColors.textColor(context),
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 19, color: AppColors.textColor(context)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.fullscreen_rounded, color: AppColors.textColor(context)),
            tooltip: 'Full Screen',
            onPressed: _openFullScreen,
          ),
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: _isFavorite ? AppColors.primary : AppColors.textColor(context),
            ),
            onPressed: _toggleFavorite,
          ),
          IconButton(
            icon: Icon(Icons.share_outlined, color: AppColors.textColor(context)),
            onPressed: _sharePrompt,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // Hero Image Card with Tap to Full Screen
            GestureDetector(
              onTap: _openFullScreen,
              child: Container(
                height: 380,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x18000000),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _prompt.fullImageUrl.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: _prompt.fullImageUrl,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: isDark ? const Color(0xFF33161E) : const Color(0xFFF6E8EC),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: const Color(0xFF4A2B33),
                                child: const Icon(
                                  Icons.favorite_rounded,
                                  color: AppColors.secondary,
                                  size: 48,
                                ),
                              ),
                            )
                          : Container(
                              color: const Color(0xFF4A2B33),
                              child: const Icon(
                                Icons.favorite_rounded,
                                color: AppColors.secondary,
                                size: 48,
                              ),
                            ),
                      // Floating tags at top
                      if (_prompt.categories.isNotEmpty)
                        Positioned(
                          top: 14,
                          left: 14,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              _prompt.categories.first,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      // Full Screen Badge (Bottom Right)
                      Positioned(
                        bottom: 14,
                        right: 14,
                        child: FullScreenBadge(
                          onTap: _openFullScreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Title & Stats Row
            Row(
              children: [
                Expanded(
                  child: Text(
                    _prompt.label,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textColor(context),
                    ),
                  ),
                ),
                // Like Button & Counter
                GestureDetector(
                  onTap: _toggleLike,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _isLiked ? (isDark ? const Color(0xFF3B1E28) : AppColors.pillActiveBg) : AppColors.cardSurface(context),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _isLiked ? AppColors.primary : AppColors.cardBorder(context),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: _isLiked ? AppColors.primary : AppColors.textMutedColor(context),
                          size: 18,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${_prompt.likes}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _isLiked ? AppColors.primary : AppColors.textColor(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Copy count badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.cardSurface(context),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.cardBorder(context)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.copy_rounded,
                        color: AppColors.textMutedColor(context),
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${_prompt.copyCount}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textColor(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Prompt Text Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardSurface(context),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.cardBorder(context)),
                boxShadow: [
                  BoxShadow(
                    color: isDark ? Colors.black.withValues(alpha: 0.25) : const Color(0x0CF43F67),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 3,
                        height: 16,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Prompt Text',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textColor(context),
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: _copyPrompt,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF3B1E28) : AppColors.pillActiveBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.copy_rounded, size: 12, color: AppColors.primary),
                              SizedBox(width: 4),
                              Text(
                                'Copy',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SelectableText(
                    _prompt.promptText,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textColor(context),
                      height: 1.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // How to Use / AI Generator Tips
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF281620) : const Color(0xFFFFF7F9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.cardBorder(context)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'How to use this prompt',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textColor(context),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Tap "Copy Prompt", then paste it into Midjourney, ChatGPT Plus (DALL-E 3), Leonardo AI, or Bing Image Creator to generate your couple photo.',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textMutedColor(context),
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Primary CTA: Generate AI Prompt
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CategoryPromptGenerateScreen(
                        prompt: _prompt,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 4,
                  shadowColor: AppColors.primary.withValues(alpha: 0.35),
                ),
                icon: const Icon(Icons.auto_awesome_rounded, size: 20),
                label: const Text(
                  '✨ Generate AI Prompt',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Secondary CTA: Copy Prompt to Clipboard
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: _copyPrompt,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primary, width: 1.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  backgroundColor: AppColors.cardSurface(context),
                ),
                icon: const Icon(Icons.copy_rounded, color: AppColors.primary, size: 18),
                label: const Text(
                  'Copy Prompt to Clipboard',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 36),
          ],
        ),
      ),
    ),
  );
  }
}
