import '../models/food_item.dart';
import '../models/meal_entry.dart';

class NutritionCalculator {
  /// Menghitung nutrisi berdasarkan berat (gram) dan metode pengolahan.
  /// Contoh: 1 gram daging ayam bagian dada (dikukus/mentah/digoreng).
  static NutritionInfo calculateForFood({
    required FoodItem food,
    required double grams,
    required CookingMethod method,
  }) {
    if (grams <= 0) return NutritionInfo.zero;
    final ratio = grams / 100.0;
    final base = food.per100g;

    return NutritionInfo(
      calories: base.calories * ratio * method.calorieFactor,
      proteinG: base.proteinG * ratio * method.proteinFactor,
      fatG: base.fatG * ratio * method.fatFactor,
      carbsG: base.carbsG * ratio * method.carbFactor,
      fiberG: base.fiberG * ratio,
      micros: base.micros.scale(
        ratio,
        vitaminRetention: method.vitaminRetention,
      ),
    );
  }

  /// Menggabungkan beberapa bahan makanan menjadi satu total nutrisi.
  static NutritionInfo combineIngredients(List<MealIngredient> ingredients) {
    var total = NutritionInfo.zero;
    for (final item in ingredients) {
      total = total + item.calculatedNutrition;
    }
    return total;
  }
}
