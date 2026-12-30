enum Gender {
  male('Laki-laki'),
  female('Perempuan');

  final String label;
  const Gender(this.label);
}

enum WeightStatus {
  underweight('Berat Badan Kurang'),
  ideal('Berat Badan Ideal'),
  overweight('Berat Badan Berlebih'),
  obese('Obesitas');

  final String label;
  const WeightStatus(this.label);

  bool get needsDietAdvice =>
      this == WeightStatus.overweight || this == WeightStatus.obese;
}

class UserProfile {
  final Gender gender;
  final double weightKg;
  final double heightCm;
  final int ageYears;

  const UserProfile({
    required this.gender,
    required this.weightKg,
    required this.heightCm,
    required this.ageYears,
  });

  UserProfile copyWith({
    Gender? gender,
    double? weightKg,
    double? heightCm,
    int? ageYears,
  }) {
    return UserProfile(
      gender: gender ?? this.gender,
      weightKg: weightKg ?? this.weightKg,
      heightCm: heightCm ?? this.heightCm,
      ageYears: ageYears ?? this.ageYears,
    );
  }

  Map<String, dynamic> toJson() => {
        'gender': gender.name,
        'weightKg': weightKg,
        'heightCm': heightCm,
        'ageYears': ageYears,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      gender: Gender.values.firstWhere(
        (g) => g.name == json['gender'],
        orElse: () => Gender.male,
      ),
      weightKg: (json['weightKg'] as num).toDouble(),
      heightCm: (json['heightCm'] as num).toDouble(),
      ageYears: (json['ageYears'] as num).toInt(),
    );
  }
}

class HealthAssessment {
  final double bmi;
  final WeightStatus status;
  final double idealWeightMinKg;
  final double idealWeightMaxKg;
  final double idealWeightTargetKg;
  final double dailyCalorieTarget;
  final String summaryAdvice;
  final List<String> recommendedFoods;
  final List<String> restrictedFoods;

  const HealthAssessment({
    required this.bmi,
    required this.status,
    required this.idealWeightMinKg,
    required this.idealWeightMaxKg,
    required this.idealWeightTargetKg,
    required this.dailyCalorieTarget,
    required this.summaryAdvice,
    required this.recommendedFoods,
    required this.restrictedFoods,
  });
}
