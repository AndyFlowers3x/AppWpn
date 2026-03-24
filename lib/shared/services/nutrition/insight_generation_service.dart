import 'package:uuid/uuid.dart';

import '../../models/bot_insight.dart';
import '../../models/daily_nutrition_data.dart';
import '../../models/historical_progress.dart';
import '../../models/macronutrients.dart';
import '../../models/nutrition_goals.dart';

/// Servicio para generar insights inteligentes basados en el consumo nutricional
class InsightGenerationService {
  const InsightGenerationService();

  /// Genera insights basados en los datos diarios actuales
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
        message: "No has registrado ningún alimento hoy. "
            "¡Comienza registrando tu desayuno!",
        suggestion: "Registra tu primer alimento del día",
      ));
      return insights;
    }

    final total = dailyData.totalMacros;
    final remaining = goals.targetMacros - total;

    // Insights de calorías
    insights.addAll(_generateCalorieInsights(total, remaining, goals));

    // Insights de macronutrientes
    insights.addAll(_generateMacroInsights(total, remaining, goals));

    // Insights de frecuencia de comidas
    insights.addAll(_generateMealFrequencyInsights(dailyData, goals));

    // Insights históricos si hay data
    if (history != null) {
      insights.addAll(_generateHistoricalInsights(
        dailyData,
        history,
        goals,
      ));
    }

    return insights;
  }

  /// Genera insights semanales analizando tendencias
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
        message: "No tienes registros esta semana. "
            "Comienza a registrar tus alimentos para obtener mejores insights.",
      ));
      return insights;
    }

    // Análisis de consistencia
    if (daysWithRecords >= 5) {
      insights.add(_createInsight(
        type: InsightType.achievement,
        category: InsightCategory.consistency,
        message: "¡Excelente consistencia! Has registrado $daysWithRecords días esta semana.",
        metric: "Consistencia: ${(daysWithRecords / 7 * 100).toStringAsFixed(0)}%",
      ));
    }

    // Tendencias de calorías
    final weeklyAvg = history.getWeeklyAverage(endDate);
    final caloriesDiff = weeklyAvg.calories - goals.dailyCalories;

    if (caloriesDiff < -500) {
      insights.add(_createInsight(
        type: InsightType.warning,
        category: InsightCategory.calories,
        message: "Estás consumiendo ${caloriesDiff.abs().toInt()} calorías "
            "menos que tu objetivo diario.",
        suggestion: "Considera aumentar tu ingesta nutricional",
      ));
    } else if (caloriesDiff > 500) {
      insights.add(_createInsight(
        type: InsightType.suggestion,
        category: InsightCategory.calories,
        message: "Estás consumiendo más calorías de lo planeado. "
            "Promedio semanal: ${weeklyAvg.calories} cal",
        suggestion: "Ajusta tus porciones para mantener tus objetivos",
      ));
    } else {
      insights.add(_createInsight(
        type: InsightType.positive,
        category: InsightCategory.calories,
        message: "¡Vas muy bien! Tu consumo promedio está cerca del objetivo. "
            "(${weeklyAvg.calories} cal/día)",
        metric: "Promedio: ${weeklyAvg.calories} cal",
      ));
    }

    // Análisis de macronutrientes
    insights.addAll(_analyzeWeeklyMacros(weeklyAvg, goals));

    return insights;
  }

  /// Crea un insight positivo por logro alcanzado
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

  // ========== MÉTODOS PRIVADOS ==========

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
        message: "¡Has alcanzado tu objetivo de calorías! "
            "Consumidas: ${total.calories} / ${goals.dailyCalories}",
      ));
    } else if (remaining.calories < 200) {
      insights.add(_createInsight(
        type: InsightType.positive,
        category: InsightCategory.calories,
        message: "¡Casi llegas a tu objetivo! Solo te faltan ${remaining.calories} calorías.",
        metric: "${total.calories}/${goals.dailyCalories} cal",
      ));
    } else if (remaining.calories > goals.dailyCalories * 0.3) {
      insights.add(_createInsight(
        type: InsightType.suggestion,
        category: InsightCategory.calories,
        message: "Todavía tienes espacio para ${remaining.calories.toInt()} calorías más.",
        suggestion: "Puedes añadir un snack o aumentar las porciones",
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

    // Análisis de proteína
    if (total.protein >= goals.proteinGrams) {
      insights.add(_createInsight(
        type: InsightType.positive,
        category: InsightCategory.protein,
        message: "¡Excelente ingesta de proteína! ${total.protein.toStringAsFixed(1)}g / "
            "${goals.proteinGrams.toStringAsFixed(1)}g",
        metric: "Proteína: ${total.protein.toStringAsFixed(1)}g",
      ));
    } else if (remaining.protein > 0) {
      insights.add(_createInsight(
        type: InsightType.suggestion,
        category: InsightCategory.protein,
        message: "Te faltan ${remaining.protein.toStringAsFixed(1)}g de proteína para "
            "alcanzar tu objetivo diario.",
        suggestion: "Añade pollo, huevos, pescado o legumbres",
      ));
    }

    // Análisis de carbohidratos
    if (total.carbs > goals.carbsGrams * 1.2) {
      insights.add(_createInsight(
        type: InsightType.warning,
        category: InsightCategory.carbs,
        message: "Estás superando tu objetivo de carbohidratos. "
            "(${total.carbs.toStringAsFixed(1)}g de ${goals.carbsGrams.toStringAsFixed(1)}g)",
        suggestion: "Considera reducir carbohidratos refinados",
      ));
    }

    // Análisis de grasas
    if (total.fat > goals.fatGrams * 1.2) {
      insights.add(_createInsight(
        type: InsightType.warning,
        category: InsightCategory.fat,
        message: "Tu consumo de grasas está por encima del objetivo. "
            "(${total.fat.toStringAsFixed(1)}g de ${goals.fatGrams.toStringAsFixed(1)}g)",
        suggestion: "Opta por grasas más saludables y reduce frituras",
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
        message: "Estás comiendo con mayor frecuencia de lo planeado. "
            "($mealCount comidas vs ${goals.targetMealsPerDay} objetivo)",
        suggestion: "Intenta estructurar mejor tus comidas",
      ));
    } else if (mealCount < goals.targetMealsPerDay) {
      insights.add(_createInsight(
        type: InsightType.information,
        category: InsightCategory.mealFrequency,
        message: "Has registrado $mealCount de ${goals.targetMealsPerDay} comidas planeadas.",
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

    // Compara con el día anterior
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
          message: "¡Reduciste calorías! Hoy ${diff.abs().toInt()} kcal menos que ayer.",
          metric: "Diferencia: $diff kcal",
        ));
      } else if (diff > 500) {
        insights.add(_createInsight(
          type: InsightType.information,
          category: InsightCategory.calories,
          message: "Consumiste ${diff.abs().toInt()} kcal más que ayer.",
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
        message: "Tu proteína promedio semanal está bien. "
            "(${average.protein.toStringAsFixed(1)}g/día)",
        metric: "Proteína: ${average.protein.toStringAsFixed(1)}g",
      ));
    }

    if (carbsDiff > goals.carbsGrams * 0.3) {
      insights.add(_createInsight(
        type: InsightType.suggestion,
        category: InsightCategory.carbs,
        message: "Considers reducir carbohidratos. Promedio: "
            "${average.carbs.toStringAsFixed(1)}g vs ${goals.carbsGrams.toStringAsFixed(1)}g objetivo",
      ));
    }

    return insights;
  }

  /// Crea un nuevo insight con ID único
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
