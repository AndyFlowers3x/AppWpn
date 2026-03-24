import '../models/nutrition_models.dart';

class NutritionInsightsEngine {
  static List<AssistantInsight> generateDailyInsights(DailyNutritionSummary summary) {
    final List<AssistantInsight> insights = [];
    final consumed = summary.consumedMacros;
    final targets = summary.targetMacros;

    // Calorie check
    if (consumed.calories > targets.calories * 1.1) {
      insights.add(AssistantInsight(
        message: "Hoy superaste tu meta calórica. Intenta priorizar alimentos bajos en densidad calórica mañana.",
        type: AssistantInsightType.warning,
        timestamp: DateTime.now(),
      ));
    } else if (consumed.calories < targets.calories * 0.8 && summary.records.isNotEmpty) {
      insights.add(AssistantInsight(
        message: "Estás bajo en calorías hoy. Considera aumentar tu ingesta para mantener tu energía.",
        type: AssistantInsightType.tip,
        timestamp: DateTime.now(),
      ));
    }

    // Protein check
    if (consumed.protein > targets.protein) {
      insights.add(AssistantInsight(
        message: "¡Excelente! Hoy superaste tu meta de proteína. Esto ayudará a tu recuperación muscular.",
        type: AssistantInsightType.success,
        timestamp: DateTime.now(),
      ));
    } else if (consumed.protein < targets.protein * 0.7 && summary.records.isNotEmpty) {
      insights.add(AssistantInsight(
        message: "Tu consumo de proteína es bajo. Intenta incluir una fuente de proteína en tu próxima comida.",
        type: AssistantInsightType.info,
        timestamp: DateTime.now(),
      ));
    }

    // Default message if no records
    if (summary.records.isEmpty) {
      insights.add(AssistantInsight(
        message: "Aún no has registrado comidas hoy. ¡Mantener el registro es clave para el éxito!",
        type: AssistantInsightType.routine,
        timestamp: DateTime.now(),
      ));
    } else if (insights.isEmpty) {
      insights.add(AssistantInsight(
        message: "Vas por muy buen camino. ¡Sigue así con tus registros!",
        type: AssistantInsightType.success,
        timestamp: DateTime.now(),
      ));
    }

    return insights;
  }

  static AssistantInsight? generateTrendInsight(NutritionHistoricalProgress progress) {
    if (progress.history.length < 2) return null;

    final trend = progress.proteinTrend;
    if (trend > 0.05) {
      return AssistantInsight(
        message: "Esta semana aumentaste tu consumo promedio de proteína en un ${(trend * 100).toInt()}%. ¡Gran progreso!",
        type: AssistantInsightType.success,
        timestamp: DateTime.now(),
      );
    } else if (trend < -0.05) {
      return AssistantInsight(
        message: "Tu consumo de proteína ha bajado ligeramente respecto a la semana pasada. ¡No pierdas el ritmo!",
        type: AssistantInsightType.warning,
        timestamp: DateTime.now(),
      );
    }

    return null;
  }
}
