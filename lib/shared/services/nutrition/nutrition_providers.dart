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
import 'package:nutri_app/features/auth/presentation/providers/auth_provider.dart';

// ========== REPOSITORIO ==========
// ========== REPOSITORIO ==========
final nutritionRepositoryProvider = Provider<NutritionRepository>((ref) {
  final userId = ref.watch(authProvider.select((s) => s.user?.id));
  final repo = NutritionRepository();
  if (userId != null) {
     repo.init(userId);
  }
  return repo;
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
    final userId = ref.watch(authProvider.select((s) => s.user?.id));
    if (userId == null) {
       // Si no hay usuario, devolvemos un Notifier "mudo" o vacío para evitar errores
       return NutritionGoalsNotifier(ref.watch(nutritionRepositoryProvider), '');
    }
    return NutritionGoalsNotifier(
      ref.watch(nutritionRepositoryProvider),
      userId,
    );
  },
);

class NutritionGoalsNotifier extends StateNotifier<AsyncValue<NutritionGoals?>> {
  final NutritionRepository _repository;
  final String _userId;

  NutritionGoalsNotifier(this._repository, this._userId)
      : super(const AsyncValue.loading()) {
    if (_userId.isNotEmpty) {
      _loadGoals();
    }
  }

  Future<void> _loadGoals() async {
    try {
      // El repositorio ya debería estar inicializado por el provider
      final goals = await _repository.getNutritionGoals();
      if (!mounted) return;
      state = AsyncValue.data(goals);
    } catch (e, st) {
      if (!mounted) return;
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> setGoals(NutritionGoals goals) async {
    state = const AsyncValue.loading();
    try {
      await _repository.saveNutritionGoals(goals);
      if (!mounted) return;
      state = AsyncValue.data(goals);
    } catch (e, st) {
      if (!mounted) return;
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
    final userId = ref.watch(authProvider.select((s) => s.user?.id));

    if (userId == null) {
      return DailyNutritionNotifier(
        repository: repository,
        initialDate: currentDate,
        userId: '',
      );
    }

    return DailyNutritionNotifier(
      repository: repository,
      initialDate: currentDate,
      userId: userId,
    );
  },
);

class DailyNutritionNotifier extends StateNotifier<AsyncValue<DailyNutritionData>> {
  final NutritionRepository _repository;
  final String _userId;
  late DateTime _currentDate;

  DailyNutritionNotifier({
    required NutritionRepository repository,
    required DateTime initialDate,
    required String userId,
  })  : _repository = repository,
        _currentDate = initialDate,
        _userId = userId,
        super(const AsyncValue.loading()) {
    if (_userId.isNotEmpty) {
      _loadDailyData();
    }
  }

  Future<void> _loadDailyData() async {
    try {
      final data = await _repository.getDailyNutritionData(_currentDate);
      final dailyData = data ?? DailyNutritionData(date: _currentDate);
      if (!mounted) return;
      state = AsyncValue.data(dailyData);
    } catch (e, st) {
      if (!mounted) return;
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
      if (!mounted) return;
      state = AsyncValue.data(updated);
    } catch (e, st) {
      if (!mounted) return;
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> removeFoodConsumption(String consumptionId) async {
    final currentState = state;
    if (currentState is! AsyncData) return;

    try {
      final updated = currentState.value!.removeFoodConsumption(consumptionId);
      await _repository.saveDailyNutritionData(updated);
      if (!mounted) return;
      state = AsyncValue.data(updated);
    } catch (e, st) {
      if (!mounted) return;
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateWaterGlasses(int glasses) async {
    final currentState = state;
    if (currentState is! AsyncData) return;

    try {
      final updated = currentState.value!.updateWaterGlasses(glasses);
      await _repository.saveDailyNutritionData(updated);
      if (!mounted) return;
      state = AsyncValue.data(updated);
    } catch (e, st) {
      if (!mounted) return;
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
    final userId = ref.watch(authProvider.select((s) => s.user?.id));
    if (userId == null) {
      return HistoricalProgressNotifier(
        ref.watch(nutritionRepositoryProvider),
        '',
      );
    }
    return HistoricalProgressNotifier(
      ref.watch(nutritionRepositoryProvider),
      userId,
    );
  },
);

class HistoricalProgressNotifier extends StateNotifier<AsyncValue<NutritionHistoryData>> {
  final NutritionRepository _repository;
  final String _userId;

  HistoricalProgressNotifier(this._repository, this._userId)
      : super(const AsyncValue.loading()) {
    if (_userId.isNotEmpty) {
      _loadHistory();
    }
  }

  Future<void> _loadHistory() async {
    try {
      final history = await _repository.getHistoricalProgress();
      if (!mounted) return;
      state = AsyncValue.data(history);
    } catch (e, st) {
      if (!mounted) return;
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
      name: 'Grilled Chicken',
      calories: 165,
      protein: 31,
      carbs: 0,
      fat: 3.6,
      category: 'Proteins',
      imageUrl: 'https://via.placeholder.com/150?text=Chicken',
    ),
    FoodItem(
      id: '2',
      name: 'White Rice',
      calories: 130,
      protein: 2.7,
      carbs: 28,
      fat: 0.3,
      category: 'Grains',
      imageUrl: 'https://via.placeholder.com/150?text=Rice',
    ),
    FoodItem(
      id: '3',
      name: 'Broccoli',
      calories: 34,
      protein: 2.8,
      carbs: 7,
      fat: 0.4,
      category: 'Vegetables',
      imageUrl: 'https://via.placeholder.com/150?text=Broccoli',
    ),
    FoodItem(
      id: '4',
      name: 'Apple',
      calories: 52,
      protein: 0.3,
      carbs: 14,
      fat: 0.2,
      category: 'Fruits',
      imageUrl: 'https://via.placeholder.com/150?text=Apple',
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


