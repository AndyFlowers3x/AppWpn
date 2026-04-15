import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/meal_plan_models.dart';
import 'cart_provider.dart';
import 'daily_nutrition_provider.dart';

class MealPlanNotifier extends StateNotifier<WeeklyMealPlanModel?> {
  final Ref ref;

  MealPlanNotifier(this.ref) : super(null) {
    _loadPlan();
  }

  static const _planKey = 'saved_weekly_plan';

  Future<void> _loadPlan() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_planKey);
      if (jsonString != null) {
        state = WeeklyMealPlanModel.fromJson(jsonDecode(jsonString));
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
  // Generate weekly plan purely based on cart
  void generateWeeklyPlanAutomatically() {
    final cartItems = ref.read(cartProvider);
    if (cartItems.isEmpty) return; // Validación: no generar sin carrito

    final nutritionGoal = ref.read(dailyNutritionTargetsProvider);
    
    // Convertir cartItems a una lista que podamos utilizar
    List<CartItemModel> availableCart = List.from(cartItems);

    List<DailyMealPlanModel> weeklyPlans = [];

    for (int day = 0; day < 7; day++) {
        List<CartItemModel> breakfastItems = [];
        List<CartItemModel> lunchItems = [];
        List<CartItemModel> dinnerItems = [];
        
        // Simulación de combinación inteligente y porciones (100-200g)
        for (var i = 0; i < availableCart.length; i++) {
            var item = availableCart[i];
            
            // Distribuimos para dar variedad entre días según el ID
            if ((i + day) % 2 == 0 && item.food.category == 'Proteínas') {
                lunchItems.add(CartItemModel(id: '${item.id}_lunch_$day', food: item.food, quantity: 150));
            } else if ((i + day) % 2 != 0 && item.food.category == 'Proteínas') {
                dinnerItems.add(CartItemModel(id: '${item.id}_dinner_$day', food: item.food, quantity: 150));
            } else if (item.food.category == 'Carbohidratos') {
                if (day % 2 == 0) {
                    breakfastItems.add(CartItemModel(id: '${item.id}_bfast_$day', food: item.food, quantity: 50));
                } else {
                    lunchItems.add(CartItemModel(id: '${item.id}_lunch_c_$day', food: item.food, quantity: 100));
                }
            } else if (item.food.category == 'Vegetales') {
                dinnerItems.add(CartItemModel(id: '${item.id}_dinner_v_$day', food: item.food, quantity: 100));
            } else if (item.food.category == 'Frutas' || item.food.category == 'Lácteos') {
                breakfastItems.add(CartItemModel(id: '${item.id}_bfast_f_$day', food: item.food, quantity: 100));
            } else {
                // Fats / others
                lunchItems.add(CartItemModel(id: '${item.id}_lunch_o_$day', food: item.food, quantity: 20));
            }
        }
        
        // Si las comidas quedan vacías aseguramos que tengan algo mock para evitar plan vacío visible
        if (breakfastItems.isEmpty && availableCart.isNotEmpty) {
           breakfastItems.add(CartItemModel(id: 'dummy_b_$day', food: availableCart.first.food, quantity: 50));
        }
        if (lunchItems.isEmpty && availableCart.isNotEmpty) {
           lunchItems.add(CartItemModel(id: 'dummy_l_$day', food: availableCart.last.food, quantity: 100));
        }

        final dailyPlan = DailyMealPlanModel(
            id: 'day_${day+1}',
            date: DateTime.now().add(Duration(days: day)),
            meals: [
                MealModel(id: 'm1_$day', name: 'Desayuno', items: breakfastItems),
                MealModel(id: 'm2_$day', name: 'Almuerzo', items: lunchItems),
                MealModel(id: 'm3_$day', name: 'Cena', items: dinnerItems),
            ],
            targetCalories: nutritionGoal.targetCalories,
            targetProtein: nutritionGoal.targetProtein,
        );

        weeklyPlans.add(dailyPlan);
    }

    final newPlan = WeeklyMealPlanModel(
        id: 'week_plan_${DateTime.now().millisecondsSinceEpoch}',
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 6)),
        dailyPlans: weeklyPlans,
    );
    state = newPlan;
    _savePlan(newPlan);
  }

  // Generación Manual
  void createManualPlanIfNull() {
      if (state != null) return;
      
      final nutritionGoal = ref.read(dailyNutritionTargetsProvider);
      
      List<DailyMealPlanModel> weeklyPlans = [];
      for (int day = 0; day < 7; day++) {
        weeklyPlans.add(
            DailyMealPlanModel(
                id: 'day_${day+1}',
                date: DateTime.now().add(Duration(days: day)),
                meals: [
                    MealModel(id: 'm1_$day', name: 'Desayuno', items: const []),
                    MealModel(id: 'm2_$day', name: 'Almuerzo', items: const []),
                    MealModel(id: 'm3_$day', name: 'Cena', items: const []),
                ],
                targetCalories: nutritionGoal.targetCalories,
                targetProtein: nutritionGoal.targetProtein,
            )
        );
      }

      final newPlan = WeeklyMealPlanModel(
        id: 'week_plan_${DateTime.now().millisecondsSinceEpoch}',
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 6)),
        dailyPlans: weeklyPlans,
      );
      state = newPlan;
      _savePlan(newPlan);
  }

  void addFoodToMeal(int dayIndex, int mealIndex, FoodItemModel food, double quantity) {
      if (state == null) return;
      if (ref.read(completedDaysProvider).contains(dayIndex)) return; // Bloquear agregar en días listos

      final currentWeek = state!;
      final currentDay = currentWeek.dailyPlans[dayIndex];
      final currentMeal = currentDay.meals[mealIndex];

      final newItem = CartItemModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        food: food,
        quantity: quantity,
      );

      final newMeal = MealModel(
          id: currentMeal.id,
          name: currentMeal.name,
          items: [...currentMeal.items, newItem]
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

  void removeFoodFromMeal(int dayIndex, int mealIndex, String cartItemId) {
      if (state == null) return;
      if (ref.read(completedDaysProvider).contains(dayIndex)) return; // Bloquear quitar en días listos
      
      final currentWeek = state!;
      final currentDay = currentWeek.dailyPlans[dayIndex];
      final currentMeal = currentDay.meals[mealIndex];

      final newItems = currentMeal.items.where((item) => item.id != cartItemId).toList();

      final newMeal = MealModel(
          id: currentMeal.id,
          name: currentMeal.name,
          items: newItems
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

  Future<void> clearPlan() async {
      state = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_planKey);
  }
}

final mealPlanProvider = StateNotifierProvider<MealPlanNotifier, WeeklyMealPlanModel?>((ref) {
  return MealPlanNotifier(ref);
});

// ── Day Lock Logic ──────────────────────────────────────────────
// Calculates which day (0-6) the plan is on based on today's date.
final activeDayIndexProvider = Provider<int>((ref) {
  final plan = ref.watch(mealPlanProvider);
  if (plan == null) return 0;
  final today = DateTime.now();
  final start = plan.startDate;
  final diff = today.difference(DateTime(start.year, start.month, start.day)).inDays;
  return diff.clamp(0, 6);
});

// Tracks which days have been manually marked as completed.
final completedDaysProvider = StateNotifierProvider<CompletedDaysNotifier, Set<int>>((ref) {
  return CompletedDaysNotifier();
});

class CompletedDaysNotifier extends StateNotifier<Set<int>> {
  CompletedDaysNotifier() : super({}) {
    _loadCompletedDays();
  }

  static const _completedKey = 'completed_days_set';

  Future<void> _loadCompletedDays() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_completedKey) ?? [];
      state = list.map((e) => int.parse(e)).toSet();
    } catch (_) {}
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

// Helper provider for current view day index
final currentDayIndexProvider = StateProvider<int>((ref) => 0);
