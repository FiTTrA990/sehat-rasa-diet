import 'package:flutter_test/flutter_test.dart';
import 'package:sehat_rasa_diet/data/food_database.dart';
import 'package:sehat_rasa_diet/models/food_item.dart';
import 'package:sehat_rasa_diet/models/meal_entry.dart';
import 'package:sehat_rasa_diet/models/user_profile.dart';
import 'package:sehat_rasa_diet/services/health_calculator.dart';
import 'package:sehat_rasa_diet/services/nutrition_calculator.dart';

void main() {
  group('NutritionCalculator', () {
    test('Menghitung 1 gram daging ayam bagian dada (dikukus)', () {
      final chicken = FoodDatabase.findById('chicken_breast')!;
      final result = NutritionCalculator.calculateForFood(
        food: chicken,
        grams: 1,
        method: CookingMethod.steamed,
      );

      expect(result.calories, closeTo(1.65, 0.01));
      expect(result.proteinG, closeTo(0.31, 0.01));
      expect(result.fatG, closeTo(0.035, 0.01));
    });

    test('Metode digoreng meningkatkan kalori dan lemak dibanding dikukus', () {
      final tempeh = FoodDatabase.findById('tempeh')!;
      final steamed = NutritionCalculator.calculateForFood(
        food: tempeh,
        grams: 100,
        method: CookingMethod.steamed,
      );
      final fried = NutritionCalculator.calculateForFood(
        food: tempeh,
        grams: 100,
        method: CookingMethod.fried,
      );

      expect(fried.calories, greaterThan(steamed.calories));
      expect(fried.fatG, greaterThan(steamed.fatG));
    });

    test('Menggabungkan beberapa makanan menjumlahkan karbo, protein, dan lemak', () {
      final chicken = FoodDatabase.findById('chicken_breast')!;
      final rice = FoodDatabase.findById('brown_rice')!;

      final ing1 = MealIngredient(
        food: chicken,
        grams: 100,
        method: CookingMethod.grilled,
        calculatedNutrition: NutritionCalculator.calculateForFood(
          food: chicken,
          grams: 100,
          method: CookingMethod.grilled,
        ),
      );
      final ing2 = MealIngredient(
        food: rice,
        grams: 100,
        method: CookingMethod.steamed,
        calculatedNutrition: NutritionCalculator.calculateForFood(
          food: rice,
          grams: 100,
          method: CookingMethod.steamed,
        ),
      );

      final combined = NutritionCalculator.combineIngredients([ing1, ing2]);
      expect(combined.proteinG, closeTo(33.6, 0.1));
      expect(combined.carbsG, closeTo(23.5, 0.1));
    });
  });

  group('HealthCalculator', () {
    test('Mendeteksi berat badan berlebih dan memberi saran diet', () {
      const profile = UserProfile(
        gender: Gender.male,
        weightKg: 90,
        heightCm: 170,
        ageYears: 30,
      );

      final assessment = HealthCalculator.assess(profile);
      expect(assessment.status.needsDietAdvice, isTrue);
      expect(assessment.recommendedFoods, isNotEmpty);
      expect(assessment.restrictedFoods, isNotEmpty);
    });
  });
}
