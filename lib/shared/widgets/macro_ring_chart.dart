import 'package:flutter/material.dart';

class MacroRingChart extends StatelessWidget {
  final int currentCalories;
  final int targetCalories;
  final double currentProtein;
  final double targetProtein;
  final double currentCarbs;
  final double targetCarbs;
  final double currentFat;
  final double targetFat;

  const MacroRingChart({
    Key? key,
    required this.currentCalories,
    required this.targetCalories,
    required this.currentProtein,
    required this.targetProtein,
    required this.currentCarbs,
    required this.targetCarbs,
    required this.currentFat,
    required this.targetFat,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final calorieProgress = (currentCalories / targetCalories).clamp(0.0, 1.0);
    
    return Column(
      children: [
        SizedBox(
          height: 200,
          width: 200,
          child: Stack(
            children: [
              Center(
                child: SizedBox(
                  height: 180,
                  width: 180,
                  child: CircularProgressIndicator(
                    value: calorieProgress,
                    strokeWidth: 12,
                    backgroundColor: Colors.grey[200],
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${targetCalories - currentCalories}',
                      style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    Text(
                      'kcal restantes',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _MacroBar(
              label: 'Carbos',
              current: currentCarbs,
              target: targetCarbs,
              color: Colors.blue,
            ),
            _MacroBar(
              label: 'Protes',
              current: currentProtein,
              target: targetProtein,
              color: Colors.red,
            ),
            _MacroBar(
              label: 'Grasas',
              current: currentFat,
              target: targetFat,
              color: Colors.orange,
            ),
          ],
        ),
      ],
    );
  }
}

class _MacroBar extends StatelessWidget {
  final String label;
  final double current;
  final double target;
  final Color color;

  const _MacroBar({
    Key? key,
    required this.label,
    required this.current,
    required this.target,
    required this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final progress = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;
    
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${current.toInt()} / ${target.toInt()}g',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 60,
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: color.withOpacity(0.2),
            color: color,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ],
    );
  }
}
