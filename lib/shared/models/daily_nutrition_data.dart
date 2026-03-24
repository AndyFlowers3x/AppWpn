import 'package:intl/intl.dart';

import 'food_consumption.dart';
import 'macronutrients.dart';

class DailyNutritionData {
  final DateTime date;
  final List<FoodConsumption> foodConsumptions;
  final int waterGlassesConsumed;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  DailyNutritionData({
    required this.date,
    this.foodConsumptions = const [],
    this.waterGlassesConsumed = 0,
    this.notes,
    DateTime? createdAt,
    this.updatedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Retorna los macronutrientes totales del día
  Macronutrients get totalMacros {
    if (foodConsumptions.isEmpty) {
      return Macronutrients(protein: 0, carbs: 0, fat: 0, calories: 0);
    }

    return foodConsumptions.fold(
      Macronutrients(protein: 0, carbs: 0, fat: 0, calories: 0),
      (sum, consumption) => sum + consumption.adjustedMacronutrients,
    );
  }

  /// Cuenta el número de comidas registradas
  int get mealCount => foodConsumptions.length;

  /// Cuenta comidas por tipo
  Map<MealType, int> get mealCountByType {
    final counts = <MealType, int>{};
    for (final consumption in foodConsumptions) {
      counts[consumption.mealType] = (counts[consumption.mealType] ?? 0) + 1;
    }
    return counts;
  }

  /// Obtiene consumos por tipo de comida
  Map<MealType, List<FoodConsumption>> get consumptionsByMealType {
    final grouped = <MealType, List<FoodConsumption>>{};
    for (final consumption in foodConsumptions) {
      grouped
          .putIfAbsent(consumption.mealType, () => [])
          .add(consumption);
    }
    return grouped;
  }

  /// Añade una nueva consumición de alimento
  DailyNutritionData addFoodConsumption(FoodConsumption consumption) {
    return DailyNutritionData(
      date: date,
      foodConsumptions: [...foodConsumptions, consumption],
      waterGlassesConsumed: waterGlassesConsumed,
      notes: notes,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  /// Elimina una consumición por ID
  DailyNutritionData removeFoodConsumption(String consumptionId) {
    final updated = foodConsumptions
        .where((c) => c.id != consumptionId)
        .toList();
    return DailyNutritionData(
      date: date,
      foodConsumptions: updated,
      waterGlassesConsumed: waterGlassesConsumed,
      notes: notes,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  /// Actualiza agua consumida
  DailyNutritionData updateWaterGlasses(int glasses) {
    return copyWith(
      waterGlassesConsumed: glasses,
      updatedAt: DateTime.now(),
    );
  }

  /// Verifica si es el mismo día
  bool isSameDay(DateTime other) {
    return date.year == other.year &&
        date.month == other.month &&
        date.day == other.day;
  }

  /// Obtiene fecha formateada
  String get formattedDate => DateFormat('dd/MM/yyyy').format(date);
  String get formattedDateLong =>
      DateFormat('EEEE, dd MMMM yyyy', 'es_ES').format(date);

  DailyNutritionData copyWith({
    DateTime? date,
    List<FoodConsumption>? foodConsumptions,
    int? waterGlassesConsumed,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DailyNutritionData(
      date: date ?? this.date,
      foodConsumptions: foodConsumptions ?? this.foodConsumptions,
      waterGlassesConsumed: waterGlassesConsumed ?? this.waterGlassesConsumed,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  @override
  String toString() =>
      'DailyNutritionData(${formattedDate}, $mealCount comidas, ${totalMacros.calories} cal)';
}
