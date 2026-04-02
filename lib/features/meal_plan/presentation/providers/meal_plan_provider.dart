import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/meal_plan_models.dart';
import 'cart_provider.dart';
import 'daily_nutrition_provider.dart';

class MealPlanNotifier extends StateNotifier<WeeklyMealPlanModel?> {
  final Ref ref;

  MealPlanNotifier(this.ref) : super(null);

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

    state = WeeklyMealPlanModel(
        id: 'week_plan_${DateTime.now().millisecondsSinceEpoch}',
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 6)),
        dailyPlans: weeklyPlans,
    );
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

      state = WeeklyMealPlanModel(
        id: 'week_plan_${DateTime.now().millisecondsSinceEpoch}',
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 6)),
        dailyPlans: weeklyPlans,
      );
  }

  void addFoodToMeal(int dayIndex, int mealIndex, FoodItemModel food, double quantity) {
      if (state == null) return;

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

      state = WeeklyMealPlanModel(
          id: currentWeek.id,
          startDate: currentWeek.startDate,
          endDate: currentWeek.endDate,
          dailyPlans: newDailyPlans,
      );
  }

  void removeFoodFromMeal(int dayIndex, int mealIndex, String cartItemId) {
      if (state == null) return;
      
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

      state = WeeklyMealPlanModel(
          id: currentWeek.id,
          startDate: currentWeek.startDate,
          endDate: currentWeek.endDate,
          dailyPlans: newDailyPlans,
      );
  }

  void clearPlan() {
      state = null;
  }
}

final mealPlanProvider = StateNotifierProvider<MealPlanNotifier, WeeklyMealPlanModel?>((ref) {
  return MealPlanNotifier(ref);
});

// Helper provider for current view day index
final currentDayIndexProvider = StateProvider<int>((ref) => 0);
