/// Servicio para cálculos nutricionales
class NutritionCalculationService {
  const NutritionCalculationService();

  /// Calcula el IMC (Índice de Masa Corporal)
  /// [weightKg]: Peso en kilogramos
  /// [heightCm]: Altura en centímetros
  double calculateBMI(double weightKg, double heightCm) {
    final heightM = heightCm / 100;
    return weightKg / (heightM * heightM);
  }

  /// Retorna la categoría de IMC
  String getBMICategory(double bmi) {
    if (bmi < 18.5) return 'Bajo peso';
    if (bmi < 25) return 'Peso normal';
    if (bmi < 30) return 'Sobrepeso';
    return 'Obesidad';
  }

  /// Calcula necesidad calórica basal (TMB) usando la fórmula de Harris-Benedict
  /// [gender]: 'M' para masculino, 'F' para femenino
  /// [weight]: Peso en kg
  /// [height]: Altura en cm
  /// [age]: Edad en años
  int calculateBMR(
    String gender,
    double weight,
    double height,
    int age,
  ) {
    if (gender.toUpperCase() == 'M') {
      return (88.362 + (13.397 * weight) + (4.799 * height) - (5.677 * age))
          .toInt();
    } else {
      return (447.593 + (9.247 * weight) + (3.098 * height) - (4.330 * age))
          .toInt();
    }
  }

  /// Calcula necesidad calórica total (TDEE) con factor de actividad
  /// [bmr]: Tasa Metabólica Basal
  /// [activityMultiplier]: Multiplicador de actividad (1.2-1.9)
  int calculateTDEE(int bmr, double activityMultiplier) {
    return (bmr * activityMultiplier).toInt();
  }

  /// Retorna recomendación de déficit calórico para pérdida de peso
  /// [tdee]: Necesidad calórica total
  /// [deficit]: Porcentaje de déficit (típicamente 0.15-0.25)
  int calculateDeficitCalories(int tdee, double deficit) {
    return (tdee * (1 - deficit)).toInt();
  }

  /// Retorna recomendación de superávit calórico para ganancia muscular
  /// [tdee]: Necesidad calórica total
  /// [surplus]: Porcentaje de superávit (típicamente 0.10-0.15)
  int calculateSurplusCalories(int tdee, double surplus) {
    return (tdee * (1 + surplus)).toInt();
  }

  /// Porcentaje de macronutrientes recomendado según objetivo
  Map<String, double> getMacroDistribution(String objective) {
    switch (objective.toLowerCase()) {
      case 'perder peso':
        return {'protein': 0.35, 'carbs': 0.35, 'fat': 0.30};
      case 'ganar musculo':
        return {'protein': 0.35, 'carbs': 0.45, 'fat': 0.20};
      case 'mantenimiento':
        return {'protein': 0.25, 'carbs': 0.50, 'fat': 0.25};
      case 'rendimiento':
        return {'protein': 0.30, 'carbs': 0.50, 'fat': 0.20};
      default:
        return {'protein': 0.30, 'carbs': 0.40, 'fat': 0.30};
    }
  }

  /// Calcula macronutrientes en gramos base en calorías y distribución
  Map<String, double> calculateMacrosInGrams(
    int calories,
    Map<String, double> distribution,
  ) {
    final proteinCals = calories * distribution['protein']!;
    final carbsCals = calories * distribution['carbs']!;
    final fatCals = calories * distribution['fat']!;

    return {
      'protein': proteinCals / 4,
      'carbs': carbsCals / 4,
      'fat': fatCals / 9,
    };
  }

  /// Nivel de actividad física
  Map<String, double> get activityLevels => {
    'sedentaria': 1.2, // Poco o no hace ejercicio
    'ligeramente_activa': 1.375, // Ejercicio 1-3 días/semana
    'moderadamente_activa': 1.55, // Ejercicio 3-5 días/semana
    'muy_activa': 1.725, // Ejercicio 6-7 días/semana
    'extremadamente_activa': 1.9, // Entrenamiento intenso diario
  };

  /// Retorna nombres legibles para actividad
  String getActivityLabel(double multiplier) {
    if (multiplier <= 1.2) return 'Sedentaria';
    if (multiplier <= 1.375) return 'Ligeramente activa';
    if (multiplier <= 1.55) return 'Moderadamente activa';
    if (multiplier <= 1.725) return 'Muy activa';
    return 'Extremadamente activa';
  }
}
