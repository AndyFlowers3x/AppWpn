class Macronutrients {
  final double protein; // en gramos
  final double carbs; // en gramos
  final double fat; // en gramos
  final int calories; // en calorías

  Macronutrients({
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.calories,
  });

  /// Calcula calorías basadas en macronutrientes (4 cal/g proteína, 4 cal/g carbs, 9 cal/g grasa)
  factory Macronutrients.calculate({
    required double protein,
    required double carbs,
    required double fat,
  }) {
    final calculatedCalories =
        (protein * 4 + carbs * 4 + fat * 9).toInt();
    return Macronutrients(
      protein: protein,
      carbs: carbs,
      fat: fat,
      calories: calculatedCalories,
    );
  }

  Macronutrients copyWith({
    double? protein,
    double? carbs,
    double? fat,
    int? calories,
  }) {
    return Macronutrients(
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      calories: calories ?? this.calories,
    );
  }

  Macronutrients operator +(Macronutrients other) {
    return Macronutrients(
      protein: protein + other.protein,
      carbs: carbs + other.carbs,
      fat: fat + other.fat,
      calories: calories + other.calories,
    );
  }

  Macronutrients operator -(Macronutrients other) {
    return Macronutrients(
      protein: (protein - other.protein).clamp(0, double.infinity),
      carbs: (carbs - other.carbs).clamp(0, double.infinity),
      fat: (fat - other.fat).clamp(0, double.infinity),
      calories: (calories - other.calories).clamp(0, double.infinity).toInt(),
    );
  }

  Macronutrients scale(double factor) {
    return Macronutrients(
      protein: protein * factor,
      carbs: carbs * factor,
      fat: fat * factor,
      calories: (calories * factor).toInt(),
    );
  }

  double get totalMacros => protein + carbs + fat;

  Map<String, double> get percentages {
    final total = totalMacros;
    if (total == 0) return {'protein': 0, 'carbs': 0, 'fat': 0};
    return {
      'protein': (protein / total) * 100,
      'carbs': (carbs / total) * 100,
      'fat': (fat / total) * 100,
    };
  }

  @override
  String toString() =>
      'Macronutrients(P: ${protein.toStringAsFixed(1)}g, C: ${carbs.toStringAsFixed(1)}g, F: ${fat.toStringAsFixed(1)}g, Cal: $calories kcal)';
}
