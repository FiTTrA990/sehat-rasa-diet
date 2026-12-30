import 'dart:math';
import '../models/user_profile.dart';

class HealthCalculator {
  static HealthAssessment assess(UserProfile profile) {
    final heightM = profile.heightCm / 100.0;
    final bmi = profile.weightKg / pow(heightM, 2);

    final WeightStatus status;
    if (bmi < 18.5) {
      status = WeightStatus.underweight;
    } else if (bmi < 25.0) {
      status = WeightStatus.ideal;
    } else if (bmi < 30.0) {
      status = WeightStatus.overweight;
    } else {
      status = WeightStatus.obese;
    }

    // Rentang berat badan ideal berbasis IMT sehat (18.5 - 24.9)
    // serta target Broca yang disesuaikan gender dan usia.
    final minIdeal = 18.5 * pow(heightM, 2);
    final maxIdeal = 24.9 * pow(heightM, 2);

    final double brocaBase = profile.heightCm - 100;
    final double brocaFactor = profile.gender == Gender.male ? 0.90 : 0.85;
    final double ageAdjustment = profile.ageYears >= 40 ? 1.03 : 1.0;
    final double targetIdeal = (brocaBase * brocaFactor * ageAdjustment)
        .clamp(minIdeal, maxIdeal);

    // BMR Mifflin-St Jeor
    final double bmr = profile.gender == Gender.male
        ? (10 * profile.weightKg) +
            (6.25 * profile.heightCm) -
            (5 * profile.ageYears) +
            5
        : (10 * profile.weightKg) +
            (6.25 * profile.heightCm) -
            (5 * profile.ageYears) -
            161;

    // Faktor aktivitas ringan-sedang (1.375)
    final double maintenanceCalories = bmr * 1.375;
    final double targetCalories;
    if (status.needsDietAdvice) {
      targetCalories = max(1200, maintenanceCalories - 450);
    } else if (status == WeightStatus.underweight) {
      targetCalories = maintenanceCalories + 300;
    } else {
      targetCalories = maintenanceCalories;
    }

    final String advice;
    if (status == WeightStatus.overweight || status == WeightStatus.obese) {
      final excess = (profile.weightKg - targetIdeal).clamp(0, 200);
      advice =
          'Berat badanmu berlebih sekitar ${excess.toStringAsFixed(1)} kg dari target ideal (${targetIdeal.toStringAsFixed(1)} kg). '
          'Fokus pada defisit kalori aman (~${targetCalories.round()} kkal/hari), perbanyak protein tanpa lemak dan serat, serta lakukan olahraga ramah sendi secara rutin.';
    } else if (status == WeightStatus.underweight) {
      advice =
          'Berat badanmu masih di bawah rentang ideal. Tingkatkan asupan protein dan karbohidrat kompleks padat gizi hingga mencapai target ${targetIdeal.toStringAsFixed(1)} kg.';
    } else {
      advice =
          'Berat badanmu berada di rentang ideal! Pertahankan pola makan seimbang sekitar ${targetCalories.round()} kkal/hari dengan variasi protein, sayur, dan buah.';
    }

    return HealthAssessment(
      bmi: bmi,
      status: status,
      idealWeightMinKg: minIdeal,
      idealWeightMaxKg: maxIdeal,
      idealWeightTargetKg: targetIdeal,
      dailyCalorieTarget: targetCalories,
      summaryAdvice: advice,
      recommendedFoods: status.needsDietAdvice
          ? const [
              'Dada ayam tanpa kulit (kukus, rebus, atau bakar)',
              'Ikan tuna, salmon, atau udang (pepes atau panggang)',
              'Tempe, tahu, dan edamame sebagai protein nabati',
              'Brokoli, bayam, dan rumput laut untuk serat tinggi',
              'Ubi jalar atau beras merah sebagai karbohidrat kompleks',
            ]
          : const [
              'Protein seimbang dari dada ayam, telur, ikan, dan tempe',
              'Karbohidrat kompleks seperti beras merah dan ubi jalar',
              'Sayur hijau dan buah segar setiap waktu makan',
            ],
      restrictedFoods: status.needsDietAdvice
          ? const [
              'Gorengan tepung dan makanan yang direndam minyak (deep fried)',
              'Minuman bersoda, teh kemasan, dan sirup manis',
              'Sosis dan daging olahan tinggi natrium serta lemak jenuh',
            ]
          : const [
              'Batasi gula tambahan dan minuman manis berkalori tinggi',
              'Kurangi makanan olahan tinggi natrium',
            ],
    );
  }
}
