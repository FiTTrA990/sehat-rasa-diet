import 'package:flutter/material.dart';
import '../../data/food_assets.dart';
import '../../models/food_item.dart';
import '../../presenters/favorite_presenter.dart';
import '../../presenters/history_presenter.dart';
import '../../presenters/home_presenter.dart';
import '../../presenters/settings_presenter.dart';
import '../../theme/app_theme.dart';
import '../../widgets/luxury_effects.dart';
import 'custom_food_sheet.dart';
import 'food_detail_sheet.dart';

class HomeScreen extends StatefulWidget {
  final HomePresenter homePresenter;
  final HistoryPresenter historyPresenter;
  final FavoritePresenter favoritePresenter;
  final SettingsPresenter settingsPresenter;
  final VoidCallback onOpenExerciseTab;
  final VoidCallback onCustomFoodsChanged;

  const HomeScreen({
    super.key,
    required this.homePresenter,
    required this.historyPresenter,
    required this.favoritePresenter,
    required this.settingsPresenter,
    required this.onOpenExerciseTab,
    required this.onCustomFoodsChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _mealTitleController = TextEditingController();

  @override
  void dispose() {
    _mealTitleController.dispose();
    super.dispose();
  }

  Future<void> _saveCombinedMeal() async {
    if (widget.homePresenter.combinedPlate.isEmpty) return;
    final entry = widget.homePresenter.buildHistoryEntry(
      _mealTitleController.text,
    );
    await widget.historyPresenter.addEntry(entry);
    widget.homePresenter.clearPlate();
    _mealTitleController.clear();
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Menu gabungan disimpan ke Riwayat & Asupan Hari Ini!'),
      ),
    );
  }

  void _openCustomFoodSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => CustomFoodSheet(
        onSave: (food) async {
          await widget.homePresenter.addCustomFood(food);
          widget.onCustomFoodsChanged();
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('"${food.name}" berhasil ditambahkan!')),
          );
        },
      ),
    );
  }

  void _openFoodDetail(FoodItem food) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ListenableBuilder(
        listenable: widget.favoritePresenter,
        builder: (context, __) {
          return FoodDetailSheet(
            food: food,
            isFavorite: widget.favoritePresenter.isFavorite(food.id),
            onToggleFavorite: () =>
                widget.favoritePresenter.toggleFavorite(food.id),
            onAddToCombined: (grams, method) {
              widget.homePresenter.addIngredientToPlate(
                food: food,
                grams: grams,
                method: method,
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${food.name} ditambahkan ke Gabungan Menu.'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _openAdvancedFilters() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return ListenableBuilder(
          listenable: widget.homePresenter,
          builder: (context, _) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.borderHairline,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Filter Lanjutan',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          widget.homePresenter.selectOrigin(null);
                          widget.homePresenter.toggleOnlyAllowed(false);
                        },
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Asal Bahan Makanan',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Semua Asal'),
                        selected: widget.homePresenter.selectedOrigin == null,
                        onSelected: (_) =>
                            widget.homePresenter.selectOrigin(null),
                      ),
                      ...FoodOrigin.values.map((origin) {
                        return ChoiceChip(
                          label: Text(origin.label),
                          selected:
                              widget.homePresenter.selectedOrigin == origin,
                          onSelected: (_) =>
                              widget.homePresenter.selectOrigin(origin),
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: AppTheme.primaryOrange,
                    title: const Text(
                      'Sembunyikan makanan pantangan diet',
                      style: TextStyle(fontSize: 14),
                    ),
                    value: widget.homePresenter.onlyAllowed,
                    onChanged: widget.homePresenter.toggleOnlyAllowed,
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Terapkan Filter'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openCombinedSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return ListenableBuilder(
          listenable: widget.homePresenter,
          builder: (context, _) {
            final plate = widget.homePresenter.combinedPlate;
            final total = widget.homePresenter.combinedTotal;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                22,
                16,
                22,
                24 + MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.borderHairline,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Gabungan Menu Kamu',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (plate.isNotEmpty)
                        TextButton(
                          onPressed: () {
                            widget.homePresenter.clearPlate();
                            Navigator.of(context).pop();
                          },
                          child: const Text('Kosongkan'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.softPeach,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '${total.calories.toStringAsFixed(0)} kkal  •  Protein ${total.proteinG.toStringAsFixed(1)}g  •  Lemak ${total.fatG.toStringAsFixed(1)}g  •  Karbo ${total.carbsG.toStringAsFixed(1)}g',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                        color: AppTheme.primaryOrange,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 220),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: plate.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final ing = plate[i];
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            '${ing.food.name} (${ing.grams.toStringAsFixed(0)}g, ${ing.method.label})',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
                            ),
                          ),
                          subtitle: Text(
                            '${ing.calculatedNutrition.calories.toStringAsFixed(1)} kkal • P ${ing.calculatedNutrition.proteinG.toStringAsFixed(1)}g',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () =>
                                widget.homePresenter.removeIngredientAt(i),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _mealTitleController,
                    decoration: const InputDecoration(
                      hintText: 'Nama menu (misal: Makan Siang)',
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: plate.isEmpty ? null : _saveCombinedMeal,
                      icon: const Icon(Icons.bookmark_add_outlined),
                      label: const Text('Simpan ke Riwayat'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openHealthAdviceModal() {
    final assessment = widget.homePresenter.assessment;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.borderHairline,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                assessment.status.label,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                assessment.summaryAdvice,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  height: 1.5,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Saran Makanan:',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              const SizedBox(height: 6),
              ...assessment.recommendedFoods.take(3).map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child:
                          Text('• $f', style: const TextStyle(fontSize: 13.5)),
                    ),
                  ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onOpenExerciseTab();
                  },
                  icon: const Icon(Icons.fitness_center),
                  label: const Text('Buka Panduan Olahraga'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.homePresenter,
        widget.historyPresenter,
        widget.favoritePresenter,
        widget.settingsPresenter,
      ]),
      builder: (context, _) {
        final assessment = widget.homePresenter.assessment;
        final foods = widget.homePresenter.filteredFoods;
        final plate = widget.homePresenter.combinedPlate;
        final total = widget.homePresenter.combinedTotal;
        final todayNutrition = widget.historyPresenter.todayNutrition;
        final targetCal = assessment.dailyCalorieTarget;
        final calProgress =
            targetCal > 0 ? (todayNutrition.calories / targetCal) : 0.0;
        final remainingCal =
            (targetCal - todayNutrition.calories).clamp(0.0, 99999.0);
        final waterGlasses = widget.homePresenter.waterGlasses;
        final hasExtraFilter = widget.homePresenter.selectedOrigin != null ||
            widget.homePresenter.onlyAllowed;

        return Scaffold(
          appBar: AppBar(
            title: Row(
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
                const Text('SehatRasa'),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Ganti kutipan motivasi',
                onPressed: widget.homePresenter.nextMotivation,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          body: Stack(
            children: [
              ListView(
                padding: EdgeInsets.fromLTRB(
                  18,
                  6,
                  18,
                  plate.isNotEmpty ? 96 : 24,
                ),
                children: [
                  // 1. Hero Motivasi Ringkas
                  RevealAnimation(
                    delayMs: 0,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: SizedBox(
                        height: 146,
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
                                    Colors.black.withValues(alpha: 0.14),
                                    const Color(0xFF2B1306)
                                        .withValues(alpha: 0.85),
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const GlassBadge(
                                        child: Text(
                                          'MOTIVASI SEHAT',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            letterSpacing: 1.2,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      GlassBadge(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        child: Text(
                                          'Target ${targetCal.round()} kkal',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            fontFeatures: [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  AnimatedSwitcher(
                                    duration:
                                        const Duration(milliseconds: 260),
                                    child: Text(
                                      '"${widget.homePresenter.currentMotivation}"',
                                      key: ValueKey(
                                        widget.homePresenter.currentMotivation,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14.5,
                                        height: 1.38,
                                        fontWeight: FontWeight.w600,
                                      ),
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
                  const SizedBox(height: 14),

                  // 2. Kartu Ringkas Status + Tracker Kalori & Air Minum Hari Ini
                  RevealAnimation(
                    delayMs: 60,
                    child: LuxuryTapCard(
                      onTap: _openHealthAdviceModal,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              AnimatedBmiGauge(
                                bmi: assessment.bmi,
                                activeColor: assessment.status.needsDietAdvice
                                    ? AppTheme.dangerRed
                                    : AppTheme.primaryOrange,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      assessment.status.label,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: assessment.status.needsDietAdvice
                                            ? AppTheme.dangerRed
                                            : AppTheme.primaryOrange,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Ideal ${assessment.idealWeightMinKg.toStringAsFixed(0)}-${assessment.idealWeightMaxKg.toStringAsFixed(0)} kg (Target ${assessment.idealWeightTargetKg.toStringAsFixed(1)} kg)',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.textPrimary,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      assessment.status.needsDietAdvice
                                          ? 'Ketuk untuk saran diet & olahraga'
                                          : 'Ketuk untuk panduan nutrisi',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.primaryOrange,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: AppTheme.textSecondary,
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          const Divider(height: 1),
                          const SizedBox(height: 12),

                          // Tracker Kalori Hari Ini
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Asupan Hari Ini: ${todayNutrition.calories.round()} / ${targetCal.round()} kkal',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                              Text(
                                'Sisa ${remainingCal.round()} kkal',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.primaryOrange,
                                  fontWeight: FontWeight.w600,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          AnimatedMacroBar(
                            ratio: calProgress,
                            color: todayNutrition.calories > targetCal
                                ? AppTheme.dangerRed
                                : AppTheme.primaryOrange,
                          ),
                          const SizedBox(height: 12),

                          // Tracker Air Minum Hari Ini
                          Row(
                            children: [
                              const Icon(
                                Icons.water_drop_outlined,
                                color: AppTheme.primaryOrange,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Air Minum: $waterGlasses / ${HomePresenter.waterTarget} gelas',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Kurangi air',
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(Icons.remove_circle_outline,
                                    size: 20),
                                onPressed:
                                    widget.homePresenter.decrementWater,
                              ),
                              IconButton(
                                tooltip: 'Tambah air',
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(
                                  Icons.add_circle,
                                  color: AppTheme.primaryOrange,
                                  size: 22,
                                ),
                                onPressed:
                                    widget.homePresenter.incrementWater,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3. Pencarian + Tombol Filter & + Makanan Sendiri
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(
                            hintText: 'Cari makanan...',
                            prefixIcon: Icon(
                              Icons.search,
                              color: AppTheme.primaryOrange,
                            ),
                          ),
                          onChanged: widget.homePresenter.setSearchQuery,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 50,
                        width: 48,
                        child: OutlinedButton(
                          onPressed: _openAdvancedFilters,
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            backgroundColor: hasExtraFilter
                                ? AppTheme.softPeach
                                : AppTheme.surface,
                            side: BorderSide(
                              color: hasExtraFilter
                                  ? AppTheme.primaryOrange
                                  : AppTheme.borderHairline,
                            ),
                          ),
                          child: Icon(
                            Icons.tune_rounded,
                            color: hasExtraFilter
                                ? AppTheme.primaryOrange
                                : AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: _openCustomFoodSheet,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Menu'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // 1 Baris Kategori Sederhana
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _SimpleCategoryChip(
                          label: 'Semua',
                          selected:
                              widget.homePresenter.selectedCategory == null,
                          onTap: () =>
                              widget.homePresenter.selectCategory(null),
                        ),
                        ...FoodCategory.values.map((cat) {
                          return _SimpleCategoryChip(
                            label: cat.label,
                            selected:
                                widget.homePresenter.selectedCategory == cat,
                            onTap: () =>
                                widget.homePresenter.selectCategory(cat),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 4. Daftar Makanan
                  if (foods.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 36),
                      child: Center(
                        child: Text(
                          'Makanan tidak ditemukan. Coba hapus filter atau ketuk "+ Menu" untuk menambahkan makanan sendiri.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ),
                    )
                  else
                    ...foods.map((food) {
                      final isFav =
                          widget.favoritePresenter.isFavorite(food.id);
                      final imgPath = FoodAssets.imageForFood(food);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: LuxuryTapCard(
                          onTap: () => _openFoodDetail(food),
                          padding: const EdgeInsets.all(12),
                          borderRadius: 16,
                          child: Row(
                            children: [
                              Hero(
                                tag: 'food_img_${food.id}',
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.asset(
                                    imgPath,
                                    width: 58,
                                    height: 58,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            food.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 15,
                                              color: AppTheme.textPrimary,
                                            ),
                                          ),
                                        ),
                                        if (food.isCustom)
                                          Container(
                                            margin:
                                                const EdgeInsets.only(left: 6),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppTheme.softPeach,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: const Text(
                                              'Buatanmu',
                                              style: TextStyle(
                                                color: AppTheme.primaryOrange,
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        if (!food.isAllowedForDiet)
                                          Container(
                                            margin:
                                                const EdgeInsets.only(left: 6),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppTheme.dangerBg,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: const Text(
                                              'Pantangan',
                                              style: TextStyle(
                                                color: AppTheme.dangerRed,
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${food.per100g.calories.round()} kkal/100g • Protein ${food.per100g.proteinG}g',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AppTheme.textSecondary,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: isFav ? 'Hapus favorit' : 'Favoritkan',
                                icon: Icon(
                                  isFav
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: isFav
                                      ? AppTheme.primaryOrange
                                      : AppTheme.textSecondary,
                                  size: 21,
                                ),
                                onPressed: () => widget.favoritePresenter
                                    .toggleFavorite(food.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),

              // 5. Floating Bar Gabungan Menu
              if (plate.isNotEmpty)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                  child: LuxuryTapCard(
                    onTap: _openCombinedSheet,
                    color: AppTheme.primaryOrange,
                    border: Border.all(color: AppTheme.primaryOrange),
                    borderRadius: 16,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.restaurant_menu_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${plate.length} Makanan Digabung',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${total.calories.toStringAsFixed(0)} kkal • P ${total.proteinG.toStringAsFixed(1)}g • L ${total.fatG.toStringAsFixed(1)}g',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontFeatures: [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Text(
                          'Lihat',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _SimpleCategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SimpleCategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: AppTheme.primaryOrange,
        backgroundColor: AppTheme.surface,
        showCheckmark: false,
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppTheme.textPrimary,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          fontSize: 13,
        ),
        side: BorderSide(
          color: selected ? AppTheme.primaryOrange : AppTheme.borderHairline,
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }
}
