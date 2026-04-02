class FoodItemModel {
  final String id;
  final String name;
  final String category;
  final String imageUrl;
  final double calories;
  final double protein;
  final double carbs;
  final double fats;
  final String unit;  // kg, g, unidad, litro

  const FoodItemModel({
    required this.id,
    required this.name,
    required this.category,
    required this.imageUrl,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.unit,
  });
}

class CartItemModel {
  final String id;
  final FoodItemModel food;
  final double quantity; // in grams, ml, or units

  const CartItemModel({
    required this.id,
    required this.food,
    required this.quantity,
  });
}

class MealModel {
  final String id;
  final String name; // e.g., 'Desayuno', 'Almuerzo'
  final List<CartItemModel> items;

  const MealModel({
    required this.id,
    required this.name,
    required this.items,
  });

  double get totalCalories => items.fold(0, (sum, item) => sum + (item.food.calories * item.quantity / 100)); // Assuming food calories are per 100g
  double get totalProtein => items.fold(0, (sum, item) => sum + (item.food.protein * item.quantity / 100));
  double get totalCarbs => items.fold(0, (sum, item) => sum + (item.food.carbs * item.quantity / 100));
  double get totalFats => items.fold(0, (sum, item) => sum + (item.food.fats * item.quantity / 100));
}

class DailyMealPlanModel {
  final String id;
  final DateTime date;
  final List<MealModel> meals;
  final double targetCalories;
  final double targetProtein;

  const DailyMealPlanModel({
    required this.id,
    required this.date,
    required this.meals,
    required this.targetCalories,
    required this.targetProtein,
  });

  double get totalCalories => meals.fold(0, (sum, meal) => sum + meal.totalCalories);
  double get totalProtein => meals.fold(0, (sum, meal) => sum + meal.totalProtein);
  double get totalCarbs => meals.fold(0, (sum, meal) => sum + meal.totalCarbs);
  double get totalFats => meals.fold(0, (sum, meal) => sum + meal.totalFats);
}

class WeeklyMealPlanModel {
  final String id;
  final DateTime startDate;
  final DateTime endDate;
  final List<DailyMealPlanModel> dailyPlans;

  const WeeklyMealPlanModel({
    required this.id,
    required this.startDate,
    required this.endDate,
    required this.dailyPlans,
  });
}
