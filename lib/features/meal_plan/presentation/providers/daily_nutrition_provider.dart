import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../core/utils/nutrition_logic.dart';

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
    targetCalories: NutritionLogic.getDailyCalories(user).toDouble(),
    targetProtein: NutritionLogic.getProteinGrams(user),
    targetCarbs: NutritionLogic.getCarbsGrams(user),
    targetFats: NutritionLogic.getFatGrams(user),
  );
});
