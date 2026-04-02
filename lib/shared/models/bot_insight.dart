enum InsightType {
  positive, // ¡Vas muy bien!
  warning, // Atención necesaria
  suggestion, // Sugerencia de mejora
  information, // Información
  achievement, // Logro alcanzado
}

enum InsightCategory {
  calories,
  protein,
  carbs,
  fat,
  hydration,
  mealFrequency,
  consistency,
  balanced,
  general,
}

class BotInsight {
  final String id;
  final String message;
  final InsightType type;
  final InsightCategory category;
  final DateTime generatedAt;
  final DateTime? validUntil;
  final String? metric; // Métrica relacionada (ej: "protein: +10%")
  final String? suggestion; // Recomendación específica
  final bool isDismissed;
  
  // Aliases for user's preference
  String get text => message;
  String get emoji => icon;

  BotInsight({
    required this.id,
    required this.message,
    required this.type,
    required this.category,
    DateTime? generatedAt,
    this.validUntil,
    this.metric,
    this.suggestion,
    this.isDismissed = false,
  }) : generatedAt = generatedAt ?? DateTime.now();

  /// Verifica si el insight sigue siendo válido
  bool get isValid {
    if (isDismissed) return false;
    if (validUntil != null && DateTime.now().isAfter(validUntil!)) {
      return false;
    }
    return true;
  }

  /// Retorna un icono basado en el tipo
  String get icon {
    switch (type) {
      case InsightType.positive:
        return '✨';
      case InsightType.warning:
        return '⚠️';
      case InsightType.suggestion:
        return '💡';
      case InsightType.information:
        return 'ℹ️';
      case InsightType.achievement:
        return '🏆';
      default:
        return 'ℹ️';
    }
  }

  BotInsight copyWith({
    String? id,
    String? message,
    InsightType? type,
    InsightCategory? category,
    DateTime? generatedAt,
    DateTime? validUntil,
    String? metric,
    String? suggestion,
    bool? isDismissed,
  }) {
    return BotInsight(
      id: id ?? this.id,
      message: message ?? this.message,
      type: type ?? this.type,
      category: category ?? this.category,
      generatedAt: generatedAt ?? this.generatedAt,
      validUntil: validUntil ?? this.validUntil,
      metric: metric ?? this.metric,
      suggestion: suggestion ?? this.suggestion,
      isDismissed: isDismissed ?? this.isDismissed,
    );
  }

  @override
  String toString() => 'BotInsight($type, $category): $message';
}
