import 'meal.dart';

class DailyLog {
  final String id;
  final DateTime date;
  final List<Meal> meals;
  final double weight;

  DailyLog({
    required this.id,
    required this.date,
    this.meals = const [],
    this.weight = 0.0,
  });

  int get totalCalories => meals.fold(0, (sum, meal) => sum + meal.totalCalories);
  double get totalProtein => meals.fold(0, (sum, meal) => sum + meal.totalProtein);
  double get totalCarbs => meals.fold(0, (sum, meal) => sum + meal.totalCarbs);
  double get totalFat => meals.fold(0, (sum, meal) => sum + meal.totalFat);
}
