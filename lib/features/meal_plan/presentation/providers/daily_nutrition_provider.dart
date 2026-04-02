import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../dashboard/presentation/screens/dashboard_screen.dart';

class DailyNutritionState {
  final double targetCalories;
  final double targetProtein;
  final double targetCarbs;
  final double targetFats;
  
  const DailyNutritionState({
    required this.targetCalories,
    required this.targetProtein,
    required this.targetCarbs,
    required this.targetFats,
  });
}

final dailyNutritionTargetsProvider = Provider<DailyNutritionState>((ref) {
  final user = ref.watch(authProvider).user;
  
  if (user == null) {
    return DailyNutritionState(
      targetCalories: AppConstants.defaultDailyCalories.toDouble(),
      targetProtein: AppConstants.defaultProteinGoal,
      targetCarbs: AppConstants.defaultCarbsGoal,
      targetFats: AppConstants.defaultFatGoal,
    );
  }

  return DailyNutritionState(
    targetCalories: NutritionCalculator.getDailyCalories(user).toDouble(),
    targetProtein: NutritionCalculator.getProteinGrams(user),
    targetCarbs: NutritionCalculator.getCarbsGrams(user),
    targetFats: NutritionCalculator.getFatGrams(user),
  );
});
