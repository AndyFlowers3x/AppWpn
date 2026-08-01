import 'dart:math';
import '../models/recipe_model.dart';
import '../models/meal_plan_models.dart';
import '../data/recipe_db_breakfast.dart';
import '../data/recipe_db_lunch.dart';
import '../data/recipe_db_dinner.dart';

/// The internal recipe engine that generates coherent meal plans
/// based on available shopping cart items and user goals.
class RecipeEngine {
  final List<CartItemModel> cartItems;
  final String userGoal; // 'loss', 'gain', 'maintenance'
  final Random _rng = Random();

  RecipeEngine({required this.cartItems, required this.userGoal});

  /// Maps user goal string to engine affinity
  String get _goalAffinity {
    if (userGoal.toLowerCase().contains('loss') || userGoal.toLowerCase().contains('perder')) return 'loss';
    if (userGoal.toLowerCase().contains('gain') || userGoal.toLowerCase().contains('ganar') || userGoal.toLowerCase().contains('masa')) return 'gain';
    return 'any';
  }

  /// Returns all food categories present in the cart
  Set<String> get _cartCategories => cartItems.map((c) => c.food.category).toSet();

  /// Returns all food IDs present in the cart
  Set<String> get _cartFoodIds => cartItems.map((c) => c.food.id).toSet();

  /// Checks if a recipe can be fulfilled by the current cart
  bool _canFulfill(RecipeTemplate recipe) {
    for (final slot in recipe.ingredientSlots) {
      bool filled = false;
      for (final cat in slot.acceptedCategories) {
        if (_cartCategories.contains(cat)) { filled = true; break; }
      }
      if (!filled) return false;
    }
    return true;
  }

  /// Scores a recipe based on goal affinity and ingredient preference matching
  int _scoreRecipe(RecipeTemplate recipe) {
    int score = 0;
    // Goal affinity bonus
    if (recipe.goalAffinity == _goalAffinity) score += 10;
    if (recipe.goalAffinity == 'any') score += 5;
    // Preferred food ID match bonus
    for (final slot in recipe.ingredientSlots) {
      if (slot.preferredFoodIds != null) {
        for (final pid in slot.preferredFoodIds!) {
          if (_cartFoodIds.contains(pid)) { score += 3; break; }
        }
      }
    }
    // Add small random factor for variety
    score += _rng.nextInt(4);
    return score;
  }

  /// Finds the best cart item to fill a given slot
  CartItemModel _fillSlot(IngredientSlot slot, Set<String> usedIds) {
    // First try preferred IDs
    if (slot.preferredFoodIds != null) {
      for (final pid in slot.preferredFoodIds!) {
        final match = cartItems.where((c) => c.food.id == pid && !usedIds.contains(c.food.id)).toList();
        if (match.isNotEmpty) return match.first;
      }
    }
    // Then try by category
    for (final cat in slot.acceptedCategories) {
      final matches = cartItems.where((c) => c.food.category == cat && !usedIds.contains(c.food.id)).toList();
      if (matches.isNotEmpty) return matches[_rng.nextInt(matches.length)];
    }
    // Fallback: any from category (allow reuse)
    for (final cat in slot.acceptedCategories) {
      final matches = cartItems.where((c) => c.food.category == cat).toList();
      if (matches.isNotEmpty) return matches[_rng.nextInt(matches.length)];
    }
    // Last resort
    return cartItems[_rng.nextInt(cartItems.length)];
  }

  /// Converts a RecipeTemplate + cart into a MealModel
  MealModel _buildMeal(RecipeTemplate recipe, int dayIndex, double targetMealCalories) {
    final Set<String> usedIds = {};
    final items = <CartItemModel>[];
    double baseCalories = 0;

    for (final slot in recipe.ingredientSlots) {
      final cartItem = _fillSlot(slot, usedIds);
      usedIds.add(cartItem.food.id);
      double factor = slot.quantityLb * 4.53592;
      baseCalories += cartItem.food.calories * factor;

      items.add(CartItemModel(
        id: '${recipe.id}_${slot.label}_$dayIndex',
        food: cartItem.food,
        quantity: slot.quantityLb,
      ));
    }

    if (baseCalories > 0 && targetMealCalories > 0) {
      double scale = targetMealCalories / baseCalories;
      scale = scale.clamp(0.5, 2.5);

      for (int i = 0; i < items.length; i++) {
        items[i] = CartItemModel(
          id: items[i].id,
          food: items[i].food,
          quantity: items[i].quantity * scale,
        );
      }
    }

    return MealModel(id: '${recipe.id}_meal_$dayIndex', name: recipe.name, items: items);
  }

  /// Selects the best recipes for a given meal type, avoiding repeats
  List<RecipeTemplate> _selectRecipes(String mealType, int count, Set<String> usedRecipeIds) {
    final allRecipes = <RecipeTemplate>[
      if (mealType == 'breakfast') ...breakfastRecipes,
      if (mealType == 'lunch') ...lunchRecipes,
      if (mealType == 'dinner') ...dinnerRecipes,
    ];

    final fulfillable = allRecipes.where((r) => _canFulfill(r) && !usedRecipeIds.contains(r.id)).toList();
    fulfillable.sort((a, b) => _scoreRecipe(b).compareTo(_scoreRecipe(a)));

    final selected = <RecipeTemplate>[];
    for (final r in fulfillable) {
      if (selected.length >= count) break;
      selected.add(r);
    }

    // If not enough unique recipes, allow reuse from scored list
    if (selected.length < count) {
      final reusable = allRecipes.where((r) => _canFulfill(r)).toList();
      reusable.shuffle(_rng);
      for (final r in reusable) {
        if (selected.length >= count) break;
        if (!selected.any((s) => s.id == r.id)) selected.add(r);
      }
    }

    return selected;
  }

  /// Generate a full weekly plan
  WeeklyMealPlanModel generateWeeklyPlan({
    required double targetCalories,
    required double targetProtein,
    int durationDays = 7,
    int mealsPerDay = 3,
  }) {
    if (cartItems.isEmpty) throw Exception('Cart is empty');

    final usedBreakfast = <String>{};
    final usedLunch = <String>{};
    final usedDinner = <String>{};

    final dailyPlans = <DailyMealPlanModel>[];
    final now = DateTime.now();

    for (int day = 0; day < durationDays; day++) {
      List<MealModel> meals = [];
      
      for (int m = 0; m < mealsPerDay; m++) {
        String mealType = 'lunch';
        double calorieShare = 1.0 / mealsPerDay;

        if (mealsPerDay == 3) {
          if (m == 0) { mealType = 'breakfast'; calorieShare = 0.3; }
          else if (m == 1) { mealType = 'lunch'; calorieShare = 0.4; }
          else { mealType = 'dinner'; calorieShare = 0.3; }
        } else if (mealsPerDay == 4) {
          if (m == 0) { mealType = 'breakfast'; calorieShare = 0.25; }
          else if (m == 1) { mealType = 'lunch'; calorieShare = 0.35; }
          else if (m == 2) { mealType = 'dinner'; calorieShare = 0.25; }
          else { mealType = 'lunch'; calorieShare = 0.15; } // Snack
        } else if (mealsPerDay == 5) {
          if (m == 0) { mealType = 'breakfast'; calorieShare = 0.20; }
          else if (m == 1) { mealType = 'lunch'; calorieShare = 0.30; }
          else if (m == 2) { mealType = 'dinner'; calorieShare = 0.20; }
          else { mealType = 'lunch'; calorieShare = 0.15; } // Snack 1
        }

        final recipes = _selectRecipes(mealType, 1, 
          mealType == 'breakfast' ? usedBreakfast : 
          mealType == 'lunch' ? usedLunch : usedDinner);
        
        final recipe = recipes.isNotEmpty ? recipes.first : 
          (mealType == 'breakfast' ? breakfastRecipes.first : 
           mealType == 'lunch' ? lunchRecipes.first : dinnerRecipes.first);

        if (mealType == 'breakfast') usedBreakfast.add(recipe.id);
        else if (mealType == 'lunch') usedLunch.add(recipe.id);
        else usedDinner.add(recipe.id);

        meals.add(_buildMeal(recipe, day, targetCalories * calorieShare));
      }

      dailyPlans.add(DailyMealPlanModel(
        id: 'day_${day + 1}',
        date: now.add(Duration(days: day)),
        meals: meals,
        targetCalories: targetCalories,
        targetProtein: targetProtein,
      ));
    }

    return WeeklyMealPlanModel(
      id: 'week_plan_${now.millisecondsSinceEpoch}',
      startDate: now,
      endDate: now.add(Duration(days: durationDays - 1)),
      dailyPlans: dailyPlans,
    );
  }

  /// Get preparation steps for a recipe by meal name
  static List<String> getStepsForRecipe(String recipeName) {
    final all = [...breakfastRecipes, ...lunchRecipes, ...dinnerRecipes];
    final match = all.where((r) => r.name == recipeName).toList();
    if (match.isNotEmpty) return match.first.steps;
    return ['Prepare ingredients.', 'Cook thoroughly.', 'Serve fresh.'];
  }
}
