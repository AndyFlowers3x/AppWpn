import 'daily_nutrition_data.dart';
import 'macronutrients.dart';

class NutritionHistoryData {
  final Map<DateTime, DailyNutritionData> dailyData;
  final DateTime lastUpdated;

  NutritionHistoryData({
    Map<DateTime, DailyNutritionData>? dailyData,
    DateTime? lastUpdated,
  })  : dailyData = dailyData ?? {},
        lastUpdated = lastUpdated ?? DateTime.now();

  /// Añade o reemplaza datos de un día
  NutritionHistoryData addDailyData(DailyNutritionData data) {
    final key = DateTime(data.date.year, data.date.month, data.date.day);
    final updated = Map<DateTime, DailyNutritionData>.from(dailyData);
    updated[key] = data;

    return NutritionHistoryData(
      dailyData: updated,
      lastUpdated: DateTime.now(),
    );
  }

  /// Obtiene datos de un día específico
  DailyNutritionData? getDayData(DateTime date) {
    final key = DateTime(date.year, date.month, date.day);
    return dailyData[key];
  }

  /// Obtiene datos de una semana (últimos 7 días)
  List<DailyNutritionData> getWeekData(DateTime endDate) {
    final data = <DailyNutritionData>[];
    for (int i = 6; i >= 0; i--) {
      final date = endDate.subtract(Duration(days: i));
      final key = DateTime(date.year, date.month, date.day);
      if (dailyData.containsKey(key)) {
        data.add(dailyData[key]!);
      } else {
        // Crea un registro vacío para días sin datos
        data.add(DailyNutritionData(date: date));
      }
    }
    return data;
  }

  /// Obtiene datos del mes
  List<DailyNutritionData> getMonthData(int year, int month) {
    final data = <DailyNutritionData>[];
    final daysInMonth =
        DateTime(year, month + 1, 0).day;

    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(year, month, day);
      final key = DateTime(year, month, day);
      if (dailyData.containsKey(key)) {
        data.add(dailyData[key]!);
      } else {
        data.add(DailyNutritionData(date: date));
      }
    }
    return data;
  }

  /// Calcula promedios semanales
  Macronutrients getWeeklyAverage(DateTime endDate) {
    final weekData = getWeekData(endDate);
    final daysWithData =
        weekData.where((d) => d.foodConsumptions.isNotEmpty).toList();

    if (daysWithData.isEmpty) {
      return Macronutrients(protein: 0, carbs: 0, fat: 0, calories: 0);
    }

    final totalMacros = daysWithData.fold(
      Macronutrients(protein: 0, carbs: 0, fat: 0, calories: 0),
      (sum, day) => sum + day.totalMacros,
    );

    return totalMacros.scale(1 / daysWithData.length);
  }

  /// Calcula promedios mensuales
  Macronutrients getMonthlyAverage(int year, int month) {
    final monthData = getMonthData(year, month);
    final daysWithData =
        monthData.where((d) => d.foodConsumptions.isNotEmpty).toList();

    if (daysWithData.isEmpty) {
      return Macronutrients(protein: 0, carbs: 0, fat: 0, calories: 0);
    }

    final totalMacros = daysWithData.fold(
      Macronutrients(protein: 0, carbs: 0, fat: 0, calories: 0),
      (sum, day) => sum + day.totalMacros,
    );

    return totalMacros.scale(1 / daysWithData.length);
  }

  /// Calcula tendencia de calorías (comparación semana anterior vs actual)
  double getCalorieTrend(DateTime endDate) {
    final currentWeek = getWeekData(endDate);
    final previousWeek =
        getWeekData(endDate.subtract(const Duration(days: 7)));

    final currentAvg = currentWeek
        .where((d) => d.foodConsumptions.isNotEmpty)
        .fold(0, (sum, d) => sum + d.totalMacros.calories) /
        (currentWeek.where((d) => d.foodConsumptions.isNotEmpty).length == 0
            ? 1
            : currentWeek.where((d) => d.foodConsumptions.isNotEmpty).length);

    final previousAvg = previousWeek
        .where((d) => d.foodConsumptions.isNotEmpty)
        .fold(0, (sum, d) => sum + d.totalMacros.calories) /
        (previousWeek.where((d) => d.foodConsumptions.isNotEmpty).length == 0
            ? 1
            : previousWeek.where((d) => d.foodConsumptions.isNotEmpty).length);

    if (previousAvg == 0) return 0;
    return ((currentAvg - previousAvg) / previousAvg) * 100;
  }

  /// Cuenta días con registro en el período
  int getDaysWithRecordsInWeek(DateTime endDate) {
    final weekData = getWeekData(endDate);
    return weekData.where((d) => d.foodConsumptions.isNotEmpty).length;
  }

  /// Detecta si hay déficit calórico (comparando con promedio anterior)
  bool hasCalorieDeficit(
    DateTime endDate,
    int targetDailyCalories,
  ) {
    final weekAverage = getWeeklyAverage(endDate);
    return weekAverage.calories < targetDailyCalories;
  }

  /// Obtiene el total de calorías acumuladas en un período
  int getTotalCaloriesInWeek(DateTime endDate) {
    return getWeekData(endDate)
        .fold(0, (sum, day) => sum + day.totalMacros.calories);
  }

  @override
  String toString() =>
      'NutritionHistoryData(${dailyData.length} días registrados)';
}
