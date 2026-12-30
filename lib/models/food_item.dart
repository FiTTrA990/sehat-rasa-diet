enum FoodOrigin {
  landPlant('Daratan (Nabati)'),
  landAnimal('Hewan Darat'),
  seaPlant('Lautan (Nabati)'),
  seaAnimal('Hewan Laut'),
  processed('Olahan / Minuman');

  final String label;
  const FoodOrigin(this.label);
}

enum FoodCategory {
  protein('Protein'),
  carb('Karbohidrat'),
  vegan('Vegan'),
  snack('Snack'),
  vegetableFruit('Sayur & Buah'),
  restricted('Pantangan Diet');

  final String label;
  const FoodCategory(this.label);
}

enum CookingMethod {
  raw('Segar / Mentah', 1.0, 1.0, 1.0, 1.0, 1.0),
  steamed('Dikukus', 1.0, 1.0, 0.98, 1.0, 0.90),
  boiled('Direbus', 0.98, 0.98, 0.92, 0.98, 0.80),
  grilled('Dibakar / Panggang', 1.05, 1.0, 0.88, 1.0, 0.85),
  pepes('Dipepes', 1.08, 1.0, 1.02, 1.03, 0.92),
  sauteed('Ditumis', 1.22, 0.98, 1.35, 1.02, 0.85),
  fried('Digoreng', 1.48, 0.95, 2.35, 1.08, 0.72);

  final String label;
  final double calorieFactor;
  final double proteinFactor;
  final double fatFactor;
  final double carbFactor;
  final double vitaminRetention;

  const CookingMethod(
    this.label,
    this.calorieFactor,
    this.proteinFactor,
    this.fatFactor,
    this.carbFactor,
    this.vitaminRetention,
  );
}

class Micronutrients {
  final double vitaminAMcg;
  final double vitaminCMg;
  final double vitaminDMcg;
  final double vitaminBComplexMg;
  final double calciumMg;
  final double ironMg;
  final double potassiumMg;
  final double sodiumMg;

  const Micronutrients({
    this.vitaminAMcg = 0,
    this.vitaminCMg = 0,
    this.vitaminDMcg = 0,
    this.vitaminBComplexMg = 0,
    this.calciumMg = 0,
    this.ironMg = 0,
    this.potassiumMg = 0,
    this.sodiumMg = 0,
  });

  Map<String, dynamic> toJson() => {
        'vitaminAMcg': vitaminAMcg,
        'vitaminCMg': vitaminCMg,
        'vitaminDMcg': vitaminDMcg,
        'vitaminBComplexMg': vitaminBComplexMg,
        'calciumMg': calciumMg,
        'ironMg': ironMg,
        'potassiumMg': potassiumMg,
        'sodiumMg': sodiumMg,
      };

  factory Micronutrients.fromJson(Map<String, dynamic> json) {
    return Micronutrients(
      vitaminAMcg: (json['vitaminAMcg'] as num? ?? 0).toDouble(),
      vitaminCMg: (json['vitaminCMg'] as num? ?? 0).toDouble(),
      vitaminDMcg: (json['vitaminDMcg'] as num? ?? 0).toDouble(),
      vitaminBComplexMg: (json['vitaminBComplexMg'] as num? ?? 0).toDouble(),
      calciumMg: (json['calciumMg'] as num? ?? 0).toDouble(),
      ironMg: (json['ironMg'] as num? ?? 0).toDouble(),
      potassiumMg: (json['potassiumMg'] as num? ?? 0).toDouble(),
      sodiumMg: (json['sodiumMg'] as num? ?? 0).toDouble(),
    );
  }

  Micronutrients scale(double factor, {double vitaminRetention = 1.0}) {
    return Micronutrients(
      vitaminAMcg: vitaminAMcg * factor * vitaminRetention,
      vitaminCMg: vitaminCMg * factor * vitaminRetention,
      vitaminDMcg: vitaminDMcg * factor * vitaminRetention,
      vitaminBComplexMg: vitaminBComplexMg * factor * vitaminRetention,
      calciumMg: calciumMg * factor,
      ironMg: ironMg * factor,
      potassiumMg: potassiumMg * factor,
      sodiumMg: sodiumMg * factor,
    );
  }

  Micronutrients operator +(Micronutrients other) {
    return Micronutrients(
      vitaminAMcg: vitaminAMcg + other.vitaminAMcg,
      vitaminCMg: vitaminCMg + other.vitaminCMg,
      vitaminDMcg: vitaminDMcg + other.vitaminDMcg,
      vitaminBComplexMg: vitaminBComplexMg + other.vitaminBComplexMg,
      calciumMg: calciumMg + other.calciumMg,
      ironMg: ironMg + other.ironMg,
      potassiumMg: potassiumMg + other.potassiumMg,
      sodiumMg: sodiumMg + other.sodiumMg,
    );
  }
}

class NutritionInfo {
  final double calories;
  final double proteinG;
  final double fatG;
  final double carbsG;
  final double fiberG;
  final Micronutrients micros;

  const NutritionInfo({
    required this.calories,
    required this.proteinG,
    required this.fatG,
    required this.carbsG,
    required this.fiberG,
    required this.micros,
  });

  static const NutritionInfo zero = NutritionInfo(
    calories: 0,
    proteinG: 0,
    fatG: 0,
    carbsG: 0,
    fiberG: 0,
    micros: Micronutrients(),
  );

  NutritionInfo operator +(NutritionInfo other) {
    return NutritionInfo(
      calories: calories + other.calories,
      proteinG: proteinG + other.proteinG,
      fatG: fatG + other.fatG,
      carbsG: carbsG + other.carbsG,
      fiberG: fiberG + other.fiberG,
      micros: micros + other.micros,
    );
  }
}

class FoodItem {
  final String id;
  final String name;
  final FoodOrigin origin;
  final List<FoodCategory> categories;
  final bool isAllowedForDiet;
  final String dietNote;
  final List<CookingMethod> supportedMethods;
  final bool isCustom;

  /// Nilai gizi per 100 gram bahan mentah/dasar.
  final NutritionInfo per100g;

  const FoodItem({
    required this.id,
    required this.name,
    required this.origin,
    required this.categories,
    required this.isAllowedForDiet,
    required this.dietNote,
    required this.supportedMethods,
    required this.per100g,
    this.isCustom = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'origin': origin.name,
        'categories': categories.map((c) => c.name).toList(),
        'isAllowedForDiet': isAllowedForDiet,
        'dietNote': dietNote,
        'supportedMethods': supportedMethods.map((m) => m.name).toList(),
        'isCustom': isCustom,
        'calories': per100g.calories,
        'proteinG': per100g.proteinG,
        'fatG': per100g.fatG,
        'carbsG': per100g.carbsG,
        'fiberG': per100g.fiberG,
        'micros': per100g.micros.toJson(),
      };

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    final origin = FoodOrigin.values.firstWhere(
      (o) => o.name == json['origin'],
      orElse: () => FoodOrigin.landPlant,
    );
    final rawCats = json['categories'] as List<dynamic>? ?? [];
    final categories = rawCats
        .map(
          (c) => FoodCategory.values.firstWhere(
            (e) => e.name == c,
            orElse: () => FoodCategory.protein,
          ),
        )
        .toList();
    final rawMethods = json['supportedMethods'] as List<dynamic>? ?? [];
    final methods = rawMethods
        .map(
          (m) => CookingMethod.values.firstWhere(
            (e) => e.name == m,
            orElse: () => CookingMethod.steamed,
          ),
        )
        .toList();

    return FoodItem(
      id: json['id'] as String,
      name: json['name'] as String,
      origin: origin,
      categories: categories.isEmpty ? [FoodCategory.protein] : categories,
      isAllowedForDiet: json['isAllowedForDiet'] as bool? ?? true,
      dietNote: json['dietNote'] as String? ?? 'Makanan tambahan pengguna.',
      supportedMethods: methods.isEmpty ? CookingMethod.values : methods,
      isCustom: json['isCustom'] as bool? ?? true,
      per100g: NutritionInfo(
        calories: (json['calories'] as num? ?? 0).toDouble(),
        proteinG: (json['proteinG'] as num? ?? 0).toDouble(),
        fatG: (json['fatG'] as num? ?? 0).toDouble(),
        carbsG: (json['carbsG'] as num? ?? 0).toDouble(),
        fiberG: (json['fiberG'] as num? ?? 0).toDouble(),
        micros: json['micros'] != null
            ? Micronutrients.fromJson(json['micros'] as Map<String, dynamic>)
            : const Micronutrients(),
      ),
    );
  }
}
