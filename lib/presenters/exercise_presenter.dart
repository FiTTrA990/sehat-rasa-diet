import 'package:flutter/foundation.dart';
import '../data/exercise_database.dart';
import '../models/exercise_item.dart';
import '../models/user_profile.dart';
import '../services/health_calculator.dart';

class ExercisePresenter extends ChangeNotifier {
  UserProfile _profile;
  late HealthAssessment _assessment;

  ExercisePresenter(this._profile) {
    _assessment = HealthCalculator.assess(_profile);
  }

  HealthAssessment get assessment => _assessment;
  bool get isOverweight => _assessment.status.needsDietAdvice;

  void updateProfile(UserProfile profile) {
    _profile = profile;
    _assessment = HealthCalculator.assess(profile);
    notifyListeners();
  }

  List<ExerciseItem> get recommendedExercises {
    if (isOverweight) {
      // Prioritaskan olahraga ramah sendi untuk berat badan berlebih
      final friendly = ExerciseDatabase.items
          .where((e) => e.recommendedForOverweight)
          .toList();
      final others = ExerciseDatabase.items
          .where((e) => !e.recommendedForOverweight)
          .toList();
      return [...friendly, ...others];
    }
    return ExerciseDatabase.items;
  }
}
