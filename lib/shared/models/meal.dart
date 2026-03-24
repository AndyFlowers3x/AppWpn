import 'food_item.dart';

class Meal {
  final String id;
  final String type; // breakfast, lunch, dinner, snack
  final DateTime date;
  final List<FoodItem> foods;

  Meal({
    required this.id,
    required this.type,
    required this.date,
    this.foods = const [],
  });

  int get totalCalories => foods.fold(0, (sum, food) => sum + food.calories);
  double get totalProtein => foods.fold(0, (sum, food) => sum + food.protein);
  double get totalCarbs => foods.fold(0, (sum, food) => sum + food.carbs);
  double get totalFat => foods.fold(0, (sum, food) => sum + food.fat);

  Meal copyWith({
    String? type,
    DateTime? date,
    List<FoodItem>? foods,
  }) {
    return Meal(
      id: id,
      type: type ?? this.type,
      date: date ?? this.date,
      foods: foods ?? this.foods,
    );
  }
}
