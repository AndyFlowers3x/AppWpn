import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../models/bot_insight.dart';
import '../../models/daily_nutrition_data.dart';
import '../../models/food_consumption.dart';
import '../../models/food_item.dart';
import '../../models/historical_progress.dart';
import '../../models/nutrition_goals.dart';
import 'insight_generation_service.dart';
import 'nutrition_calculation_service.dart';
import 'nutrition_repository.dart';
import 'progress_analysis_service.dart';

// ========== REPOSITORIO ==========
final nutritionRepositoryProvider = Provider<NutritionRepository>((ref) {
  return NutritionRepository();
});

// ========== SERVICIOS ==========
final nutritionCalculationServiceProvider =
    Provider<NutritionCalculationService>((ref) {
  return const NutritionCalculationService();
});

final insightGenerationServiceProvider =
    Provider<InsightGenerationService>((ref) {
  return const InsightGenerationService();
});

final progressAnalysisServiceProvider =
    Provider<ProgressAnalysisService>((ref) {
  return const ProgressAnalysisService();
});

// ========== OBJETIVOS NUTRICIONALES ==========
final nutritionGoalsProvider =
    StateNotifierProvider<NutritionGoalsNotifier, AsyncValue<NutritionGoals?>>(
  (ref) {
    return NutritionGoalsNotifier(ref.watch(nutritionRepositoryProvider));
  },
);

class NutritionGoalsNotifier extends StateNotifier<AsyncValue<NutritionGoals?>> {
  final NutritionRepository _repository;

  NutritionGoalsNotifier(this._repository)
      : super(const AsyncValue.loading()) {
    _loadGoals();
  }

  Future<void> _loadGoals() async {
    try {
      await _repository.init();
      final goals = await _repository.getNutritionGoals();
      state = AsyncValue.data(goals);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> setGoals(NutritionGoals goals) async {
    state = const AsyncValue.loading();
    try {
      await _repository.saveNutritionGoals(goals);
      state = AsyncValue.data(goals);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

// ========== DATOS DIARIOS ==========
final currentDateProvider = StateProvider<DateTime>((ref) {
  return DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );
});

final dailyNutritionProvider =
    StateNotifierProvider<DailyNutritionNotifier, AsyncValue<DailyNutritionData>>(
  (ref) {
    final repository = ref.watch(nutritionRepositoryProvider);
    final currentDate = ref.watch(currentDateProvider);

    return DailyNutritionNotifier(
      repository: repository,
      initialDate: currentDate,
    );
  },
);

class DailyNutritionNotifier extends StateNotifier<AsyncValue<DailyNutritionData>> {
  final NutritionRepository _repository;
  late DateTime _currentDate;

  DailyNutritionNotifier({
    required NutritionRepository repository,
    required DateTime initialDate,
  })  : _repository = repository,
        _currentDate = initialDate,
        super(const AsyncValue.loading()) {
    _loadDailyData();
  }

  Future<void> _loadDailyData() async {
    try {
      await _repository.init();
      final data = await _repository.getDailyNutritionData(_currentDate);
      final dailyData = data ?? DailyNutritionData(date: _currentDate);
      state = AsyncValue.data(dailyData);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addFoodConsumption(FoodItem food, double quantity, String unit,
      MealType mealType) async {
    final currentState = state;
    if (currentState is! AsyncData) return;

    try {
      final consumption = FoodConsumption(
        id: const Uuid().v4(),
        foodItem: food,
        quantity: quantity,
        unit: unit,
        consumedAt: DateTime.now(),
        mealType: mealType,
      );

      final updated = currentState.value!.addFoodConsumption(consumption);
      await _repository.saveDailyNutritionData(updated);
      state = AsyncValue.data(updated);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> removeFoodConsumption(String consumptionId) async {
    final currentState = state;
    if (currentState is! AsyncData) return;

    try {
      final updated = currentState.value!.removeFoodConsumption(consumptionId);
      await _repository.saveDailyNutritionData(updated);
      state = AsyncValue.data(updated);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateWaterGlasses(int glasses) async {
    final currentState = state;
    if (currentState is! AsyncData) return;

    try {
      final updated = currentState.value!.updateWaterGlasses(glasses);
      await _repository.saveDailyNutritionData(updated);
      state = AsyncValue.data(updated);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> changeDate(DateTime newDate) async {
    _currentDate = newDate;
    state = const AsyncValue.loading();
    await _loadDailyData();
  }
}

// ========== HISTORIAL DE PROGRESO ==========
final historicalProgressProvider =
    StateNotifierProvider<HistoricalProgressNotifier, AsyncValue<NutritionHistoryData>>(
  (ref) {
    return HistoricalProgressNotifier(ref.watch(nutritionRepositoryProvider));
  },
);

class HistoricalProgressNotifier extends StateNotifier<AsyncValue<NutritionHistoryData>> {
  final NutritionRepository _repository;

  HistoricalProgressNotifier(this._repository)
      : super(const AsyncValue.loading()) {
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      await _repository.init();
      final history = await _repository.getHistoricalProgress();
      state = AsyncValue.data(history);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    await _loadHistory();
  }
}

// ========== INSIGHTS DEL BOT ==========
final insightsProvider =
    FutureProvider.family<List<BotInsight>, DateTime>((ref, date) async {
  final insightService = ref.watch(insightGenerationServiceProvider);
  final dailyNotifier = ref.watch(dailyNutritionProvider.notifier);
  final goalsAsync = ref.watch(nutritionGoalsProvider);
  final historyAsync = ref.watch(historicalProgressProvider);

  // Cambiar al día específico
  if (ref.watch(currentDateProvider) != date) {
    await dailyNotifier.changeDate(date);
  }

  return goalsAsync.when(
    data: (goals) => historyAsync.when(
      data: (history) {
        final daily = ref.watch(dailyNutritionProvider);
        return daily.when(
          data: (dailyData) {
            if (goals == null) return [];
            return insightService.generateDailyInsights(
              dailyData,
              goals,
              history,
            );
          },
          loading: () => [],
          error: (_, __) => [],
        );
      },
      loading: () => [],
      error: (_, __) => [],
    ),
    loading: () => [],
    error: (_, __) => [],
  );
});

// ========== ANÁLISIS DE PROGRESO ==========
final progressSummaryProvider =
    FutureProvider<ProgressSummary?>((ref) async {
  final analysisService = ref.watch(progressAnalysisServiceProvider);
  final historyAsync = ref.watch(historicalProgressProvider);
  final goalsAsync = ref.watch(nutritionGoalsProvider);

  return goalsAsync.when(
    data: (goals) => historyAsync.when(
      data: (history) {
        if (goals == null || history.dailyData.isEmpty) return null;

        return analysisService.analyzProgress(
          history,
          goals,
          DateTime.now(),
        );
      },
      loading: () => null,
      error: (_, __) => null,
    ),
    loading: () => null,
    error: (_, __) => null,
  );
});

// ========== PATRONES NUTRICIONALES ==========
final nutritionPatternsProvider =
    FutureProvider<NutritionPatterns?>((ref) async {
  final analysisService = ref.watch(progressAnalysisServiceProvider);
  final historyAsync = ref.watch(historicalProgressProvider);

  return historyAsync.when(
    data: (history) {
      if (history.dailyData.isEmpty) return null;
      return analysisService.detectPatterns(history);
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

// ========== DATOS DE EJEMPLO PARA DESARROLLO ==========
final sampleFoodItemsProvider = Provider<List<FoodItem>>((ref) {
  return [
    FoodItem(
      id: '1',
      name: 'Pollo a la parrilla',
      calories: 165,
      protein: 31,
      carbs: 0,
      fat: 3.6,
      category: 'Proteína',
      imageUrl: 'https://via.placeholder.com/150?text=Pollo',
    ),
    FoodItem(
      id: '2',
      name: 'Arroz blanco',
      calories: 130,
      protein: 2.7,
      carbs: 28,
      fat: 0.3,
      category: 'Carbohidratos',
      imageUrl: 'https://via.placeholder.com/150?text=Arroz',
    ),
    FoodItem(
      id: '3',
      name: 'Brócoli',
      calories: 34,
      protein: 2.8,
      carbs: 7,
      fat: 0.4,
      category: 'Vegetales',
      imageUrl: 'https://via.placeholder.com/150?text=Brocoli',
    ),
    FoodItem(
      id: '4',
      name: 'Manzana',
      calories: 52,
      protein: 0.3,
      carbs: 14,
      fat: 0.2,
      category: 'Frutas',
      imageUrl: 'https://via.placeholder.com/150?text=Manzana',
    ),
    FoodItem(
      id: '5',
      name: 'Huevo',
      calories: 78,
      protein: 6.3,
      carbs: 0.6,
      fat: 5.3,
      category: 'Proteína',
      imageUrl: 'https://via.placeholder.com/150?text=Huevo',
    ),
  ];
});


