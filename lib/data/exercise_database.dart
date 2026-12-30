import '../models/exercise_item.dart';

class ExerciseDatabase {
  static const List<ExerciseItem> items = [
    ExerciseItem(
      id: 'brisk_walk',
      name: 'Jalan Cepat (Brisk Walking)',
      duration: '30 - 45 menit',
      estimatedCaloriesBurned: 180,
      intensity: ExerciseIntensity.low,
      recommendedForOverweight: true,
      description:
          'Aktivitas kardio paling aman untuk memulai penurunan berat badan tanpa membebani lutut.',
      safetyTip: 'Gunakan sepatu olahraga yang empuk dan jaga postur tegak.',
    ),
    ExerciseItem(
      id: 'swimming',
      name: 'Berenang atau Jalan di Air',
      duration: '30 menit',
      estimatedCaloriesBurned: 240,
      intensity: ExerciseIntensity.low,
      recommendedForOverweight: true,
      description:
          'Melatih seluruh otot tubuh sementara daya apung air mengurangi tekanan pada sendi.',
      safetyTip: 'Lakukan pemanasan 5 menit sebelum masuk ke kolam.',
    ),
    ExerciseItem(
      id: 'stationary_bike',
      name: 'Sepeda Statis / Bersepeda Santai',
      duration: '30 menit',
      estimatedCaloriesBurned: 210,
      intensity: ExerciseIntensity.moderate,
      recommendedForOverweight: true,
      description:
          'Efektif membakar kalori dan meningkatkan kebugaran jantung dengan beban lutut minimal.',
      safetyTip: 'Atur tinggi sadel sejajar pinggul agar lutut tidak nyeri.',
    ),
    ExerciseItem(
      id: 'low_impact_aerobics',
      name: 'Senam Low-Impact (Tanpa Lompatan)',
      duration: '25 menit',
      estimatedCaloriesBurned: 165,
      intensity: ExerciseIntensity.low,
      recommendedForOverweight: true,
      description:
          'Gerakan ritmis untuk membakar lemak dan melancarkan peredaran darah di rumah.',
      safetyTip: 'Hindari gerakan melompat jika berat badan masih di atas ideal.',
    ),
    ExerciseItem(
      id: 'bodyweight_strength',
      name: 'Latihan Kekuatan Dasar (Wall Push-up & Squat Kursi)',
      duration: '20 menit',
      estimatedCaloriesBurned: 130,
      intensity: ExerciseIntensity.moderate,
      recommendedForOverweight: true,
      description:
          'Mempertahankan massa otot selama defisit kalori agar metabolisme tetap aktif.',
      safetyTip: 'Fokus pada kontrol napas dan gerakan perlahan 2-3 set.',
    ),
    ExerciseItem(
      id: 'jogging_intervals',
      name: 'Jogging Ringan / Interval Lari',
      duration: '25 - 30 menit',
      estimatedCaloriesBurned: 270,
      intensity: ExerciseIntensity.high,
      recommendedForOverweight: false,
      description:
          'Membakar kalori lebih cepat untuk pengguna dengan berat badan ideal atau kebugaran terlatih.',
      safetyTip: 'Hentikan jika terasa nyeri pada pergelangan kaki atau lutut.',
    ),
  ];
}
