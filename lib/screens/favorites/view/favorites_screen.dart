import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:couple_anniversary_app/core/models/prompt_model.dart';
import 'package:couple_anniversary_app/core/models/card_prompt_model.dart';
import 'package:couple_anniversary_app/core/services/api_service.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';
import 'package:couple_anniversary_app/core/widgets/shimmer_loading.dart';
import 'package:couple_anniversary_app/screens/prompt_generation/view/category_prompt_generate_screen.dart';

class _FavEntry {
  final PromptModel prompt;
  final bool isTemplate;
  final VoidCallback onUnfavorite;

  const _FavEntry({
    required this.prompt,
    required this.isTemplate,
    required this.onUnfavorite,
  });
}

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<_FavEntry> _collectFavorites() {
    final entries = <_FavEntry>[];
    final seenPromptIds = <int>{};
    final seenCardIds = <int>{};

    final allPromptSources = <PromptModel>[
      ...ApiService.favoritePrompts,
      ...?ApiService.cachedAllPrompts,
      ...ApiService.promptHistory,
    ];
    for (final p in allPromptSources) {
      if (ApiService.favoritePromptIds.contains(p.id) &&
          seenPromptIds.add(p.id)) {
        entries.add(
          _FavEntry(
            prompt: p,
            isTemplate: false,
            onUnfavorite: () {
              setState(() => ApiService.toggleFavoritePrompt(p));
            },
          ),
        );
      }
    }

    final allCardSources = <CardPromptModel>[
      ...ApiService.favoriteCards,
      ...?ApiService.getCachedCards(3),
      ...?ApiService.getCachedCards(1),
      ...ApiService.cardHistory,
    ];
    for (final c in allCardSources) {
      if (ApiService.favoriteCardIds.contains(c.id) && seenCardIds.add(c.id)) {
        entries.add(
          _FavEntry(
            prompt: PromptModel(
              id: c.id,
              label: c.title,
              promptText: c.buildCustomizedPrompt(c.defaultValues),
              rawImageUrl:
                  c.fullImageUrl.isNotEmpty ? c.fullImageUrl : c.rawImageUrl,
              likes: c.likesCount,
              copyCount: c.copyCount,
              categories: [c.categoryName],
            ),
            isTemplate: true,
            onUnfavorite: () {
              setState(() => ApiService.toggleFavoriteCard(c));
            },
          ),
        );
      }
    }

    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final favorites = _collectFavorites();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Your Favorites',
          style: GoogleFonts.plusJakartaSans(
            color: AppColors.textColor(context),
            fontWeight: FontWeight.w800,
            fontSize: 19,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 19,
            color: AppColors.textColor(context),
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: favorites.isEmpty
          ? _buildEmptyState(context)
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Clean Saved Count Pill
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.subtleContainer(context),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.favorite_rounded,
                          size: 14,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${favorites.length} Saved ${favorites.length == 1 ? 'Moment' : 'Moments'}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Attractive 2-Column Staggered Gallery
                  _buildStaggeredGallery(favorites),
                ],
              ),
            ),
    );
  }

  Widget _buildStaggeredGallery(List<_FavEntry> favorites) {
    final leftColumn = <Widget>[];
    final rightColumn = <Widget>[];

    for (int i = 0; i < favorites.length; i++) {
      final item = favorites[i];
      final double cardHeight = (i % 3 == 0) ? 252 : 206;

      final card = Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: SizedBox(
          height: cardHeight,
          child: _FavoriteCard(
            entry: item,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CategoryPromptGenerateScreen(
                    prompt: item.prompt,
                    isTemplate: item.isTemplate,
                  ),
                ),
              ).then((_) => setState(() {}));
            },
          ),
        ),
      );

      if (i.isEven) {
        leftColumn.add(card);
      } else {
        rightColumn.add(card);
      }
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Column(children: leftColumn)),
        const SizedBox(width: 12),
        Expanded(child: Column(children: rightColumn)),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.subtleContainer(context),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.favorite_rounded,
                color: AppColors.primary,
                size: 38,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No favorites saved yet.\nTap the heart icon on any card to save it here!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textMutedColor(context),
                fontSize: 14,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  final _FavEntry entry;
  final VoidCallback onTap;

  const _FavoriteCard({
    required this.entry,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = entry.prompt.fullImageUrl;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardSurface(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.cardBorder(context)),
          boxShadow: [
            BoxShadow(
              color: AppColors.isDark(context)
                  ? Colors.black.withValues(alpha: 0.28)
                  : AppColors.cardShadow,
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              imageUrl.isNotEmpty
                  ? (imageUrl.startsWith('assets/')
                      ? Image.asset(
                          imageUrl,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                        )
                      : CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          placeholder: (_, _) =>
                              const ShimmerBox(borderRadius: 20),
                          errorWidget: (_, _, _) => Container(
                            color: AppColors.subtleContainer(context),
                            child: const Icon(
                              Icons.favorite_rounded,
                              color: AppColors.primary,
                            ),
                          ),
                        ))
                  : Container(
                      color: AppColors.subtleContainer(context),
                      child: const Icon(
                        Icons.favorite_rounded,
                        color: AppColors.primary,
                      ),
                    ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.15),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.35),
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: GestureDetector(
                  onTap: entry.onUnfavorite,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.favorite_rounded,
                      color: AppColors.primary,
                      size: 18,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 10,
                bottom: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.48),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Text(
                    entry.isTemplate ? 'Template' : 'Prompt',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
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
