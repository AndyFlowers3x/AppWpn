import '../../../../shared/models/food_item.dart';
import '../../../../shared/models/macronutrients.dart';

enum AssistantInsightType { tip, warning, success, info, routine }

class NutritionHistoricalProgress {
  final List<DailyNutritionSummary> history;
  final Macronutrients targetMacros;

  NutritionHistoricalProgress({
    required this.history,
    required this.targetMacros,
  });

  double get averageCalories => history.isEmpty ? 0 : history.map((s) => s.calories).reduce((a, b) => a + b) / history.length;
  double get averageProtein => history.isEmpty ? 0 : history.map((s) => s.protein).reduce((a, b) => a + b) / history.length;

  double get proteinTrend {
    if (history.length < 2) return 0;
    final last = history.last.protein;
    final previous = history[history.length - 2].protein;
    if (previous == 0) return 0;
    return (last - previous) / previous;
  }
}

class NutritionRecord {
  final String id;
  final FoodItem foodItem;
  final double amount; // quantity in 'unit'
  final String unit; // e.g., 'g', 'ml', 'unidad'
  final DateTime timestamp;
  final String mealType; // 'Desayuno', 'Almuerzo', 'Cena', 'Snack'

  NutritionRecord({
    required this.id,
    required this.foodItem,
    required this.amount,
    required this.unit,
    required this.timestamp,
    required this.mealType,
  });

  Macronutrients get totalMacros {
    // Basic scaling logic: assuming foodItem macros are per 100 units
    final factor = amount / 100.0;
    return foodItem.macronutrients.scale(factor);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'foodItem_id': foodItem.id,
        'amount': amount,
        'unit': unit,
        'timestamp': timestamp.toIso8601String(),
        'mealType': mealType,
      };
}

class DailyNutritionSummary {
  final DateTime date;
  final List<NutritionRecord> records;
  final Macronutrients targetMacros;

  DailyNutritionSummary({
    required this.date,
    required this.records,
    required this.targetMacros,
  });

  Macronutrients get consumedMacros {
    var total = Macronutrients(protein: 0, carbs: 0, fat: 0, calories: 0);
    for (var record in records) {
      total += record.totalMacros;
    }
    return total;
  }

  double get calories => consumedMacros.calories.toDouble();
  double get protein => consumedMacros.protein;
  double get carbs => consumedMacros.carbs;
  double get fats => consumedMacros.fat;

  double get calorieParticipation => (consumedMacros.calories / targetMacros.calories).clamp(0.0, 1.0);
  double get proteinParticipation => (consumedMacros.protein / targetMacros.protein).clamp(0.0, 1.0);
  double get carbsParticipation => (consumedMacros.carbs / targetMacros.carbs).clamp(0.0, 1.0);
  double get fatParticipation => (consumedMacros.fat / targetMacros.fat).clamp(0.0, 1.0);

  bool get isGoalMet => consumedMacros.calories >= targetMacros.calories * 0.9 && consumedMacros.calories <= targetMacros.calories * 1.1;

  double get proteinCompletion => (consumedMacros.protein / targetMacros.protein).clamp(0.0, 1.2);
}

class AssistantInsight {
  final String message;
  final AssistantInsightType type;
  final DateTime timestamp;

  AssistantInsight({
    required this.message,
    required this.type,
    required this.timestamp,
  });
}
