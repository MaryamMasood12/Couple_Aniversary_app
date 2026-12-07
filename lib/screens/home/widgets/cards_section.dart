import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:couple_anniversary_app/core/models/card_prompt_model.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';
import 'package:couple_anniversary_app/core/widgets/full_screen_image_viewer.dart';

class CardsSection extends StatelessWidget {
  final List<CardPromptModel> cards;
  final bool isLoading;
  final VoidCallback onViewAll;
  final ValueChanged<CardPromptModel> onCardTap;

  const CardsSection({
    super.key,
    required this.cards,
    required this.isLoading,
    required this.onViewAll,
    required this.onCardTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Vertical Pink Indicator Bar
              Container(
                width: 3.5,
                height: 38,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),

              // Title and Subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Anniversary & Wedding Cards',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: AppColors.textColor(context),
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                            letterSpacing: -0.3,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Beautiful cards to celebrate your love story',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textMutedColor(context),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              ),

              // View All Button
              GestureDetector(
                onTap: onViewAll,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.subtleContainer(context),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View All',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 3),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: AppColors.primary,
                        size: 13,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Horizontal Cards List
        SizedBox(
          height: 185,
          child: isLoading
              ? _buildLoadingList()
              : cards.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      itemCount: cards.length,
                      itemBuilder: (context, index) {
                        final card = cards[index];
                        return _buildCardItem(context, card);
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildCardItem(BuildContext context, CardPromptModel card) {
    return GestureDetector(
      onTap: () => onCardTap(card),
      child: Container(
        width: 155,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Card Image
              card.fullImageUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: card.fullImageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: const Color(0xFFF9EEF1),
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: const Color(0xFFF9EEF1),
                        child: const Icon(
                          Icons.mail_rounded,
                          color: AppColors.primary,
                          size: 32,
                        ),
                      ),
                    )
                  : Container(
                      color: const Color(0xFFF9EEF1),
                      child: const Icon(
                        Icons.mail_rounded,
                        color: AppColors.primary,
                        size: 32,
                      ),
                    ),

              // Full Screen Button
              Positioned(
                top: 8,
                right: 8,
                child: FullScreenBadge(
                  compact: true,
                  onTap: () {
                    FullScreenImageViewer.open(
                      context,
                      imageUrl: card.fullImageUrl.isNotEmpty
                          ? card.fullImageUrl
                          : 'assets/images/card_anniversary.webp',
                      title: card.title,
                      subtitle: card.categoryName.isNotEmpty ? card.categoryName : 'Anniversary Card',
                      shareText: '💌 Anniversary Card:\n\n${card.title}\n\nCreated with Anniversary Prompt App ❤️',
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingList() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      itemCount: 4,
      itemBuilder: (context, index) {
        return Container(
          width: 155,
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF4E8EC),
            borderRadius: BorderRadius.circular(18),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF2E4E8)),
      ),
      child: const Text(
        'No cards available at the moment.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
        ),
      ),
    );
  }
}
