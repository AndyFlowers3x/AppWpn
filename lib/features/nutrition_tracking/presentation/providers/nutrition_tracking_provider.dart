import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/nutrition_models.dart';
import '../../data/repositories/nutrition_history_repository.dart';
import '../../../meals/presentation/providers/meals_provider.dart';
import '../../../../shared/models/macronutrients.dart';
import '../../domain/logic/nutrition_insights_engine.dart';

final nutritionHistoryRepositoryProvider = Provider((ref) => NutritionHistoryRepository());

class NutritionTrackingNotifier extends StateNotifier<AsyncValue<Map<DateTime, DailyNutritionSummary>>> {
  final NutritionHistoryRepository _repository;
  final Ref _ref;

  NutritionTrackingNotifier(this._repository, this._ref) : super(const AsyncValue.loading()) {
    _init();
  }

  void _init() async {
    state = const AsyncValue.loading();
    try {
      final targets = _ref.read(dailyTargetsProvider);
      final targetMacros = Macronutrients(
        protein: targets.targetProtein,
        carbs: targets.targetCarbs,
        fat: targets.targetFat,
        calories: targets.targetCalories,
      );
      final history = await _repository.getHistory(targetMacros);
      if (!mounted) return;
      state = AsyncValue.data(history);
    } catch (e, st) {
      if (!mounted) return;
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addRecord(NutritionRecord record) async {
    try {
      await _repository.addRecord(record);
      _init(); // Refresh history
    } catch (e) {
      // Handle error
    }
  }
}

final nutritionTrackingProvider = StateNotifierProvider<NutritionTrackingNotifier, AsyncValue<Map<DateTime, DailyNutritionSummary>>>((ref) {
  return NutritionTrackingNotifier(ref.watch(nutritionHistoryRepositoryProvider), ref);
});

final nutritionHistoryProvider = FutureProvider<NutritionHistoricalProgress>((ref) async {
  final repository = ref.watch(nutritionHistoryRepositoryProvider);
  final targets = ref.watch(dailyTargetsProvider);
  final targetMacros = Macronutrients(
    protein: targets.targetProtein,
    carbs: targets.targetCarbs,
    fat: targets.targetFat,
    calories: targets.targetCalories,
  );
  return await repository.getHistoricalProgress(targetMacros);
});

final currentDayNutritionProvider = Provider<DailyNutritionSummary?>((ref) {
  final history = ref.watch(nutritionTrackingProvider);
  return history.when(
    data: (data) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      return data[today] ?? DailyNutritionSummary(
        date: today,
        records: [],
        targetMacros: Macronutrients(
          protein: ref.read(dailyTargetsProvider).targetProtein,
          carbs: ref.read(dailyTargetsProvider).targetCarbs,
          fat: ref.read(dailyTargetsProvider).targetFat,
          calories: ref.read(dailyTargetsProvider).targetCalories,
        ),
      );
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

final assistantInsightsProvider = Provider<List<AssistantInsight>>((ref) {
  final summary = ref.watch(currentDayNutritionProvider);
  if (summary == null) return [];
  return NutritionInsightsEngine.generateDailyInsights(summary);
});

final trendInsightProvider = Provider<AssistantInsight?>((ref) {
  final progress = ref.watch(nutritionHistoryProvider).value;
  if (progress == null) return null;
  return NutritionInsightsEngine.generateTrendInsight(progress);
});
