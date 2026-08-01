import 'package:uuid/uuid.dart';

import '../../models/bot_insight.dart';
import '../../models/daily_nutrition_data.dart';
import '../../models/historical_progress.dart';
import '../../models/macronutrients.dart';
import '../../models/nutrition_goals.dart';

/// Service to generate intelligent insights based on nutritional consumption
class InsightGenerationService {
  const InsightGenerationService();

  /// Generates insights based on current daily data
  List<BotInsight> generateDailyInsights(
    DailyNutritionData dailyData,
    NutritionGoals goals,
    NutritionHistoryData? history,
  ) {
    final insights = <BotInsight>[];

    if (dailyData.foodConsumptions.isEmpty) {
      insights.add(_createInsight(
        type: InsightType.suggestion,
        category: InsightCategory.general,
        message: "You haven't logged any food today. "
            "Start by logging your breakfast!",
        suggestion: "Log your first meal of the day",
      ));
      return insights;
    }

    final total = dailyData.totalMacros;
    final remaining = goals.targetMacros - total;

    // Calorie insights
    insights.addAll(_generateCalorieInsights(total, remaining, goals));

    // Macronutrient insights
    insights.addAll(_generateMacroInsights(total, remaining, goals));

    // Meal frequency insights
    insights.addAll(_generateMealFrequencyInsights(dailyData, goals));

    // Historical insights if data exists
    if (history != null) {
      insights.addAll(_generateHistoricalInsights(
        dailyData,
        history,
        goals,
      ));
    }

    return insights;
  }

  /// Generates weekly insights by analyzing trends
  List<BotInsight> generateWeeklyInsights(
    DateTime endDate,
    NutritionHistoryData history,
    NutritionGoals goals,
  ) {
    final insights = <BotInsight>[];
    final weekData = history.getWeekData(endDate);
    final daysWithRecords = history.getDaysWithRecordsInWeek(endDate);

    if (daysWithRecords == 0) {
      insights.add(_createInsight(
        type: InsightType.warning,
        category: InsightCategory.consistency,
        message: "You have no logs this week. "
            "Start logging your meals to get better insights.",
      ));
      return insights;
    }

    // Consistency analysis
    if (daysWithRecords >= 5) {
      insights.add(_createInsight(
        type: InsightType.achievement,
        category: InsightCategory.consistency,
        message: "Excellent consistency! You have logged $daysWithRecords days this week.",
        metric: "Consistency: ${(daysWithRecords / 7 * 100).toStringAsFixed(0)}%",
      ));
    }

    // Calorie trends
    final weeklyAvg = history.getWeeklyAverage(endDate);
    final caloriesDiff = weeklyAvg.calories - goals.dailyCalories;

    if (caloriesDiff < -500) {
      insights.add(_createInsight(
        type: InsightType.warning,
        category: InsightCategory.calories,
        message: "You are consuming ${caloriesDiff.abs().toInt()} calories "
            "less than your daily goal.",
        suggestion: "Consider increasing your nutritional intake",
      ));
    } else if (caloriesDiff > 500) {
      insights.add(_createInsight(
        type: InsightType.suggestion,
        category: InsightCategory.calories,
        message: "You are consuming more calories than planned. "
            "Weekly average: ${weeklyAvg.calories} cal",
        suggestion: "Adjust your portions to maintain your goals",
      ));
    } else {
      insights.add(_createInsight(
        type: InsightType.positive,
        category: InsightCategory.calories,
        message: "You're doing great! Your average intake is near the goal. "
            "(${weeklyAvg.calories} cal/day)",
        metric: "Average: ${weeklyAvg.calories} cal",
      ));
    }

    // Macronutrient analysis
    insights.addAll(_analyzeWeeklyMacros(weeklyAvg, goals));

    return insights;
  }

  /// Creates a positive insight for achievement reached
  BotInsight createAchievementInsight({
    required String message,
    required String metric,
    String? suggestion,
  }) {
    return _createInsight(
      type: InsightType.achievement,
      category: InsightCategory.general,
      message: message,
      metric: metric,
      suggestion: suggestion,
    );
  }

  // ========== PRIVATE METHODS ==========

  List<BotInsight> _generateCalorieInsights(
    Macronutrients total,
    Macronutrients remaining,
    NutritionGoals goals,
  ) {
    final insights = <BotInsight>[];

    if (remaining.calories <= 0) {
      insights.add(_createInsight(
        type: InsightType.warning,
        category: InsightCategory.calories,
        message: "You have reached your calorie goal! "
            "Consumed: ${total.calories} / ${goals.dailyCalories}",
      ));
    } else if (remaining.calories < 200) {
      insights.add(_createInsight(
        type: InsightType.positive,
        category: InsightCategory.calories,
        message: "Almost there! You're only ${remaining.calories} calories away.",
        metric: "${total.calories}/${goals.dailyCalories} cal",
      ));
    } else if (remaining.calories > goals.dailyCalories * 0.3) {
      insights.add(_createInsight(
        type: InsightType.suggestion,
        category: InsightCategory.calories,
        message: "You still have room for ${remaining.calories.toInt()} more calories.",
        suggestion: "You can add a snack or increase portions",
      ));
    }

    return insights;
  }

  List<BotInsight> _generateMacroInsights(
    Macronutrients total,
    Macronutrients remaining,
    NutritionGoals goals,
  ) {
    final insights = <BotInsight>[];

    // Protein analysis
    if (total.protein >= goals.proteinGrams) {
      insights.add(_createInsight(
        type: InsightType.positive,
        category: InsightCategory.protein,
        message: "Excellent protein intake! ${total.protein.toStringAsFixed(1)}g / "
            "${goals.proteinGrams.toStringAsFixed(1)}g",
        metric: "Protein: ${total.protein.toStringAsFixed(1)}g",
      ));
    } else if (remaining.protein > 0) {
      insights.add(_createInsight(
        type: InsightType.suggestion,
        category: InsightCategory.protein,
        message: "You need ${remaining.protein.toStringAsFixed(1)}g more protein to "
            "reach your daily goal.",
        suggestion: "Add chicken, eggs, fish, or legumes",
      ));
    }

    // Carb analysis
    if (total.carbs > goals.carbsGrams * 1.2) {
      insights.add(_createInsight(
        type: InsightType.warning,
        category: InsightCategory.carbs,
        message: "You are exceeding your carb goal. "
            "(${total.carbs.toStringAsFixed(1)}g of ${goals.carbsGrams.toStringAsFixed(1)}g)",
        suggestion: "Consider reducing refined carbs",
      ));
    }

    // Fat analysis
    if (total.fat > goals.fatGrams * 1.2) {
      insights.add(_createInsight(
        type: InsightType.warning,
        category: InsightCategory.fat,
        message: "Your fat consumption is above the goal. "
            "(${total.fat.toStringAsFixed(1)}g of ${goals.fatGrams.toStringAsFixed(1)}g)",
        suggestion: "Opt for healthier fats and reduce fried foods",
      ));
    }

    return insights;
  }

  List<BotInsight> _generateMealFrequencyInsights(
    DailyNutritionData dailyData,
    NutritionGoals goals,
  ) {
    final insights = <BotInsight>[];
    final mealCount = dailyData.mealCount;

    if (mealCount > goals.targetMealsPerDay + 2) {
      insights.add(_createInsight(
        type: InsightType.warning,
        category: InsightCategory.mealFrequency,
        message: "You are eating more frequently than planned. "
            "($mealCount meals vs ${goals.targetMealsPerDay} goal)",
        suggestion: "Try to structure your meals better",
      ));
    } else if (mealCount < goals.targetMealsPerDay) {
      insights.add(_createInsight(
        type: InsightType.information,
        category: InsightCategory.mealFrequency,
        message: "You have logged $mealCount of ${goals.targetMealsPerDay} planned meals.",
      ));
    }

    return insights;
  }

  List<BotInsight> _generateHistoricalInsights(
    DailyNutritionData dailyData,
    NutritionHistoryData history,
    NutritionGoals goals,
  ) {
    final insights = <BotInsight>[];

    // Compare with previous day
    final yesterday = dailyData.date.subtract(const Duration(days: 1));
    final yesterdayData = history.getDayData(yesterday);

    if (yesterdayData != null && yesterdayData.foodConsumptions.isNotEmpty) {
      final yesterdayCalories = yesterdayData.totalMacros.calories;
      final todayCalories = dailyData.totalMacros.calories;
      final diff = todayCalories - yesterdayCalories;

      if (diff < -500) {
        insights.add(_createInsight(
          type: InsightType.positive,
          category: InsightCategory.calories,
          message: "You reduced calories! Today ${diff.abs().toInt()} kcal less than yesterday.",
          metric: "Difference: $diff kcal",
        ));
      } else if (diff > 500) {
        insights.add(_createInsight(
          type: InsightType.information,
          category: InsightCategory.calories,
          message: "You consumed ${diff.abs().toInt()} kcal more than yesterday.",
        ));
      }
    }

    return insights;
  }

  List<BotInsight> _analyzeWeeklyMacros(
    Macronutrients average,
    NutritionGoals goals,
  ) {
    final insights = <BotInsight>[];

    final proteinDiff = average.protein - goals.proteinGrams;
    final carbsDiff = average.carbs - goals.carbsGrams;
    final fatDiff = average.fat - goals.fatGrams;

    if (average.protein >= goals.proteinGrams * 0.9) {
      insights.add(_createInsight(
        type: InsightType.positive,
        category: InsightCategory.protein,
        message: "Your weekly average protein is good. "
            "(${average.protein.toStringAsFixed(1)}g/day)",
        metric: "Protein: ${average.protein.toStringAsFixed(1)}g",
      ));
    }

    if (carbsDiff > goals.carbsGrams * 0.3) {
      insights.add(_createInsight(
        type: InsightType.suggestion,
        category: InsightCategory.carbs,
        message: "Consider reducing carbs. Average: "
            "${average.carbs.toStringAsFixed(1)}g vs ${goals.carbsGrams.toStringAsFixed(1)}g goal",
      ));
    }

    return insights;
  }

  /// Creates a new insight with unique ID
  BotInsight _createInsight({
    required InsightType type,
    required InsightCategory category,
    required String message,
    String? metric,
    String? suggestion,
  }) {
    return BotInsight(
      id: const Uuid().v4(),
      message: message,
      type: type,
      category: category,
      metric: metric,
      suggestion: suggestion,
      validUntil: DateTime.now().add(const Duration(days: 3)),
    );
  }
}
