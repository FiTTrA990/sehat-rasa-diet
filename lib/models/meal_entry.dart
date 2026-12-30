import 'food_item.dart';

class MealIngredient {
  final FoodItem food;
  final double grams;
  final CookingMethod method;
  final NutritionInfo calculatedNutrition;

  const MealIngredient({
    required this.food,
    required this.grams,
    required this.method,
    required this.calculatedNutrition,
  });

  Map<String, dynamic> toJson() => {
        'foodId': food.id,
        'grams': grams,
        'method': method.name,
      };
}

class MealHistoryEntry {
  final String id;
  final String title;
  final DateTime createdAt;
  final List<MealIngredient> ingredients;
  final NutritionInfo totalNutrition;

  const MealHistoryEntry({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.ingredients,
    required this.totalNutrition,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
        'ingredients': ingredients.map((e) => e.toJson()).toList(),
      };
}
