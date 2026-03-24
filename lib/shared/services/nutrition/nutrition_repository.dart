import 'package:hive/hive.dart';

import '../../models/daily_nutrition_data.dart';
import '../../models/food_consumption.dart';
import '../../models/food_item.dart';
import '../../models/historical_progress.dart';
import '../../models/nutrition_goals.dart';

/// Repositorio para persistencia de datos nutricionales con Hive
class NutritionRepository {
  static const String _boxNameGoals = 'nutrition_goals';
  static const String _boxNameHistory = 'nutrition_history';
  static const String _boxNameDailyData = 'daily_nutrition_data';

  late Box<Map> _goalsBox;
  late Box<Map> _historyBox;
  late Box<Map> _dailyDataBox;

  bool _isInitialized = false;

  /// Inicializa los boxes de Hive
  Future<void> init() async {
    if (_isInitialized) return;

    try {
      _goalsBox = await Hive.openBox<Map>(_boxNameGoals);
      _historyBox = await Hive.openBox<Map>(_boxNameHistory);
      _dailyDataBox = await Hive.openBox<Map>(_boxNameDailyData);
      _isInitialized = true;
    } catch (e) {
      print('Error initializing Hive boxes: $e');
      rethrow;
    }
  }

  /// Guarda objetivos nutricionales
  Future<void> saveNutritionGoals(NutritionGoals goals) async {
    await _ensureInitialized();
    final data = {
      'dailyCalories':goals.dailyCalories,
      'proteinGrams': goals.proteinGrams,
      'carbsGrams': goals.carbsGrams,
      'fatGrams': goals.fatGrams,
      'targetMealsPerDay': goals.targetMealsPerDay,
      'waterGlassesPerDay': goals.waterGlassesPerDay,
      'createdAt': goals.createdAt.toIso8601String(),
      'updatedAt': goals.updatedAt?.toIso8601String(),
    };
    await _goalsBox.put('current_goals', data);
  }

  /// Obtiene objetivos nutricionales
  Future<NutritionGoals?> getNutritionGoals() async {
    await _ensureInitialized();
    final data = _goalsBox.get('current_goals') as Map<dynamic, dynamic>?;

    if (data == null) return null;

    return NutritionGoals(
      dailyCalories: data['dailyCalories'] as int,
      proteinGrams: (data['proteinGrams'] as num).toDouble(),
      carbsGrams: (data['carbsGrams'] as num).toDouble(),
      fatGrams: (data['fatGrams'] as num).toDouble(),
      targetMealsPerDay: data['targetMealsPerDay'] as int? ?? 3,
      waterGlassesPerDay: data['waterGlassesPerDay'] as int? ?? 8,
      createdAt: DateTime.parse(data['createdAt'] as String),
      updatedAt: data['updatedAt'] != null
          ? DateTime.parse(data['updatedAt'] as String)
          : null,
    );
  }

  /// Guarda datos nutricionales diarios
  Future<void> saveDailyNutritionData(DailyNutritionData data) async {
    await _ensureInitialized();
    final key = _getDayKey(data.date);
    final serialized = _serializeDailyData(data);
    await _dailyDataBox.put(key, serialized);
  }

  /// Obtiene datos nutricionales de un día específico
  Future<DailyNutritionData?> getDailyNutritionData(DateTime date) async {
    await _ensureInitialized();
    final key = _getDayKey(date);
    final data = _dailyDataBox.get(key) as Map<dynamic, dynamic>?;

    if (data == null) return null;

    return _deserializeDailyData(data, date);
  }

  /// Obtiene datos de un rango de fechas
  Future<Map<DateTime, DailyNutritionData>> getDailyNutritionDataRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    await _ensureInitialized();
    final result = <DateTime, DailyNutritionData>{};

    for (var key in _dailyDataBox.keys) {
      final keyStr = key.toString();
      try {
        final date = DateTime.parse(keyStr);
        if (date.isAfter(startDate) && date.isBefore(endDate.add(const Duration(days: 1)))) {
          final data = _dailyDataBox.get(key) as Map<dynamic, dynamic>?;
          if (data != null) {
            result[date] = _deserializeDailyData(data, date);
          }
        }
      } catch (e) {
        // Skip invalid keys
      }
    }

    return result;
  }

  /// Obtiene historial completo de progreso
  Future<NutritionHistoryData> getHistoricalProgress() async {
    await _ensureInitialized();
    final dailyDataMap = <DateTime, DailyNutritionData>{};

    for (var key in _dailyDataBox.keys) {
      final keyStr = key.toString();
      try {
        final date = DateTime.parse(keyStr);
        final data = _dailyDataBox.get(key) as Map<dynamic, dynamic>?;
        if (data != null) {
          dailyDataMap[date] = _deserializeDailyData(data, date);
        }
      } catch (e) {
        // Skip invalid keys
      }
    }

    return NutritionHistoryData(
      dailyData: dailyDataMap,
      lastUpdated: DateTime.now(),
    );
  }

  /// Elimina datos de un día
  Future<void> deleteDailyNutritionData(DateTime date) async {
    await _ensureInitialized();
    final key = _getDayKey(date);
    await _dailyDataBox.delete(key);
  }

  /// Limpia todos los datos
  Future<void> clearAll() async {
    await _ensureInitialized();
    await _goalsBox.clear();
    await _dailyDataBox.clear();
  }

  // ========== MÉTODOS PRIVADOS ==========

  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await init();
    }
  }

  String _getDayKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> _serializeDailyData(DailyNutritionData data) {
    return {
      'date': data.date.toIso8601String(),
      'foodConsumptions': data.foodConsumptions
          .map((fc) => {
        'id': fc.id,
        'foodItem': {
          'id': fc.foodItem.id,
          'name': fc.foodItem.name,
          'calories': fc.foodItem.calories,
          'protein': fc.foodItem.protein,
          'carbs': fc.foodItem.carbs,
          'fat': fc.foodItem.fat,
          'category': fc.foodItem.category,
          'imageUrl': fc.foodItem.imageUrl,
          'servingSize': fc.foodItem.servingSize,
        },
        'quantity': fc.quantity,
        'unit': fc.unit,
        'consumedAt': fc.consumedAt.toIso8601String(),
        'mealType': fc.mealType.toString(),
        'notes': fc.notes,
      })
          .toList(),
      'waterGlassesConsumed': data.waterGlassesConsumed,
      'notes': data.notes,
      'createdAt': data.createdAt.toIso8601String(),
      'updatedAt': data.updatedAt?.toIso8601String(),
    };
  }

  DailyNutritionData _deserializeDailyData(
    Map<dynamic, dynamic> data,
    DateTime date,
  ) {
    final foodConsumptions = <FoodConsumption>[];

    if (data['foodConsumptions'] is List) {
      for (final fc in data['foodConsumptions'] as List) {
        final fcMap = fc as Map<dynamic, dynamic>;
        final foodItemMap = fcMap['foodItem'] as Map<dynamic, dynamic>;

        final foodItem = FoodItem(
          id: foodItemMap['id'] as String,
          name: foodItemMap['name'] as String,
          calories: foodItemMap['calories'] as int,
          protein: (foodItemMap['protein'] as num).toDouble(),
          carbs: (foodItemMap['carbs'] as num).toDouble(),
          fat: (foodItemMap['fat'] as num).toDouble(),
          category: foodItemMap['category'] as String? ?? 'Other',
          imageUrl: foodItemMap['imageUrl'] as String? ?? '',
          servingSize: (foodItemMap['servingSize'] as num?)?.toDouble() ?? 100.0,
        );

        final mealTypeStr = fcMap['mealType'] as String;
        final mealType = MealType.values.firstWhere(
          (e) => e.toString() == mealTypeStr,
          orElse: () => MealType.other,
        );

        foodConsumptions.add(FoodConsumption(
          id: fcMap['id'] as String,
          foodItem: foodItem,
          quantity: (fcMap['quantity'] as num).toDouble(),
          unit: fcMap['unit'] as String,
          consumedAt: DateTime.parse(fcMap['consumedAt'] as String),
          mealType: mealType,
          notes: fcMap['notes'] as String?,
        ));
      }
    }

    return DailyNutritionData(
      date: date,
      foodConsumptions: foodConsumptions,
      waterGlassesConsumed: data['waterGlassesConsumed'] as int? ?? 0,
      notes: data['notes'] as String?,
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'] as String)
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null
          ? DateTime.parse(data['updatedAt'] as String)
          : null,
    );
  }
}


