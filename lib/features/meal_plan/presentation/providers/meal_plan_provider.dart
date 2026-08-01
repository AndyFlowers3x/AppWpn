import 'dart:convert';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/meal_plan_models.dart';
import '../../domain/engine/recipe_engine.dart';
import 'cart_provider.dart';
import 'daily_nutrition_provider.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../progress/presentation/providers/weekly_summary_provider.dart';

class MealPlanNotifier extends StateNotifier<WeeklyMealPlanModel?> {
  final Ref ref;
  final String? _userId;

  String get _planKey => 'saved_weekly_plan_$_userId';

  MealPlanNotifier(this.ref, this._userId) : super(null) {
    if (_userId != null) {
      _loadPlan();
    }
  }

  Future<void> _loadPlan() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_planKey);
      if (jsonString != null) {
        final plan = WeeklyMealPlanModel.fromJson(jsonDecode(jsonString));
        if (plan.dailyPlans.length != 7) {
            state = null;
            await prefs.remove(_planKey);
        } else {
            state = plan;
        }
      } else {
        state = null;
      }
    } catch (e) {
      // Ignorar fallback si falla el local storage
    }
  }

  Future<void> _savePlan(WeeklyMealPlanModel plan) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_planKey, jsonEncode(plan.toJson()));
    } catch (e) {}
  }
  // Generate weekly plan using the internal RecipeEngine
  void generateWeeklyPlanAutomatically({
    double targetCalories = 2000,
    int mealsPerDay = 3,
    int durationDays = 7,
  }) {
    final cartItems = ref.read(cartProvider);
    if (cartItems.isEmpty) return;

    final user = ref.read(authProvider).user;
    final userGoal = user?.goal ?? 'maintenance';

    final engine = RecipeEngine(cartItems: cartItems, userGoal: userGoal);

    final newPlan = engine.generateWeeklyPlan(
      targetCalories: targetCalories,
      targetProtein: targetCalories * 0.25 / 4, // Simple macro estimation
      durationDays: durationDays,
      mealsPerDay: mealsPerDay,
    );

    state = newPlan;
    _savePlan(newPlan);
  }

  // Generación Manual
  void createManualPlanIfNull({
    double targetCalories = 2000,
    int mealsPerDay = 3,
    int durationDays = 7,
  }) {
      List<DailyMealPlanModel> weeklyPlans = [];
      final now = DateTime.now();
      
      for (int day = 0; day < durationDays; day++) {
        List<MealModel> meals = [];
        for (int m = 0; m < mealsPerDay; m++) {
          String mealName = 'Meal ${m + 1}';
          if (mealsPerDay == 3) {
            mealName = ['Breakfast', 'Lunch', 'Dinner'][m];
          } else if (mealsPerDay == 4) {
            mealName = ['Breakfast', 'Lunch', 'Dinner', 'Snack'][m];
          } else if (mealsPerDay == 5) {
            mealName = ['Breakfast', 'Lunch', 'Dinner', 'Snack 1', 'Snack 2'][m];
          }
          
          meals.add(MealModel(
            id: 'm_${day}_$m',
            name: mealName,
            items: const [],
          ));
        }

        weeklyPlans.add(
            DailyMealPlanModel(
                id: 'day_${day+1}',
                date: now.add(Duration(days: day)),
                meals: meals,
                targetCalories: targetCalories,
                targetProtein: targetCalories * 0.25 / 4,
            )
        );
      }

      final newPlan = WeeklyMealPlanModel(
        id: 'week_plan_${now.millisecondsSinceEpoch}',
        startDate: now,
        endDate: now.add(Duration(days: durationDays - 1)),
        dailyPlans: weeklyPlans,
      );
      state = newPlan;
      _savePlan(newPlan);
  }

  void updateMeal(int dayIndex, int mealIndex, String mealName, List<CartItemModel> newItems) {
      if (state == null) return;

      final currentWeek = state!;
      final currentDay = currentWeek.dailyPlans[dayIndex];
      final currentMeal = currentDay.meals[mealIndex];

      final newMeal = MealModel(
          id: currentMeal.id,
          name: mealName,
          items: newItems,
      );

      final newMeals = List<MealModel>.from(currentDay.meals);
      newMeals[mealIndex] = newMeal;

      final newDay = DailyMealPlanModel(
          id: currentDay.id,
          date: currentDay.date,
          meals: newMeals,
          targetCalories: currentDay.targetCalories,
          targetProtein: currentDay.targetProtein,
      );

      final newDailyPlans = List<DailyMealPlanModel>.from(currentWeek.dailyPlans);
      newDailyPlans[dayIndex] = newDay;

      final newPlan = WeeklyMealPlanModel(
          id: currentWeek.id,
          startDate: currentWeek.startDate,
          endDate: currentWeek.endDate,
          dailyPlans: newDailyPlans,
      );
      state = newPlan;
      _savePlan(newPlan);
  }

  void removeFoodFromMeal(int dayIndex, int mealIndex, String itemId) {
    if (state == null) return;
    final plan = state!;
    final newDailyPlans = List<DailyMealPlanModel>.from(plan.dailyPlans);
    final day = newDailyPlans[dayIndex];
    final newMeals = List<MealModel>.from(day.meals);
    final meal = newMeals[mealIndex];
    
    final newItems = meal.items.where((item) => item.id != itemId).toList();
    
    newMeals[mealIndex] = meal.copyWith(items: newItems);
    newDailyPlans[dayIndex] = day.copyWith(meals: newMeals);
    
    state = plan.copyWith(dailyPlans: newDailyPlans);
    _savePlan(state!);
  }

  void markItemCompleted(int dayIndex, int mealIndex, String itemId) {
    if (state == null) return;
    final plan = state!;
    final newDailyPlans = List<DailyMealPlanModel>.from(plan.dailyPlans);
    final day = newDailyPlans[dayIndex];
    final newMeals = List<MealModel>.from(day.meals);
    final meal = newMeals[mealIndex];
    final newItems = List<CartItemModel>.from(meal.items);

    final itemIndex = newItems.indexWhere((i) => i.id == itemId);
    if (itemIndex >= 0) {
      newItems[itemIndex] = newItems[itemIndex].copyWith(isCompleted: true);
      newMeals[mealIndex] = meal.copyWith(items: newItems);
      newDailyPlans[dayIndex] = day.copyWith(meals: newMeals);
      state = plan.copyWith(dailyPlans: newDailyPlans);
      _savePlan(state!);
    }
  }

  Future<void> clearPlan() async {
      state = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_planKey);
  }
}

final mealPlanProvider = StateNotifierProvider<MealPlanNotifier, WeeklyMealPlanModel?>((ref) {
  final userId = ref.watch(authProvider.select((s) => s.user?.id));
  return MealPlanNotifier(ref, userId);
});

// ── Completion Timestamps ─────────────────────────────────────
// Stores the exact DateTime when each day was marked completed.
// Used to enforce a 24-hour waiting period between day completions.

class CompletionTimestamp {
  final int dayIndex;
  final DateTime completedAt;
  const CompletionTimestamp({required this.dayIndex, required this.completedAt});
  
  Map<String, dynamic> toJson() => {
    'dayIndex': dayIndex,
    'completedAt': completedAt.toIso8601String(),
  };
  
  factory CompletionTimestamp.fromJson(Map<String, dynamic> json) => CompletionTimestamp(
    dayIndex: json['dayIndex'],
    completedAt: DateTime.parse(json['completedAt']),
  );
}

class CompletionTimestampsNotifier extends StateNotifier<Map<int, DateTime>> {
  final Ref ref;
  final String? _userId;
  
  String get _timestampKey => 'completion_timestamps_$_userId';
  
  CompletionTimestampsNotifier(this.ref, this._userId) : super({}) {
    if (_userId != null) {
      _load();
    }
  }
  
  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_timestampKey);
      if (jsonStr != null) {
        final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
        state = decoded.map((key, value) => MapEntry(int.parse(key), DateTime.parse(value as String)));
      }
    } catch (_) {
      state = {};
    }
  }
  
  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = state.map((key, value) => MapEntry(key.toString(), value.toIso8601String()));
      await prefs.setString(_timestampKey, jsonEncode(encoded));
    } catch (_) {}
  }
  
  Future<void> markDayCompleted(int dayIndex) async {
    final now = DateTime.now();
    state = {...state, dayIndex: now};
    await _save();
  }
  
  /// Returns null if no waiting period, or the DateTime when the next day unlocks
  DateTime? getNextUnlockTime(int completedDayIndex) {
    final completedAt = state[completedDayIndex];
    if (completedAt == null) return null;
    return completedAt.add(const Duration(hours: 24));
  }
  
  /// Check if the 24-hour window has passed since a specific day was completed
  bool isDayUnlocked(int dayIndex) {
    if (dayIndex == 0) return true; // Day 1 is always unlocked
    final previousDay = dayIndex - 1;
    final previousCompletedAt = state[previousDay];
    if (previousCompletedAt == null) return false; // Previous day not completed
    return DateTime.now().isAfter(previousCompletedAt.add(const Duration(hours: 24)));
  }
  
  /// Returns Duration remaining until next day unlocks (null if already unlocked)
  Duration? getTimeRemaining(int forDayIndex) {
    if (forDayIndex == 0) return null;
    final previousDay = forDayIndex - 1;
    final previousCompletedAt = state[previousDay];
    if (previousCompletedAt == null) return null;
    final unlockTime = previousCompletedAt.add(const Duration(hours: 24));
    final remaining = unlockTime.difference(DateTime.now());
    if (remaining.isNegative) return null;
    return remaining;
  }
  
  Future<void> clearTimestamps() async {
    state = {};
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_timestampKey);
  }
}

final completionTimestampsProvider = StateNotifierProvider<CompletionTimestampsNotifier, Map<int, DateTime>>((ref) {
  final userId = ref.watch(authProvider.select((s) => s.user?.id));
  return CompletionTimestampsNotifier(ref, userId);
});

// ── Day Lock Logic ──────────────────────────────────────────────
// Calculates which day (0-6) the plan is on based on completion timestamps.
// A day is "active" if: previous day is completed AND 24h have passed.
final activeDayIndexProvider = Provider<int>((ref) {
  final plan = ref.watch(mealPlanProvider);
  if (plan == null) return 0;
  
  final completed = ref.watch(completedDaysProvider);
  final timestamps = ref.watch(completionTimestampsProvider);
  
  if (completed.isEmpty) return 0;
  
  // Find the highest completed day
  int maxCompleted = completed.reduce((a, b) => a > b ? a : b);
  
  // The next potential day
  int nextDay = maxCompleted + 1;
  if (nextDay > 6) return 6; // Cap at day 7
  
  // Check if 24h have passed since last completion
  final lastCompletedAt = timestamps[maxCompleted];
  if (lastCompletedAt != null) {
    final unlockTime = lastCompletedAt.add(const Duration(hours: 24));
    if (DateTime.now().isBefore(unlockTime)) {
      // Still in waiting period - active day stays at the completed day
      // but user can VIEW the next day (read-only)
      return maxCompleted;
    }
  }
  
  return nextDay.clamp(0, 6);
});

// Tracks which days have been manually marked as completed.
final completedDaysProvider = StateNotifierProvider<CompletedDaysNotifier, Set<int>>((ref) {
  final userId = ref.watch(authProvider.select((s) => s.user?.id));
  return CompletedDaysNotifier(ref, userId);
});

class CompletedDaysNotifier extends StateNotifier<Set<int>> {
  final Ref ref;
  final String? _userId;

  String get _completedKey => 'completed_days_set_$_userId';

  CompletedDaysNotifier(this.ref, this._userId) : super({}) {
    if (_userId != null) {
      _loadCompletedDays();
    }
  }

  Future<void> _loadCompletedDays() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_completedKey) ?? [];
      state = list.map((e) => int.parse(e)).toSet();
    } catch (_) {
      state = {};
    }
  }

  Future<void> _saveCompletedDays(Set<int> days) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_completedKey, days.map((e) => e.toString()).toList());
    } catch (_) {}
  }

  void markCompleted(int dayIndex) {
    state = {...state, dayIndex};
    _saveCompletedDays(state);
  }

  bool isCompleted(int dayIndex) => state.contains(dayIndex);
}

// ── Meal Plan Streak Provider ─────────────────────────────────
// Tracks consecutive days completed in the current meal plan specifically.
class MealPlanStreakNotifier extends StateNotifier<int> {
  final Ref ref;
  final String? _userId;
  
  String get _streakKey => 'meal_plan_streak_$_userId';
  String get _lastCompletionKey => 'meal_plan_last_completion_$_userId';
  
  MealPlanStreakNotifier(this.ref, this._userId) : super(0) {
    if (_userId != null) {
      _load();
    }
  }
  
  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      state = prefs.getInt(_streakKey) ?? 0;
      
      // Check if streak should be reset (more than 48h since last completion)
      final lastStr = prefs.getString(_lastCompletionKey);
      if (lastStr != null) {
        final last = DateTime.parse(lastStr);
        if (DateTime.now().difference(last).inHours > 48) {
          state = 0;
          await prefs.setInt(_streakKey, 0);
        }
      }
    } catch (_) {
      state = 0;
    }
  }
  
  Future<void> incrementStreak() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      final todayKey = '${now.year}-${now.month}-${now.day}';
      final lastIncrement = prefs.getString('meal_streak_last_inc_${_userId ?? ""}');
      
      if (lastIncrement != todayKey) {
        state = state + 1;
        await prefs.setInt(_streakKey, state);
        await prefs.setString(_lastCompletionKey, now.toIso8601String());
        await prefs.setString('meal_streak_last_inc_${_userId ?? ""}', todayKey);
        
        // Also increment the global streak
        ref.read(validStreakProvider.notifier).incrementStreakToday();
      }
    } catch (_) {}
  }
  
  Future<void> resetStreak() async {
    state = 0;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_streakKey, 0);
    } catch (_) {}
  }
}

final mealPlanStreakProvider = StateNotifierProvider<MealPlanStreakNotifier, int>((ref) {
  final userId = ref.watch(authProvider.select((s) => s.user?.id));
  return MealPlanStreakNotifier(ref, userId);
});

// Helper provider for current view day index
final currentDayIndexProvider = StateProvider<int>((ref) => 0);

// ── Day Status Enum ─────────────────────────────────────────
enum DayStatus {
  completed,   // Day is done
  active,      // Currently available for interaction
  locked,      // Previous day not completed
  waitingPeriod, // Previous day completed but 24h haven't passed
}

// Provider that computes the status of each day
final dayStatusProvider = Provider.family<DayStatus, int>((ref, dayIndex) {
  final completed = ref.watch(completedDaysProvider);
  final timestamps = ref.watch(completionTimestampsProvider);
  
  if (completed.contains(dayIndex)) return DayStatus.completed;
  
  if (dayIndex == 0) {
    return completed.contains(0) ? DayStatus.completed : DayStatus.active;
  }
  
  final previousCompleted = completed.contains(dayIndex - 1);
  if (!previousCompleted) return DayStatus.locked;
  
  // Previous is completed - check 24h window
  final previousTimestamp = timestamps[dayIndex - 1];
  if (previousTimestamp != null) {
    final unlockTime = previousTimestamp.add(const Duration(hours: 24));
    if (DateTime.now().isBefore(unlockTime)) {
      return DayStatus.waitingPeriod;
    }
  }
  
  return DayStatus.active;
});
