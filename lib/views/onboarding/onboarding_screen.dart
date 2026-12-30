import 'package:flutter/material.dart';
import '../../data/food_assets.dart';
import '../../models/user_profile.dart';
import '../../presenters/onboarding_presenter.dart';
import '../../services/storage_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/luxury_effects.dart';

class OnboardingScreen extends StatefulWidget {
  final StorageService storage;
  final void Function(UserProfile profile) onCompleted;

  const OnboardingScreen({
    super.key,
    required this.storage,
    required this.onCompleted,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final OnboardingPresenter _presenter;
  late final TextEditingController _weightController;
  late final TextEditingController _heightController;
  late final TextEditingController _ageController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _presenter = OnboardingPresenter(widget.storage);
    _weightController = TextEditingController(
      text: _presenter.weightKg.toStringAsFixed(0),
    );
    _heightController = TextEditingController(
      text: _presenter.heightCm.toStringAsFixed(0),
    );
    _ageController = TextEditingController(
      text: _presenter.ageYears.toString(),
    );
  }

  @override
  void dispose() {
    _presenter.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _handleNext() async {
    if (_presenter.step == 1) {
      final parsed = double.tryParse(_weightController.text.replaceAll(',', '.'));
      if (parsed != null) _presenter.setWeight(parsed);
    } else if (_presenter.step == 2) {
      final parsed = double.tryParse(_heightController.text.replaceAll(',', '.'));
      if (parsed != null) _presenter.setHeight(parsed);
    } else if (_presenter.step == 3) {
      final parsed = int.tryParse(_ageController.text);
      if (parsed != null) _presenter.setAge(parsed);
      setState(() => _isSaving = true);
      final profile = await _presenter.submit();
      if (!mounted) return;
      setState(() => _isSaving = false);
      if (profile != null) {
        widget.onCompleted(profile);
      }
      return;
    }
    _presenter.nextStep();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _presenter,
      builder: (context, _) {
        final step = _presenter.step;
        return LuxuryBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AppTheme.primaryOrange,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'SehatRasa',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.borderHairline),
                        ),
                        child: Text(
                          'Langkah ${step + 1} dari 4',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: List.generate(4, (index) {
                      final active = index <= step;
                      return Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOutCubic,
                          height: 4,
                          margin: EdgeInsets.only(right: index < 3 ? 6 : 0),
                          decoration: BoxDecoration(
                            color: active
                                ? AppTheme.primaryOrange
                                : AppTheme.borderHairline,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, anim) {
                        return FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.04, 0),
                              end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
                        );
                      },
                      child: SingleChildScrollView(
                        key: ValueKey(step),
                        child: _buildStepContent(step),
                      ),
                    ),
                  ),
                  if (_presenter.errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.dangerBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.dangerRed),
                      ),
                      child: Text(
                        _presenter.errorMessage!,
                        style: const TextStyle(
                          color: AppTheme.dangerRed,
                          fontWeight: FontWeight.w500,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    children: [
                      if (step > 0) ...[
                        Expanded(
                          child: OutlinedButton(
                            onPressed:
                                _isSaving ? null : _presenter.previousStep,
                            child: const Text('Kembali'),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _handleNext,
                          child: _isSaving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(step == 3 ? 'Mulai Diet Sehat' : 'Lanjut'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        );
      },
    );
  }

  Widget _buildStepContent(int step) {
    switch (step) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: 145,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      FoodAssets.heroWellness,
                      fit: BoxFit.cover,
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.08),
                            Colors.black.withValues(alpha: 0.58),
                          ],
                        ),
                      ),
                    ),
                    const Positioned(
                      left: 14,
                      bottom: 14,
                      child: GlassBadge(
                        child: Text(
                          'Personalisasi Diet & Nutrisi',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'PROFIL PERSONAL',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
                color: AppTheme.primaryOrange,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Pilih Gender Kamu',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.6,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Digunakan untuk menghitung kebutuhan kalori harian dan rentang berat badan ideal yang presisi.',
              style: TextStyle(
                color: AppTheme.textSecondary,
                height: 1.48,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 20),
            _GenderOptionCard(
              title: 'Laki-laki',
              subtitle: 'Perhitungan BMR dan rentang ideal pria',
              icon: Icons.male,
              selected: _presenter.selectedGender == Gender.male,
              onTap: () => _presenter.selectGender(Gender.male),
            ),
            const SizedBox(height: 12),
            _GenderOptionCard(
              title: 'Perempuan',
              subtitle: 'Perhitungan BMR dan rentang ideal wanita',
              icon: Icons.female,
              selected: _presenter.selectedGender == Gender.female,
              onTap: () => _presenter.selectGender(Gender.female),
            ),
          ],
        );
      case 1:
        return _NumericStepView(
          eyebrow: 'DATA TUBUH',
          title: 'Berapa Berat Badanmu?',
          subtitle: 'Masukkan berat badan saat ini dalam satuan kilogram (kg).',
          unit: 'kg',
          controller: _weightController,
          sliderValue: _presenter.weightKg.clamp(30, 180),
          min: 30,
          max: 180,
          onSliderChanged: (v) {
            _presenter.setWeight(v.roundToDouble());
            _weightController.text = v.round().toString();
          },
          onTextChanged: (v) {
            final parsed = double.tryParse(v.replaceAll(',', '.'));
            if (parsed != null) _presenter.setWeight(parsed);
          },
        );
      case 2:
        return _NumericStepView(
          eyebrow: 'DATA TUBUH',
          title: 'Berapa Tinggi Badanmu?',
          subtitle: 'Masukkan tinggi badan dalam satuan sentimeter (cm).',
          unit: 'cm',
          controller: _heightController,
          sliderValue: _presenter.heightCm.clamp(120, 210),
          min: 120,
          max: 210,
          onSliderChanged: (v) {
            _presenter.setHeight(v.roundToDouble());
            _heightController.text = v.round().toString();
          },
          onTextChanged: (v) {
            final parsed = double.tryParse(v.replaceAll(',', '.'));
            if (parsed != null) _presenter.setHeight(parsed);
          },
        );
      default:
        return _NumericStepView(
          eyebrow: 'TAHAP AKHIR',
          title: 'Berapa Usiamu Sekarang?',
          subtitle:
              'Usia membantu menyempurnakan kebutuhan metabolisme basal dan target berat ideal.',
          unit: 'tahun',
          controller: _ageController,
          sliderValue: _presenter.ageYears.toDouble().clamp(12, 85),
          min: 12,
          max: 85,
          onSliderChanged: (v) {
            _presenter.setAge(v.round());
            _ageController.text = v.round().toString();
          },
          onTextChanged: (v) {
            final parsed = int.tryParse(v);
            if (parsed != null) _presenter.setAge(parsed);
          },
        );
    }
  }
}

class _GenderOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _GenderOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LuxuryTapCard(
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      color: selected ? AppTheme.softPeach : AppTheme.surface,
      border: Border.all(
        color: selected ? AppTheme.primaryOrange : AppTheme.borderHairline,
        width: selected ? 1.8 : 1,
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: selected ? AppTheme.primaryOrange : AppTheme.softPeach,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: selected ? Colors.white : AppTheme.primaryOrange,
              size: 26,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            selected ? Icons.check_circle : Icons.circle_outlined,
            color: selected ? AppTheme.primaryOrange : AppTheme.borderHairline,
            size: 24,
          ),
        ],
      ),
    );
  }
}

class _NumericStepView extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;
  final String unit;
  final TextEditingController controller;
  final double sliderValue;
  final double min;
  final double max;
  final ValueChanged<double> onSliderChanged;
  final ValueChanged<String> onTextChanged;

  const _NumericStepView({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.unit,
    required this.controller,
    required this.sliderValue,
    required this.min,
    required this.max,
    required this.onSliderChanged,
    required this.onTextChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.4,
            color: AppTheme.primaryOrange,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            height: 1.5,
            fontSize: 14.5,
          ),
        ),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.borderHairline),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryOrange.withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                onChanged: onTextChanged,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.8,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
                decoration: InputDecoration(
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  suffixText: unit,
                  suffixStyle: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryOrange,
                  ),
                ),
              ),
              const Divider(),
              Slider(
                value: sliderValue,
                min: min,
                max: max,
                activeColor: AppTheme.primaryOrange,
                inactiveColor: AppTheme.softPeach,
                onChanged: onSliderChanged,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
