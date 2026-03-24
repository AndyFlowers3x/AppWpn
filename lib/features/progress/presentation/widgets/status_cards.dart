import 'package:flutter/material.dart';

import 'package:nutri_app/shared/nutrition_exports.dart';

/// Tarjeta de estado para un macronutriente específico
class MacroNutrientCard extends StatelessWidget {
  final String label;
  final double current;
  final double target;
  final String unit;
  final Color color;
  final IconData icon;
  final VoidCallback? onTap;

  const MacroNutrientCard({
    Key? key,
    required this.label,
    required this.current,
    required this.target,
    required this.unit,
    required this.color,
    required this.icon,
    this.onTap,
  }) : super(key: key);

  double get percentage {
    if (target == 0) return 0;
    return (current / target).clamp(0.0, 1.5);
  }

  bool get isExceeded => current > target * 1.15;
  bool get isCompleted => current >= target;
  bool get isLow => current < target * 0.5;

  @override
  Widget build(BuildContext context) {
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
                color.withOpacity(0.1),
                color.withOpacity(0.05),
              ],
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: color, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          '${current.toStringAsFixed(1)} / ${target.toStringAsFixed(1)} $unit',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${(percentage * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: percentage,
                  minHeight: 8,
                  backgroundColor: color.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _getStatusColor(),
                  ),
                ),
              ),
              if (isExceeded || isLow) ...[
                const SizedBox(height: 8),
                Text(
                  isExceeded
                      ? 'Superaste el objetivo'
                      : 'Aún te falta para el objetivo',
                  style: TextStyle(
                    fontSize: 12,
                    color: _getStatusColor(),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor() {
    if (isCompleted && !isExceeded) return Colors.green;
    if (isExceeded) return Colors.orange;
    if (isLow) return Colors.red;
    return Colors.amber;
  }
}

/// Tarjeta de calorías principales
class CaloriesCard extends StatelessWidget {
  final int consumed;
  final int target;
  final int remaining;
  final VoidCallback? onTap;

  const CaloriesCard({
    Key? key,
    required this.consumed,
    required this.target,
    required this.remaining,
    this.onTap,
  }) : super(key: key);

  double get percentage => (consumed / target).clamp(0.0, 1.5);

  Color get statusColor {
    if (consumed >= target * 0.9 && consumed <= target * 1.1) return Colors.green;
    if (consumed > target) return Colors.orange;
    return Colors.blue;
  }

  String get statusMessage {
    if (consumed >= target) {
      final excess = consumed - target;
      return 'Has superado tu meta en $excess kcal';
    }
    return 'Te faltan $remaining kcal para tu objetivo';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                statusColor.withOpacity(0.15),
                statusColor.withOpacity(0.05),
              ],
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Calorías',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${(percentage * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _BuildCalorieInfo(
                    label: 'Consumidas',
                    value: consumed,
                    color: Colors.blue,
                  ),
                  Container(
                    height: 40,
                    width: 1,
                    color: Colors.grey.withOpacity(0.3),
                  ),
                  _BuildCalorieInfo(
                    label: 'Objetivo',
                    value: target,
                    color: Colors.green,
                  ),
                  Container(
                    height: 40,
                    width: 1,
                    color: Colors.grey.withOpacity(0.3),
                  ),
                  _BuildCalorieInfo(
                    label: 'Restantes',
                    value: remaining.clamp(0, 9999),
                    color: Colors.orange,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LinearProgressIndicator(
                  value: percentage,
                  minHeight: 12,
                  backgroundColor: Colors.grey.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                statusMessage,
                style: TextStyle(
                  fontSize: 13,
                  color: statusColor,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BuildCalorieInfo extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _BuildCalorieInfo({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Tarjeta de comidas registradas
class MealsCard extends StatelessWidget {
  final int mealCount;
  final int targetMeals;
  final Map<MealType, int> mealsByType;
  final VoidCallback? onTap;

  const MealsCard({
    Key? key,
    required this.mealCount,
    required this.targetMeals,
    required this.mealsByType,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
                Colors.purple.withOpacity(0.1),
                Colors.purple.withOpacity(0.05),
              ],
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.restaurant_menu, color: Colors.purple),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Comidas registradas',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          '$mealCount / $targetMeals',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Chip(
                    label: Text(
                      '${(mealCount / targetMeals * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    backgroundColor: Colors.purple,
                  ),
                ],
              ),
              if (mealsByType.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: mealsByType.entries.map((entry) {
                    final mealName = _getMealTypeName(entry.key);
                    return Chip(
                      label: Text(
                        '$mealName (${entry.value})',
                        style: const TextStyle(fontSize: 11),
                      ),
                      backgroundColor: Colors.purple.withOpacity(0.2),
                      side: BorderSide.none,
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _getMealTypeName(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return '🌅 Desayuno';
      case MealType.lunch:
        return '🍽️ Almuerzo';
      case MealType.dinner:
        return '🌙 Cena';
      case MealType.snack:
        return '🍎 Snack';
      case MealType.other:
        return '📌 Otro';
      default:
        return '📌 Otro';
    }
  }
}
