import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nutri_app/shared/nutrition_exports.dart';

/// Widget del asistente inteligente (Bot)
class NutritionBotWidget extends ConsumerWidget {
  final List<BotInsight> insights;
  final VoidCallback? onDismissInsight;

  const NutritionBotWidget({
    Key? key,
    required this.insights,
    this.onDismissInsight,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Filtra insights válidos
    final validInsights = insights.where((i) => i.isValid).toList();

    if (validInsights.isEmpty) {
      return const SizedBox.shrink();
    }

    // Toma los 2 primeros insights más relevantes
    final topInsights = validInsights.take(2).toList();

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.cyan.withOpacity(0.1),
              Colors.blue.withOpacity(0.05),
            ],
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Encabezado del bot
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Colors.cyan, Colors.blue],
                    ),
                  ),
                  child: const Icon(
                    Icons.smart_toy,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tu Asistente Nutricional',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        _getRandomGreeting(),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Insights
            ...topInsights.asMap().entries.map((entry) {
              final index = entry.key;
              final insight = entry.value;

              return _BuildInsightItem(
                insight: insight,
                isLast: index == topInsights.length - 1,
              );
            }),
            // Botón de ver más si hay
            if (validInsights.length > 2)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      // Aquí se podría abrir una pantalla con todos los insights
                    },
                    child: Text(
                      'Ver ${validInsights.length - 2} insights más',
                      style: const TextStyle(
                        color: Colors.cyan,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _getRandomGreeting() {
    final greetings = [
      '¡Hola! Aquí están tus insights',
      '📊 Análisis de hoy',
      '💪 Recomendaciones personales',
      '✨ Tu resumen nutricional',
      '🎯 Progreso del día',
    ];
    return greetings[DateTime.now().second % greetings.length];
  }
}

class _BuildInsightItem extends StatelessWidget {
  final BotInsight insight;
  final bool isLast;

  const _BuildInsightItem({
    required this.insight,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: _getBackgroundColor(),
          border: Border.all(
            color: _getBorderColor(),
            width: 1,
          ),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  insight.icon,
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        insight.message,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                        ),
                      ),
                      if (insight.metric != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          insight.metric!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (insight.suggestion != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white.withOpacity(0.5),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.lightbulb_outline,
                      size: 16,
                      color: Colors.amber,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        insight.suggestion!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getBackgroundColor() {
    switch (insight.type) {
      case InsightType.positive:
        return Colors.green.withOpacity(0.08);
      case InsightType.warning:
        return Colors.orange.withOpacity(0.08);
      case InsightType.suggestion:
        return Colors.blue.withOpacity(0.08);
      case InsightType.information:
        return Colors.cyan.withOpacity(0.08);
      case InsightType.achievement:
        return Colors.purple.withOpacity(0.08);
      default:
        return Colors.blue.withOpacity(0.08);
    }
  }

  Color _getBorderColor() {
    switch (insight.type) {
      case InsightType.positive:
        return Colors.green.withOpacity(0.3);
      case InsightType.warning:
        return Colors.orange.withOpacity(0.3);
      case InsightType.suggestion:
        return Colors.blue.withOpacity(0.3);
      case InsightType.information:
        return Colors.cyan.withOpacity(0.3);
      case InsightType.achievement:
        return Colors.purple.withOpacity(0.3);
      default:
        return Colors.blue.withOpacity(0.3);
    }
  }
}

/// Widget para mostrar notas de rendimiento
class PerformanceNotesWidget extends StatelessWidget {
  final String date;
  final int mealCount;
  final int calories;
  final int targetCalories;
  final double protein;
  final double targetProtein;
  final VoidCallback? onTap;

  const PerformanceNotesWidget({
    Key? key,
    required this.date,
    required this.mealCount,
    required this.calories,
    required this.targetCalories,
    required this.protein,
    required this.targetProtein,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final notes = _generatePerformanceNotes();

    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.amber.withOpacity(0.1),
                Colors.orange.withOpacity(0.05),
              ],
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.notes, color: Colors.amber, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Notas de Rendimiento',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          date,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...notes.map((note) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        note['emoji'] ?? '',
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          note['text'] ?? '',
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }

  List<Map<String, String>> _generatePerformanceNotes() {
    final notes = <Map<String, String>>[];

    // Nota sobre comidas
    if (mealCount == 0) {
      notes.add({
        'emoji': '📭',
        'text': 'No has registrado ningún alimento. ¡Comienza a registrar!'
      });
    } else if (mealCount < 2) {
      notes.add({'emoji': '⚠️', 'text': 'Solo $mealCount comida registrada.'});
    } else if (mealCount >= 3) {
      notes.add({
        'emoji': '✅',
        'text': '¡Excelente! Has registrado $mealCount comidas hoy.'
      });
    }

    // Nota sobre calorías
    if (calories < targetCalories * 0.7) {
      notes.add({
        'emoji': '📉',
        'text':
            'Estás bajo en calorías. Considera aumentar tu ingesta.'
      });
    } else if (calories >= targetCalories * 0.9 && calories <= targetCalories * 1.1) {
      notes.add({
        'emoji': '🎯',
        'text': '¡Vas muy bien! Tu consumo está cerca del objetivo.'
      });
    } else if (calories > targetCalories * 1.2) {
      notes.add({
        'emoji': '⬆️',
        'text': 'Superaste tu objetivo de calorías. Ajusta tus porciones.'
      });
    }

    // Nota sobre proteína
    if (protein >= targetProtein) {
      notes.add({
        'emoji': '💪',
        'text': '¡Excelente ingesta de proteína!'
      });
    } else if (protein >= targetProtein * 0.8) {
      notes.add({
        'emoji': '📍',
        'text': 'Casi alcanzas tu meta de proteína.'
      });
    } else {
      notes.add({
        'emoji': '🍗',
        'text':
            'Te falta proteína. Añade pollo, huevos o legumbres.'
      });
    }

    return notes;
  }
}
