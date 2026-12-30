import 'package:flutter/foundation.dart';
import '../data/food_database.dart';
import '../models/food_item.dart';
import '../services/storage_service.dart';

class FavoritePresenter extends ChangeNotifier {
  final StorageService _storage;
  Set<String> _favoriteIds = {};
  List<FoodItem> _customFoods = [];
  bool _isLoading = true;

  FavoritePresenter(this._storage);

  bool get isLoading => _isLoading;
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);

  void syncCustomFoods(List<FoodItem> foods) {
    _customFoods = foods;
    notifyListeners();
  }

  List<FoodItem> get favoriteFoods => [..._customFoods, ...FoodDatabase.items]
      .where((item) => _favoriteIds.contains(item.id))
      .toList();

  bool isFavorite(String foodId) => _favoriteIds.contains(foodId);

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    _favoriteIds = await _storage.loadFavoriteFoodIds();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> toggleFavorite(String foodId) async {
    final updated = Set<String>.from(_favoriteIds);
    if (updated.contains(foodId)) {
      updated.remove(foodId);
    } else {
      updated.add(foodId);
    }
    _favoriteIds = updated;
    await _storage.saveFavoriteFoodIds(_favoriteIds);
    notifyListeners();
  }
}
