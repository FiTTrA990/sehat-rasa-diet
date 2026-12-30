import '../models/food_item.dart';

class FoodAssets {
  static const String heroWellness = 'assets/images/hero_wellness.jpg';
  static const String exerciseBanner = 'assets/images/exercise_banner.jpg';
  static const String protein = 'assets/images/food_protein.jpg';
  static const String vegan = 'assets/images/food_vegan.jpg';
  static const String seafood = 'assets/images/food_seafood.jpg';
  static const String snack = 'assets/images/food_snack.jpg';

  static String imageForFood(FoodItem food) {
    if (food.origin == FoodOrigin.seaAnimal ||
        food.origin == FoodOrigin.seaPlant) {
      return seafood;
    }
    if (food.origin == FoodOrigin.landAnimal) {
      return protein;
    }
    if (food.categories.contains(FoodCategory.carb) ||
        food.categories.contains(FoodCategory.snack)) {
      return snack;
    }
    return vegan;
  }
}
