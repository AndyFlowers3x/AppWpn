import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/models/daily_log.dart';
import '../../../../shared/models/meal.dart';
import '../../../../shared/models/food_item.dart';
import '../../../../core/constants/app_constants.dart';

class DashboardState {
  final bool isLoading;
  final DailyLog? todayLog;
  final int targetCalories;
  final double targetProtein;
  final double targetCarbs;
  final double targetFat;

  DashboardState({
    this.isLoading = true,
    this.todayLog,
    this.targetCalories = AppConstants.defaultDailyCalories,
    this.targetProtein = AppConstants.defaultProteinGoal,
    this.targetCarbs = AppConstants.defaultCarbsGoal,
    this.targetFat = AppConstants.defaultFatGoal,
  });

  DashboardState copyWith({
    bool? isLoading,
    DailyLog? todayLog,
    int? targetCalories,
    double? targetProtein,
    double? targetCarbs,
    double? targetFat,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      todayLog: todayLog ?? this.todayLog,
      targetCalories: targetCalories ?? this.targetCalories,
      targetProtein: targetProtein ?? this.targetProtein,
      targetCarbs: targetCarbs ?? this.targetCarbs,
      targetFat: targetFat ?? this.targetFat,
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  DashboardNotifier() : super(DashboardState()) {
    _loadMockData();
  }

  Future<void> _loadMockData() async {
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(milliseconds: 500)); // Simulate API call

    final mockBreakfast = Meal(
      id: 'm1',
      type: 'Breakfast',
      date: DateTime.now(),
      foods: [
        FoodItem(
          id: 'f1',
          name: 'Oatmeal with apple',
          calories: 320,
          protein: 12,
          carbs: 54,
          fat: 6,
          category: 'Cereals',
        ),
      ],
    );

    final mockLog = DailyLog(
      id: 'dl1',
      date: DateTime.now(),
      meals: [mockBreakfast],
      weight: 75.5,
    );

    state = state.copyWith(
      isLoading: false,
      todayLog: mockLog,
      targetCalories: 2000,
      targetProtein: 150,
      targetCarbs: 200,
      targetFat: 65,
    );
  }
}

final dashboardProvider = StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  return DashboardNotifier();
});
