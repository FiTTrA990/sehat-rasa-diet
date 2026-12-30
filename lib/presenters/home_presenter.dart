import 'package:flutter/foundation.dart';
import '../data/food_database.dart';
import '../data/motivation_quotes.dart';
import '../models/food_item.dart';
import '../models/meal_entry.dart';
import '../models/user_profile.dart';
import '../services/health_calculator.dart';
import '../services/nutrition_calculator.dart';
import '../services/storage_service.dart';

class HomePresenter extends ChangeNotifier {
  final StorageService _storage;
  UserProfile _profile;
  late HealthAssessment _assessment;

  String _searchQuery = '';
  FoodCategory? _selectedCategory;
  FoodOrigin? _selectedOrigin;
  bool _onlyAllowed = false;

  final List<MealIngredient> _combinedPlate = [];
  List<FoodItem> _customFoods = [];
  int _waterGlasses = 0;
  int _quoteIndex = 0;

  HomePresenter(this._storage, this._profile) {
    _assessment = HealthCalculator.assess(_profile);
    _quoteIndex = DateTime.now().day % MotivationQuotes.dailyQuotes.length;
  }

  UserProfile get profile => _profile;
  HealthAssessment get assessment => _assessment;
  String get currentMotivation => MotivationQuotes.dailyQuotes[_quoteIndex];

  String get searchQuery => _searchQuery;
  FoodCategory? get selectedCategory => _selectedCategory;
  FoodOrigin? get selectedOrigin => _selectedOrigin;
  bool get onlyAllowed => _onlyAllowed;

  List<FoodItem> get customFoods => List.unmodifiable(_customFoods);
  List<FoodItem> get allFoods => [..._customFoods, ...FoodDatabase.items];
  int get waterGlasses => _waterGlasses;
  static const int waterTarget = 8;

  List<MealIngredient> get combinedPlate => List.unmodifiable(_combinedPlate);
  NutritionInfo get combinedTotal =>
      NutritionCalculator.combineIngredients(_combinedPlate);

  Future<void> loadLocalExtras() async {
    _customFoods = await _storage.loadCustomFoods();
    _waterGlasses = await _storage.loadTodayWaterGlasses();
    notifyListeners();
  }

  Future<void> incrementWater() async {
    if (_waterGlasses >= 20) return;
    _waterGlasses++;
    await _storage.saveTodayWaterGlasses(_waterGlasses);
    notifyListeners();
  }

  Future<void> decrementWater() async {
    if (_waterGlasses <= 0) return;
    _waterGlasses--;
    await _storage.saveTodayWaterGlasses(_waterGlasses);
    notifyListeners();
  }

  Future<void> addCustomFood(FoodItem food) async {
    _customFoods = [food, ..._customFoods];
    await _storage.saveCustomFoods(_customFoods);
    notifyListeners();
  }

  Future<void> removeCustomFood(String id) async {
    _customFoods = _customFoods.where((f) => f.id != id).toList();
    await _storage.saveCustomFoods(_customFoods);
    notifyListeners();
  }

  void updateProfile(UserProfile profile) {
    _profile = profile;
    _assessment = HealthCalculator.assess(profile);
    notifyListeners();
  }

  void nextMotivation() {
    _quoteIndex = (_quoteIndex + 1) % MotivationQuotes.dailyQuotes.length;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectCategory(FoodCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void selectOrigin(FoodOrigin? origin) {
    _selectedOrigin = origin;
    notifyListeners();
  }

  void toggleOnlyAllowed(bool value) {
    _onlyAllowed = value;
    notifyListeners();
  }

  List<FoodItem> get filteredFoods {
    final q = _searchQuery.trim().toLowerCase();
    return allFoods.where((food) {
      if (q.isNotEmpty && !food.name.toLowerCase().contains(q)) {
        return false;
      }
      if (_selectedCategory != null &&
          !food.categories.contains(_selectedCategory)) {
        return false;
      }
      if (_selectedOrigin != null && food.origin != _selectedOrigin) {
        return false;
      }
      if (_onlyAllowed && !food.isAllowedForDiet) {
        return false;
      }
      return true;
    }).toList();
  }

  void addIngredientToPlate({
    required FoodItem food,
    required double grams,
    required CookingMethod method,
  }) {
    final nutrition = NutritionCalculator.calculateForFood(
      food: food,
      grams: grams,
      method: method,
    );
    _combinedPlate.add(
      MealIngredient(
        food: food,
        grams: grams,
        method: method,
        calculatedNutrition: nutrition,
      ),
    );
    notifyListeners();
  }

  void loadIngredientsFromHistory(List<MealIngredient> ingredients) {
    _combinedPlate
      ..clear()
      ..addAll(ingredients);
    notifyListeners();
  }

  void removeIngredientAt(int index) {
    if (index >= 0 && index < _combinedPlate.length) {
      _combinedPlate.removeAt(index);
      notifyListeners();
    }
  }

  void clearPlate() {
    _combinedPlate.clear();
    notifyListeners();
  }

  MealHistoryEntry buildHistoryEntry(String customTitle) {
    final title = customTitle.trim().isEmpty
        ? _combinedPlate.map((e) => e.food.name.split(' ').first).join(' + ')
        : customTitle.trim();
    return MealHistoryEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      createdAt: DateTime.now(),
      ingredients: List<MealIngredient>.from(_combinedPlate),
      totalNutrition: combinedTotal,
    );
  }
}
