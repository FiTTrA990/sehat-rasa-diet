import 'package:flutter/material.dart';
import '../../data/food_assets.dart';
import '../../models/food_item.dart';
import '../../services/nutrition_calculator.dart';
import '../../theme/app_theme.dart';
import '../../widgets/luxury_effects.dart';

class FoodDetailSheet extends StatefulWidget {
  final FoodItem food;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final void Function(double grams, CookingMethod method) onAddToCombined;

  const FoodDetailSheet({
    super.key,
    required this.food,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onAddToCombined,
  });

  @override
  State<FoodDetailSheet> createState() => _FoodDetailSheetState();
}

class _FoodDetailSheetState extends State<FoodDetailSheet> {
  late final TextEditingController _gramController;
  late CookingMethod _selectedMethod;
  double _grams = 100;

  @override
  void initState() {
    super.initState();
    _gramController = TextEditingController(text: '100');
    _selectedMethod = widget.food.supportedMethods.first;
  }

  @override
  void dispose() {
    _gramController.dispose();
    super.dispose();
  }

  String _fmt(double value) {
    if (value == 0) return '0';
    if (value < 1) return value.toStringAsFixed(2);
    return value.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final nutrition = NutritionCalculator.calculateForFood(
      food: widget.food,
      grams: _grams,
      method: _selectedMethod,
    );
    final totalMacros =
        nutrition.proteinG + nutrition.fatG + nutrition.carbsG + nutrition.fiberG;
    double macroRatio(double val) => totalMacros > 0 ? val / totalMacros : 0;

    return DraggableScrollableSheet(
      initialChildSize: 0.86,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.borderHairline,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Hero(
                tag: 'food_img_${widget.food.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    height: 135,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          FoodAssets.imageForFood(widget.food),
                          fit: BoxFit.cover,
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.08),
                                Colors.black.withValues(alpha: 0.55),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 14,
                          bottom: 12,
                          child: GlassBadge(
                            child: Text(
                              widget.food.origin.label,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.food.name,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.food.dietNote,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: widget.food.isAllowedForDiet
                                ? AppTheme.textSecondary
                                : AppTheme.dangerRed,
                            fontWeight: widget.food.isAllowedForDiet
                                ? FontWeight.w400
                                : FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: widget.isFavorite ? 'Hapus favorit' : 'Favoritkan',
                    onPressed: widget.onToggleFavorite,
                    icon: Icon(
                      widget.isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: widget.isFavorite
                          ? AppTheme.primaryOrange
                          : AppTheme.textSecondary,
                      size: 26,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Text(
                '1. Pilih Berat (Gram)',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _gramController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Misal: 1 atau 100',
                        suffixText: 'gram',
                        isDense: true,
                        suffixStyle: TextStyle(
                          color: AppTheme.primaryOrange,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onChanged: (val) {
                        final parsed =
                            double.tryParse(val.replaceAll(',', '.'));
                        setState(() {
                          _grams = (parsed != null && parsed >= 0) ? parsed : 0;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [1, 50, 100, 150, 200].map((preset) {
                  final isCurrent = _grams == preset.toDouble();
                  return ChoiceChip(
                    label: Text('${preset}g'),
                    selected: isCurrent,
                    selectedColor: AppTheme.primaryOrange,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      color: isCurrent ? Colors.white : AppTheme.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) {
                      _gramController.text = preset.toString();
                      setState(() => _grams = preset.toDouble());
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              const Text(
                '2. Cara Pengolahan',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: widget.food.supportedMethods.map((method) {
                  final selected = _selectedMethod == method;
                  return ChoiceChip(
                    label: Text(method.label),
                    selected: selected,
                    selectedColor: AppTheme.primaryOrange,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppTheme.textPrimary,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    onSelected: (_) => setState(() => _selectedMethod = method),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              const Text(
                'Hasil Nutrisi',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              const SizedBox(height: 10),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 2.05,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                children: [
                  _NutrientBox(
                    'Kalori',
                    '${_fmt(nutrition.calories)} kkal',
                    highlight: true,
                    ratio: (nutrition.calories / 500).clamp(0.05, 1.0),
                  ),
                  _NutrientBox(
                    'Protein',
                    '${_fmt(nutrition.proteinG)} g',
                    ratio: macroRatio(nutrition.proteinG),
                  ),
                  _NutrientBox(
                    'Lemak',
                    '${_fmt(nutrition.fatG)} g',
                    ratio: macroRatio(nutrition.fatG),
                  ),
                  _NutrientBox(
                    'Karbohidrat',
                    '${_fmt(nutrition.carbsG)} g',
                    ratio: macroRatio(nutrition.carbsG),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Progressive disclosure agar tidak penuh angka sekaligus
              Card(
                child: ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  title: const Text(
                    'Lihat Serat, Vitamin & Mineral',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppTheme.primaryOrange,
                    ),
                  ),
                  children: [
                    _MicroRow('Serat', '${_fmt(nutrition.fiberG)} g'),
                    _MicroRow(
                        'Vitamin A', '${_fmt(nutrition.micros.vitaminAMcg)} mcg'),
                    _MicroRow('Vitamin B Kompleks',
                        '${_fmt(nutrition.micros.vitaminBComplexMg)} mg'),
                    _MicroRow(
                        'Vitamin C', '${_fmt(nutrition.micros.vitaminCMg)} mg'),
                    _MicroRow(
                        'Vitamin D', '${_fmt(nutrition.micros.vitaminDMcg)} mcg'),
                    _MicroRow(
                        'Kalsium', '${_fmt(nutrition.micros.calciumMg)} mg'),
                    _MicroRow('Zat Besi', '${_fmt(nutrition.micros.ironMg)} mg'),
                    _MicroRow(
                        'Kalium', '${_fmt(nutrition.micros.potassiumMg)} mg'),
                    _MicroRow(
                        'Natrium', '${_fmt(nutrition.micros.sodiumMg)} mg'),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _grams > 0
                    ? () {
                        widget.onAddToCombined(_grams, _selectedMethod);
                        Navigator.of(context).pop();
                      }
                    : null,
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('Tambahkan ke Gabungan Menu'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NutrientBox extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;
  final double ratio;

  const _NutrientBox(
    this.label,
    this.value, {
    this.highlight = false,
    this.ratio = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: highlight ? AppTheme.softPeach : AppTheme.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlight
              ? AppTheme.primaryOrange.withValues(alpha: 0.35)
              : AppTheme.borderHairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: highlight ? AppTheme.primaryOrange : AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          AnimatedMacroBar(
            ratio: ratio,
            color: highlight ? AppTheme.primaryOrange : AppTheme.vibrantOrange,
          ),
        ],
      ),
    );
  }
}

class _MicroRow extends StatelessWidget {
  final String label;
  final String value;

  const _MicroRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textSecondary)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
