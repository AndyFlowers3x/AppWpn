class FoodItemModel {
  final String id;
  final String name;
  final String category;
  final String imageUrl;
  final double calories;
  final double protein;
  final double carbs;
  final double fats;
  final double fiber; // Added fiber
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
    this.fiber = 0.0,
    required this.unit,
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'category': category, 'imageUrl': imageUrl,
    'calories': calories, 'protein': protein, 'carbs': carbs, 'fats': fats, 
    'fiber': fiber, 'unit': unit
  };

  factory FoodItemModel.fromJson(Map<String, dynamic> json) => FoodItemModel(
    id: json['id'], name: json['name'], category: json['category'],
    imageUrl: json['imageUrl'], calories: json['calories'].toDouble(), 
    protein: json['protein'].toDouble(), carbs: json['carbs'].toDouble(), 
    fats: json['fats'].toDouble(), 
    fiber: json['fiber']?.toDouble() ?? 0.0,
    unit: json['unit'],
  );
}

class CartItemModel {
  final String id;
  final FoodItemModel food;
  final double quantity; // in grams, ml, or units
  final bool isCompleted;

  const CartItemModel({
    required this.id,
    required this.food,
    required this.quantity,
    this.isCompleted = false,
  });

  CartItemModel copyWith({
    String? id,
    FoodItemModel? food,
    double? quantity,
    bool? isCompleted,
  }) {
    return CartItemModel(
      id: id ?? this.id,
      food: food ?? this.food,
      quantity: quantity ?? this.quantity,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'food': food.toJson(), 'quantity': quantity, 'isCompleted': isCompleted
  };

  factory CartItemModel.fromJson(Map<String, dynamic> json) => CartItemModel(
    id: json['id'], food: FoodItemModel.fromJson(json['food']), quantity: json['quantity'].toDouble(), isCompleted: json['isCompleted'] ?? false
  );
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

  MealModel copyWith({
    String? id,
    String? name,
    List<CartItemModel>? items,
  }) {
    return MealModel(
      id: id ?? this.id,
      name: name ?? this.name,
      items: items ?? this.items,
    );
  }

  double get totalCalories => items.fold(0, (sum, item) => sum + (item.food.calories * item.quantity * 4.53592));
  double get totalProtein => items.fold(0, (sum, item) => sum + (item.food.protein * item.quantity * 4.53592));
  double get totalCarbs => items.fold(0, (sum, item) => sum + (item.food.carbs * item.quantity * 4.53592));
  double get totalFats => items.fold(0, (sum, item) => sum + (item.food.fats * item.quantity * 4.53592));
  double get totalFiber => items.fold(0, (sum, item) => sum + (item.food.fiber * item.quantity * 4.53592));
  double get totalFat => totalFats;

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'items': items.map((i) => i.toJson()).toList()
  };

  factory MealModel.fromJson(Map<String, dynamic> json) => MealModel(
    id: json['id'], name: json['name'], 
    items: (json['items'] as List).map((i) => CartItemModel.fromJson(i)).toList()
  );
}

class DailyMealPlanModel {
  final String id;
  final DateTime date;
  final List<MealModel> meals;
  final double targetCalories;
  final double targetProtein;
  final double targetCarbs;
  final double targetFat;

  const DailyMealPlanModel({
    required this.id,
    required this.date,
    required this.meals,
    required this.targetCalories,
    required this.targetProtein,
    this.targetCarbs = 0.0,
    this.targetFat = 0.0,
  });

  DailyMealPlanModel copyWith({
    String? id,
    DateTime? date,
    List<MealModel>? meals,
    double? targetCalories,
    double? targetProtein,
    double? targetCarbs,
    double? targetFat,
  }) {
    return DailyMealPlanModel(
      id: id ?? this.id,
      date: date ?? this.date,
      meals: meals ?? this.meals,
      targetCalories: targetCalories ?? this.targetCalories,
      targetProtein: targetProtein ?? this.targetProtein,
      targetCarbs: targetCarbs ?? this.targetCarbs,
      targetFat: targetFat ?? this.targetFat,
    );
  }

  double get totalCalories => meals.fold(0, (sum, meal) => sum + meal.totalCalories);
  double get totalProtein => meals.fold(0, (sum, meal) => sum + meal.totalProtein);
  double get totalCarbs => meals.fold(0, (sum, meal) => sum + meal.totalCarbs);
  double get totalFats => meals.fold(0, (sum, meal) => sum + meal.totalFats);
  double get totalFiber => meals.fold(0, (sum, meal) => sum + meal.totalFiber);
  double get totalFat => totalFats;

  Map<String, dynamic> toJson() => {
    'id': id, 'date': date.toIso8601String(), 
    'meals': meals.map((m) => m.toJson()).toList(), 
    'targetCalories': targetCalories, 'targetProtein': targetProtein, 
    'targetCarbs': targetCarbs, 'targetFat': targetFat
  };

  factory DailyMealPlanModel.fromJson(Map<String, dynamic> json) => DailyMealPlanModel(
    id: json['id'], date: DateTime.parse(json['date']),
    meals: (json['meals'] as List).map((m) => MealModel.fromJson(m)).toList(),
    targetCalories: json['targetCalories'].toDouble(),
    targetProtein: json['targetProtein'].toDouble(),
    targetCarbs: json['targetCarbs']?.toDouble() ?? 0.0,
    targetFat: json['targetFat']?.toDouble() ?? 0.0,
  );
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

  WeeklyMealPlanModel copyWith({
    String? id,
    DateTime? startDate,
    DateTime? endDate,
    List<DailyMealPlanModel>? dailyPlans,
  }) {
    return WeeklyMealPlanModel(
      id: id ?? this.id,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      dailyPlans: dailyPlans ?? this.dailyPlans,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'startDate': startDate.toIso8601String(), 'endDate': endDate.toIso8601String(),
    'dailyPlans': dailyPlans.map((d) => d.toJson()).toList()
  };

  factory WeeklyMealPlanModel.fromJson(Map<String, dynamic> json) => WeeklyMealPlanModel(
    id: json['id'], startDate: DateTime.parse(json['startDate']), endDate: DateTime.parse(json['endDate']),
    dailyPlans: (json['dailyPlans'] as List).map((d) => DailyMealPlanModel.fromJson(d)).toList()
  );
}
