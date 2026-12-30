import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/food_database.dart';
import '../models/food_item.dart';
import '../models/meal_entry.dart';
import '../models/tracking_models.dart';
import '../models/user_profile.dart';
import 'nutrition_calculator.dart';

class StorageService {
  static const _profileKey = 'user_profile_v1';
  static const _historyKey = 'meal_history_v1';
  static const _favoriteFoodIdsKey = 'favorite_food_ids_v1';
  static const _customFoodsKey = 'custom_foods_v1';
  static const _weightLogsKey = 'weight_logs_v1';
  static const _waterDateKey = 'water_date_v1';
  static const _waterCountKey = 'water_count_v1';
  static const _reminderKey = 'reminder_settings_v1';

  Future<UserProfile?> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  Future<void> clearProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_profileKey);
  }

  Future<List<FoodItem>> loadCustomFoods() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_customFoodsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => FoodItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCustomFoods(List<FoodItem> foods) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _customFoodsKey,
      jsonEncode(foods.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<MealHistoryEntry>> loadHistory({
    List<FoodItem> customFoods = const [],
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_historyKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final entries = <MealHistoryEntry>[];
      for (final item in list) {
        final map = item as Map<String, dynamic>;
        final rawIngredients = map['ingredients'] as List<dynamic>;
        final ingredients = <MealIngredient>[];
        for (final ing in rawIngredients) {
          final ingMap = ing as Map<String, dynamic>;
          final foodId = ingMap['foodId'] as String;
          FoodItem? food = FoodDatabase.findById(foodId);
          food ??= customFoods.cast<FoodItem?>().firstWhere(
                (f) => f?.id == foodId,
                orElse: () => null,
              );
          if (food == null) continue;
          final grams = (ingMap['grams'] as num).toDouble();
          final method = CookingMethod.values.firstWhere(
            (m) => m.name == ingMap['method'],
            orElse: () => CookingMethod.steamed,
          );
          ingredients.add(
            MealIngredient(
              food: food,
              grams: grams,
              method: method,
              calculatedNutrition: NutritionCalculator.calculateForFood(
                food: food,
                grams: grams,
                method: method,
              ),
            ),
          );
        }
        if (ingredients.isNotEmpty) {
          entries.add(
            MealHistoryEntry(
              id: map['id'] as String,
              title: map['title'] as String,
              createdAt: DateTime.parse(map['createdAt'] as String),
              ingredients: ingredients,
              totalNutrition:
                  NutritionCalculator.combineIngredients(ingredients),
            ),
          );
        }
      }
      return entries;
    } catch (_) {
      return [];
    }
  }

  Future<void> saveHistory(List<MealHistoryEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _historyKey,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }

  Future<Set<String>> loadFavoriteFoodIds() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_favoriteFoodIdsKey) ?? [];
    return list.toSet();
  }

  Future<void> saveFavoriteFoodIds(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoriteFoodIdsKey, ids.toList());
  }

  Future<List<WeightLogEntry>> loadWeightLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_weightLogsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => WeightLogEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveWeightLogs(List<WeightLogEntry> logs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _weightLogsKey,
      jsonEncode(logs.map((e) => e.toJson()).toList()),
    );
  }

  Future<int> loadTodayWaterGlasses() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayKey();
    final savedDate = prefs.getString(_waterDateKey);
    if (savedDate != today) {
      return 0;
    }
    return prefs.getInt(_waterCountKey) ?? 0;
  }

  Future<void> saveTodayWaterGlasses(int glasses) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_waterDateKey, _todayKey());
    await prefs.setInt(_waterCountKey, glasses);
  }

  Future<ReminderSettings> loadReminderSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_reminderKey);
    if (raw == null || raw.isEmpty) return const ReminderSettings();
    try {
      return ReminderSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const ReminderSettings();
    }
  }

  Future<void> saveReminderSettings(ReminderSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_reminderKey, jsonEncode(settings.toJson()));
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }
}
