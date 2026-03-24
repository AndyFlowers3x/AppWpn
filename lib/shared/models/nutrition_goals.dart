import 'macronutrients.dart';

class NutritionGoals {
  final int dailyCalories;
  final double proteinGrams; // gramos por día
  final double carbsGrams; // gramos por día
  final double fatGrams; // gramos por día
  final int targetMealsPerDay;
  final int waterGlassesPerDay;
  final DateTime createdAt;
  final DateTime? updatedAt;

  NutritionGoals({
    required this.dailyCalories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    this.targetMealsPerDay = 3,
    this.waterGlassesPerDay = 8,
    DateTime? createdAt,
    this.updatedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Retorna los objetivos como Macronutrientes
  Macronutrients get targetMacros => Macronutrients(
        protein: proteinGrams,
        carbs: carbsGrams,
        fat: fatGrams,
        calories: dailyCalories,
      );

  /// Crea metas basadas en calorías y proporciones típicas
  /// Proteína: 25-30%, Carbs: 45-50%, Grasa: 20-25%
  factory NutritionGoals.fromCalories({
    required int dailyCalories,
    double proteinPercentage = 0.30,
    double carbsPercentage = 0.45,
    double fatPercentage = 0.25,
    int targetMealsPerDay = 3,
    int waterGlassesPerDay = 8,
  }) {
    final proteinCals = dailyCalories * proteinPercentage;
    final carbsCals = dailyCalories * carbsPercentage;
    final fatCals = dailyCalories * fatPercentage;

    return NutritionGoals(
      dailyCalories: dailyCalories,
      proteinGrams: (proteinCals / 4).roundToDouble(),
      carbsGrams: (carbsCals / 4).roundToDouble(),
      fatGrams: (fatCals / 9).roundToDouble(),
      targetMealsPerDay: targetMealsPerDay,
      waterGlassesPerDay: waterGlassesPerDay,
    );
  }

  NutritionGoals copyWith({
    int? dailyCalories,
    double? proteinGrams,
    double? carbsGrams,
    double? fatGrams,
    int? targetMealsPerDay,
    int? waterGlassesPerDay,
    DateTime? updatedAt,
  }) {
    return NutritionGoals(
      dailyCalories: dailyCalories ?? this.dailyCalories,
      proteinGrams: proteinGrams ?? this.proteinGrams,
      carbsGrams: carbsGrams ?? this.carbsGrams,
      fatGrams: fatGrams ?? this.fatGrams,
      targetMealsPerDay: targetMealsPerDay ?? this.targetMealsPerDay,
      waterGlassesPerDay: waterGlassesPerDay ?? this.waterGlassesPerDay,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  @override
  String toString() =>
      'NutritionGoals($dailyCalories cal, P: ${proteinGrams.toStringAsFixed(1)}g, C: ${carbsGrams.toStringAsFixed(1)}g, F: ${fatGrams.toStringAsFixed(1)}g)';
}

extension on double {
  double roundToDouble() => (this * 100).round() / 100;
}
