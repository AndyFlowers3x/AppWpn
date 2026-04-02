import '../../models/daily_nutrition_data.dart';
import '../../models/food_consumption.dart';
import '../../models/historical_progress.dart';
import '../../models/macronutrients.dart';
import '../../models/nutrition_goals.dart';

/// Servicio para análisis de progreso y patrones nutricionales
class ProgressAnalysisService {
  const ProgressAnalysisService();

  /// Análisis general del progreso
  ProgressSummary analyzProgress(
    NutritionHistoryData history,
    NutritionGoals goals,
    DateTime endDate,
  ) {
    final weekData = history.getWeekData(endDate);
    final monthData = history.getMonthData(endDate.year, endDate.month);

    final weeklyStats = _calculatePeriodStats(
      weekData,
      goals,
    );

    final monthlyStats = _calculatePeriodStats(
      monthData,
      goals,
    );

    return ProgressSummary(
      weeklyStats: weeklyStats,
      monthlyStats: monthlyStats,
      trend: history.getCalorieTrend(endDate),
      daysRecorded: history.getDaysWithRecordsInWeek(endDate),
    );
  }

  /// Detecta patrones en el consumo
  NutritionPatterns detectPatterns(NutritionHistoryData history) {
    final allData = history.dailyData.values.toList();

    if (allData.isEmpty) {
      return NutritionPatterns(
        hasCalorieDeficit: false,
        hasProteinDeficiency: false,
        hasFatExcess: false,
        isConsistent: false,
        averageMealsPerDay: 0,
        mostCommonMealTime: MealType.lunch,
      );
    }

    // Analiza macronutrientes promedio
    final avgMacros = allData.fold(
      Macronutrients(protein: 0, carbs: 0, fat: 0, calories: 0),
      (sum, data) => sum + data.totalMacros,
    );
    final avgCount = allData.where((d) => d.foodConsumptions.isNotEmpty).length;
    if (avgCount > 0) {
      avgMacros.scale(1 / avgCount);
    }

    // Detecta patrones específicos
    final hasProteinDeficiency = avgMacros.protein < 50; // Menos de 50g promedio
    final hasFatExcess = avgMacros.fat > 80; // Más de 80g promedio
    final hasCalorieDeficit = avgMacros.calories < 1500; // Menos de 1500 cal

    // Calcula consistencia
    final daysWithRecords = allData
        .where((d) => d.foodConsumptions.isNotEmpty)
        .length;
    final isConsistent = daysWithRecords >= allData.length * 0.7;

    // Promedio de comidas
    final totalMeals =
        allData.fold(0, (sum, d) => sum + d.mealCount);
    final avgMealsPerDay = totalMeals / (allData.length > 0 ? allData.length : 1);

    // Hora más común de comidas
    final mealTimes = <MealType, int>{};
    for (final data in allData) {
      for (final consumption in data.foodConsumptions) {
        mealTimes[consumption.mealType] =
            (mealTimes[consumption.mealType] ?? 0) + 1;
      }
    }

    MealType mostCommon = MealType.lunch;
    int maxCount = 0;
    mealTimes.forEach((meal, count) {
      if (count > maxCount) {
        maxCount = count;
        mostCommon = meal;
      }
    });

    return NutritionPatterns(
      hasCalorieDeficit: hasCalorieDeficit,
      hasProteinDeficiency: hasProteinDeficiency,
      hasFatExcess: hasFatExcess,
      isConsistent: isConsistent,
      averageMealsPerDay: avgMealsPerDay,
      mostCommonMealTime: mostCommon,
    );
  }

  /// Compara dos períodos para detectar cambios
  PeriodComparison comparePeriods(
    DateTime startDate1,
    DateTime endDate1,
    DateTime startDate2,
    DateTime endDate2,
    NutritionHistoryData history,
  ) {
    final weekData1 = history.getWeekData(endDate1);
    final weekData2 = history.getWeekData(endDate2);

    final stats1 = _calculatePeriodStats(weekData1, null);
    final stats2 = _calculatePeriodStats(weekData2, null);

    return PeriodComparison(
      period1Calories: stats1.averageCalories,
      period2Calories: stats2.averageCalories,
      period1Protein: stats1.averageProtein,
      period2Protein: stats2.averageProtein,
      period1Carbs: stats1.averageCarbs,
      period2Carbs: stats2.averageCarbs,
      period1Fat: stats1.averageFat,
      period2Fat: stats2.averageFat,
    );
  }

  /// Calcula estadísticas para un período
  PeriodStatistics _calculatePeriodStats(
    List<DailyNutritionData> data,
    NutritionGoals? goals,
  ) {
    if (data.isEmpty) {
      return PeriodStatistics(
        totalDays: 0,
        daysWithRecords: 0,
        totalCalories: 0,
        averageCalories: 0,
        averageProtein: 0,
        averageCarbs: 0,
        averageFat: 0,
        maxCalories: 0,
        minCalories: 0,
        adherenceRate: 0,
      );
    }

    final daysWithData =
        data.where((d) => d.foodConsumptions.isNotEmpty).toList();

    if (daysWithData.isEmpty) {
      return PeriodStatistics(
        totalDays: data.length,
        daysWithRecords: 0,
        totalCalories: 0,
        averageCalories: 0,
        averageProtein: 0,
        averageCarbs: 0,
        averageFat: 0,
        maxCalories: 0,
        minCalories: 0,
        adherenceRate: 0,
      );
    }

    final totalMacros = daysWithData.fold(
      Macronutrients(protein: 0, carbs: 0, fat: 0, calories: 0),
      (sum, day) => sum + day.totalMacros,
    );

    final avgCount = daysWithData.length;
    final avgMacros = totalMacros.scale(1 / avgCount);

    // Calcula min/max calorías
    final calories = daysWithData.map((d) => d.totalMacros.calories).toList();
    calories.sort();

    // Calcula adherencia a metas
    double adherenceRate = 0;
    if (goals != null) {
      final adherences = daysWithData
          .map((d) => _calculateDayAdherence(d.totalMacros, goals))
          .toList();
      adherenceRate = adherences.fold(0.0, (a, b) => a + b) / adherences.length;
    }

    return PeriodStatistics(
      totalDays: data.length,
      daysWithRecords: daysWithData.length,
      totalCalories: totalMacros.calories,
      averageCalories: avgMacros.calories,
      averageProtein: avgMacros.protein,
      averageCarbs: avgMacros.carbs,
      averageFat: avgMacros.fat,
      maxCalories: calories.last,
      minCalories: calories.first,
      adherenceRate: adherenceRate,
    );
  }

  /// Calcula qué tan adherente fue un día a los objetivos
  double _calculateDayAdherence(
    Macronutrients actual,
    NutritionGoals goals,
  ) {
    final calorieAdherence = 100 -
        ((actual.calories - goals.dailyCalories).abs() /
                goals.dailyCalories *
                100)
            .clamp(0, 100);

    final proteinAdherence = 100 -
        ((actual.protein - goals.proteinGrams).abs() /
                goals.proteinGrams *
                100)
            .clamp(0, 100);

    return (calorieAdherence + proteinAdherence) / 2;
  }
}

// ========== MODELOS PARA ANÁLISIS ==========

class ProgressSummary {
  final PeriodStatistics weeklyStats;
  final PeriodStatistics monthlyStats;
  final double trend; // Porcentaje de cambio
  final int daysRecorded;

  ProgressSummary({
    required this.weeklyStats,
    required this.monthlyStats,
    required this.trend,
    required this.daysRecorded,
  });

  String get trendLabel {
    if (trend > 10) return 'Aumento';
    if (trend < -10) return 'Disminución';
    return 'Estable';
  }

  String get trendEmoji {
    if (trend > 10) return '📈';
    if (trend < -10) return '📉';
    return '➡️';
  }
}

class PeriodStatistics {
  final int totalDays;
  final int daysWithRecords;
  final int totalCalories;
  final int averageCalories;
  final double averageProtein;
  final double averageCarbs;
  final double averageFat;
  final int maxCalories;
  final int minCalories;
  final double adherenceRate;

  PeriodStatistics({
    required this.totalDays,
    required this.daysWithRecords,
    required this.totalCalories,
    required this.averageCalories,
    required this.averageProtein,
    required this.averageCarbs,
    required this.averageFat,
    required this.maxCalories,
    required this.minCalories,
    required this.adherenceRate,
  });

  int get daysWithoutRecords => totalDays - daysWithRecords;

  String get adherenceLabel {
    if (adherenceRate >= 80) return 'Excelente';
    if (adherenceRate >= 60) return 'Buena';
    if (adherenceRate >= 40) return 'Aceptable';
    return 'Requiere mejora';
  }
}

class NutritionPatterns {
  final bool hasCalorieDeficit;
  final bool hasProteinDeficiency;
  final bool hasFatExcess;
  final bool isConsistent;
  final double averageMealsPerDay;
  final MealType mostCommonMealTime;

  NutritionPatterns({
    required this.hasCalorieDeficit,
    required this.hasProteinDeficiency,
    required this.hasFatExcess,
    required this.isConsistent,
    required this.averageMealsPerDay,
    required this.mostCommonMealTime,
  });

  List<String> get warnings {
    final warnings = <String>[];
    if (hasCalorieDeficit) {
      warnings.add('Déficit calórico detectado');
    }
    if (hasProteinDeficiency) {
      warnings.add('Ingesta de proteína baja');
    }
    if (hasFatExcess) {
      warnings.add('Exceso de grasas');
    }
    if (!isConsistent) {
      warnings.add('Registros inconsistentes');
    }
    return warnings;
  }
}

class PeriodComparison {
  final int period1Calories;
  final int period2Calories;
  final double period1Protein;
  final double period2Protein;
  final double period1Carbs;
  final double period2Carbs;
  final double period1Fat;
  final double period2Fat;

  PeriodComparison({
    required this.period1Calories,
    required this.period2Calories,
    required this.period1Protein,
    required this.period2Protein,
    required this.period1Carbs,
    required this.period2Carbs,
    required this.period1Fat,
    required this.period2Fat,
  });

  int get calorieChange => period2Calories - period1Calories;
  double get proteinChange => period2Protein - period1Protein;
  double get carbsChange => period2Carbs - period1Carbs;
  double get fatChange => period2Fat - period1Fat;
}
