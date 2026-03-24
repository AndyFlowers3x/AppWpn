import '../../domain/models/nutrition_models.dart';
import '../../../../shared/models/food_item.dart';
import '../../../../shared/models/macronutrients.dart';

class NutritionHistoryRepository {
  // Enhanced mock data for trends and analysis
  final List<NutritionRecord> _mockRecords = [
    // Yesterday
    NutritionRecord(
      id: '1',
      foodItem: FoodItem(id: 'p1', name: 'Pechuga de pollo', calories: 165, protein: 31, carbs: 0, fat: 3.6),
      amount: 200,
      unit: 'g',
      timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 8)),
      mealType: 'Almuerzo',
    ),
    NutritionRecord(
      id: '2',
      foodItem: FoodItem(id: 'g1', name: 'Arroz blanco', calories: 130, protein: 2.7, carbs: 28, fat: 0.3),
      amount: 150,
      unit: 'g',
      timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 8)),
      mealType: 'Almuerzo',
    ),
    // 2 days ago
    NutritionRecord(
      id: '3',
      foodItem: FoodItem(id: 'p1', name: 'Pechuga de pollo', calories: 165, protein: 31, carbs: 0, fat: 3.6),
      amount: 150,
      unit: 'g',
      timestamp: DateTime.now().subtract(const Duration(days: 2, hours: 9)),
      mealType: 'Almuerzo',
    ),
    // 3 days ago
    NutritionRecord(
      id: '4',
      foodItem: FoodItem(id: 'f1', name: 'Avena con leche', calories: 350, protein: 15, carbs: 50, fat: 8),
      amount: 1,
      unit: 'porción',
      timestamp: DateTime.now().subtract(const Duration(days: 3, hours: 14)),
      mealType: 'Desayuno',
    ),
    // Today (partial)
    NutritionRecord(
      id: '5',
      foodItem: FoodItem(id: 'e1', name: 'Huevo hervido', calories: 78, protein: 6, carbs: 0.6, fat: 5),
      amount: 2,
      unit: 'unidades',
      timestamp: DateTime.now().subtract(const Duration(hours: 4)),
      mealType: 'Desayuno',
    ),
  ];

  Future<List<NutritionRecord>> getRecords() async {
    return _mockRecords;
  }

  Future<void> addRecord(NutritionRecord record) async {
    _mockRecords.add(record);
  }

  Future<Map<DateTime, DailyNutritionSummary>> getHistory(Macronutrients target) async {
    final Map<DateTime, List<NutritionRecord>> grouped = {};
    for (var record in _mockRecords) {
      final date = DateTime(record.timestamp.year, record.timestamp.month, record.timestamp.day);
      grouped.putIfAbsent(date, () => []).add(record);
    }

    final Map<DateTime, DailyNutritionSummary> summaries = {};
    grouped.forEach((date, records) {
      summaries[date] = DailyNutritionSummary(
        date: date,
        records: records,
        targetMacros: target,
      );
    });
    return summaries;
  }

  Future<NutritionHistoricalProgress> getHistoricalProgress(Macronutrients target) async {
    final historyMap = await getHistory(target);
    final sortedHistory = historyMap.values.toList()..sort((a, b) => a.date.compareTo(b.date));
    return NutritionHistoricalProgress(history: sortedHistory, targetMacros: target);
  }
}
