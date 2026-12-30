enum ExerciseIntensity {
  low('Ringan (Ramah Sendi)'),
  moderate('Sedang'),
  high('Tinggi');

  final String label;
  const ExerciseIntensity(this.label);
}

class ExerciseItem {
  final String id;
  final String name;
  final String duration;
  final int estimatedCaloriesBurned;
  final ExerciseIntensity intensity;
  final bool recommendedForOverweight;
  final String description;
  final String safetyTip;

  const ExerciseItem({
    required this.id,
    required this.name,
    required this.duration,
    required this.estimatedCaloriesBurned,
    required this.intensity,
    required this.recommendedForOverweight,
    required this.description,
    required this.safetyTip,
  });
}
