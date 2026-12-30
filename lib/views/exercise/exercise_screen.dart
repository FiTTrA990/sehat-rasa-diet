import 'package:flutter/material.dart';
import '../../data/food_assets.dart';
import '../../presenters/exercise_presenter.dart';
import '../../theme/app_theme.dart';
import '../../widgets/luxury_effects.dart';

class ExerciseScreen extends StatelessWidget {
  final ExercisePresenter presenter;

  const ExerciseScreen({super.key, required this.presenter});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: presenter,
      builder: (context, _) {
        final exercises = presenter.recommendedExercises;
        final isOverweight = presenter.isOverweight;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Olahraga Disarankan'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
            children: [
              RevealAnimation(
                delayMs: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: SizedBox(
                    height: 175,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          FoodAssets.exerciseBanner,
                          fit: BoxFit.cover,
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.12),
                                const Color(0xFF2B1306).withValues(alpha: 0.85),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              GlassBadge(
                                child: Text(
                                  isOverweight
                                      ? 'PRIORITAS RAMAH SENDI'
                                      : 'AKTIVITAS HARIAN',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    letterSpacing: 1.2,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                isOverweight
                                    ? 'Gerakan low-impact aman untuk lutut dan efektif membakar lemak.'
                                    : 'Jaga metabolisme & massa otot di berat ideal (${presenter.assessment.idealWeightTargetKg.toStringAsFixed(1)} kg).',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  height: 1.4,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              ...List.generate(exercises.length, (index) {
                final ex = exercises[index];
                return RevealAnimation(
                  delayMs: 60 * index,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: LuxuryTapCard(
                      padding: const EdgeInsets.all(18),
                      borderRadius: 18,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  ex.name,
                                  style: const TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ),
                              if (ex.recommendedForOverweight)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.softPeach,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'Ramah BB Berlebih',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.primaryOrange,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${ex.duration} • ~${ex.estimatedCaloriesBurned} kkal • ${ex.intensity.label}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.primaryOrange,
                              fontWeight: FontWeight.w600,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            ex.description,
                            style: const TextStyle(
                              fontSize: 13.5,
                              height: 1.48,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: AppTheme.background,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Tips Aman: ${ex.safetyTip}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
