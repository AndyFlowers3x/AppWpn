import 'food_item.dart';
import 'macronutrients.dart';

enum MealType {
  breakfast,
  lunch,
  dinner,
  snack,
  other,
}

class FoodConsumption {
  final String id;
  final FoodItem foodItem;
  final double quantity; // cantidad consumida
  final String unit; // "g", "ml", "units", etc.
  final DateTime consumedAt;
  final MealType mealType;
  final String? notes;

  FoodConsumption({
    required this.id,
    required this.foodItem,
    required this.quantity,
    required this.unit,
    required this.consumedAt,
    required this.mealType,
    this.notes,
  });

  /// Calcula los macronutrientes basados en la cantidad consumida
  Macronutrients get adjustedMacronutrients {
    final percentage = _getPortionPercentage();
    return foodItem.macronutrients.scale(percentage);
  }

  /// Obtiene el porcentaje de la porción (ej: 50g de 100g = 0.5)
  double _getPortionPercentage() {
    // Por simplicidad, asumimos que la porción base es 100g
    // En una app real, se tendría información más detalladadelaunidad
    if (unit == 'g' || unit == 'ml') {
      return quantity / 100;
    }
    if (unit == 'units' || unit == 'pcs') {
      return quantity; // Se asume que 1 unit = 1 porción
    }
    return 1.0;
  }

  FoodConsumption copyWith({
    String? id,
    FoodItem? foodItem,
    double? quantity,
    String? unit,
    DateTime? consumedAt,
    MealType? mealType,
    String? notes,
  }) {
    return FoodConsumption(
      id: id ?? this.id,
      foodItem: foodItem ?? this.foodItem,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      consumedAt: consumedAt ?? this.consumedAt,
      mealType: mealType ?? this.mealType,
      notes: notes ?? this.notes,
    );
  }

  @override
  String toString() =>
      'FoodConsumption($quantity$unit de ${foodItem.name} at $consumedAt)';
}
