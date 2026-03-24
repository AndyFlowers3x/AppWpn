import 'package:flutter_test/flutter_test.dart';
import 'package:nutri_app/features/nutrition_tracking/domain/models/nutrition_models.dart';
import 'package:nutri_app/shared/models/food_item.dart';
import 'package:nutri_app/shared/models/macronutrients.dart';

void main() {
  group('Nutrition Logic Tests', () {
    final mockFood = FoodItem(
      id: 'test',
      name: 'Test Food',
      calories: 100,
      protein: 10,
      carbs: 10,
      fat: 2,
    );

    test('NutritionRecord scales macros correctly', () {
      final record = NutritionRecord(
        id: '1',
        foodItem: mockFood,
        amount: 200,
        unit: 'g',
        timestamp: DateTime.now(),
        mealType: 'Almuerzo',
      );

      final macros = record.totalMacros;
      expect(macros.calories, 200);
      expect(macros.protein, 20);
      expect(macros.carbs, 20);
      expect(macros.fat, 4);
    });

    test('DailyNutritionSummary aggregates records correctly', () {
      final target = Macronutrients(protein: 100, carbs: 200, fat: 60, calories: 2000);
      final record1 = NutritionRecord(
        id: '1',
        foodItem: mockFood,
        amount: 100,
        unit: 'g',
        timestamp: DateTime.now(),
        mealType: 'Desayuno',
      );
      final record2 = NutritionRecord(
        id: '2',
        foodItem: mockFood,
        amount: 300,
        unit: 'g',
        timestamp: DateTime.now(),
        mealType: 'Almuerzo',
      );

      final summary = DailyNutritionSummary(
        date: DateTime.now(),
        records: [record1, record2],
        targetMacros: target,
      );

      expect(summary.consumedMacros.calories, 400);
      expect(summary.calorieParticipation, 0.2);
    });
  });
}
