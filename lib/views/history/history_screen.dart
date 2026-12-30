import 'package:flutter/material.dart';
import '../../data/food_assets.dart';
import '../../models/meal_entry.dart';
import '../../presenters/favorite_presenter.dart';
import '../../presenters/history_presenter.dart';
import '../../theme/app_theme.dart';
import '../../widgets/luxury_effects.dart';

class HistoryScreen extends StatelessWidget {
  final HistoryPresenter historyPresenter;
  final FavoritePresenter favoritePresenter;
  final void Function(MealHistoryEntry entry) onReuseMeal;

  const HistoryScreen({
    super.key,
    required this.historyPresenter,
    required this.favoritePresenter,
    required this.onReuseMeal,
  });

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/${dt.year} $h:$min';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([historyPresenter, favoritePresenter]),
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Riwayat Makanan'),
          ),
          body: historyPresenter.isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppTheme.primaryOrange,
                  ),
                )
              : historyPresenter.entries.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(28),
                        child: Text(
                          'Belum ada riwayat makanan. Pilih dan gabungkan makanan di menu Home lalu simpan agar mudah dilihat kembali.',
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
                      itemCount: historyPresenter.entries.length,
                      itemBuilder: (context, index) {
                        final entry = historyPresenter.entries[index];
                        final total = entry.totalNutrition;
                        return RevealAnimation(
                          delayMs: 40 * index,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: LuxuryTapCard(
                              padding: const EdgeInsets.all(18),
                              borderRadius: 18,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          entry.title,
                                          style: const TextStyle(
                                            fontSize: 16.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.textPrimary,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Hapus riwayat',
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: AppTheme.textSecondary,
                                        ),
                                        onPressed: () => historyPresenter
                                            .removeEntry(entry.id),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    _formatDate(entry.createdAt),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppTheme.softPeach,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      'Total: ${total.calories.toStringAsFixed(1)} kkal • P ${total.proteinG.toStringAsFixed(1)}g • L ${total.fatG.toStringAsFixed(1)}g • K ${total.carbsG.toStringAsFixed(1)}g',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.primaryOrange,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'Komposisi (ketuk hati untuk memfavoritkan):',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  ...entry.ingredients.map((ing) {
                                    final isFav = favoritePresenter
                                        .isFavorite(ing.food.id);
                                    return ListTile(
                                      dense: true,
                                      contentPadding: EdgeInsets.zero,
                                      leading: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.asset(
                                          FoodAssets.imageForFood(ing.food),
                                          width: 38,
                                          height: 38,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      title: Text(
                                        '${ing.food.name} (${ing.grams.toStringAsFixed(0)}g, ${ing.method.label})',
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      trailing: IconButton(
                                        tooltip: isFav
                                            ? 'Sudah di Favorit'
                                            : 'Favoritkan makanan',
                                        icon: Icon(
                                          isFav
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: isFav
                                              ? AppTheme.primaryOrange
                                              : AppTheme.textSecondary,
                                          size: 20,
                                        ),
                                        onPressed: () => favoritePresenter
                                            .toggleFavorite(ing.food.id),
                                      ),
                                    );
                                  }),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      onPressed: () => onReuseMeal(entry),
                                      icon: const Icon(Icons.replay_rounded,
                                          size: 18),
                                      label: const Text('Pakai Lagi Menu Ini'),
                                    ),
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
