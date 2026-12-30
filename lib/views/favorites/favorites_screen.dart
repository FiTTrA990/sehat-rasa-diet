import 'package:flutter/material.dart';
import '../../data/food_assets.dart';
import '../../models/food_item.dart';
import '../../presenters/favorite_presenter.dart';
import '../../presenters/home_presenter.dart';
import '../../theme/app_theme.dart';
import '../../widgets/luxury_effects.dart';
import '../home/food_detail_sheet.dart';

class FavoritesScreen extends StatelessWidget {
  final FavoritePresenter favoritePresenter;
  final HomePresenter homePresenter;
  final VoidCallback onJumpToHome;

  const FavoritesScreen({
    super.key,
    required this.favoritePresenter,
    required this.homePresenter,
    required this.onJumpToHome,
  });

  void _openFoodDetail(BuildContext context, FoodItem food) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FoodDetailSheet(
        food: food,
        isFavorite: favoritePresenter.isFavorite(food.id),
        onToggleFavorite: () => favoritePresenter.toggleFavorite(food.id),
        onAddToCombined: (grams, method) {
          homePresenter.addIngredientToPlate(
            food: food,
            grams: grams,
            method: method,
          );
          onJumpToHome();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: favoritePresenter,
      builder: (context, _) {
        final favFoods = favoritePresenter.favoriteFoods;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Makanan Favorit'),
          ),
          body: favoritePresenter.isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppTheme.primaryOrange,
                  ),
                )
              : favFoods.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(28),
                        child: Text(
                          'Belum ada makanan favorit. Ketuk ikon hati pada makanan di Home atau Riwayat untuk menyimpannya di sini.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            height: 1.5,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                      itemCount: favFoods.length,
                      itemBuilder: (context, index) {
                        final food = favFoods[index];
                        return RevealAnimation(
                          delayMs: 40 * index,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: LuxuryTapCard(
                              onTap: () => _openFoodDetail(context, food),
                              padding: const EdgeInsets.all(12),
                              borderRadius: 18,
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Image.asset(
                                      FoodAssets.imageForFood(food),
                                      width: 62,
                                      height: 62,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          food.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15,
                                            color: AppTheme.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${food.origin.label} • ${food.per100g.calories.round()} kkal/100g • P ${food.per100g.proteinG}g',
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: AppTheme.textSecondary,
                                            fontFeatures: [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Hapus dari Favorit',
                                    icon: const Icon(
                                      Icons.favorite,
                                      color: AppTheme.primaryOrange,
                                    ),
                                    onPressed: () => favoritePresenter
                                        .toggleFavorite(food.id),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
        );
      },
    );
  }
}
