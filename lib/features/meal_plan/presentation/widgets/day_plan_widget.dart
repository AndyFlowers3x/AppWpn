import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/meal_plan_models.dart';
import '../../../meals/presentation/providers/meals_provider.dart';
import '../../../../shared/models/food_item.dart';

class DayPlanWidget extends ConsumerStatefulWidget {
  final int dayIndex;
  final DailyMealPlanModel dayPlan;
  final bool isCompleted;
  final Function(int mealIndex) onAddFood;
  final Function(int mealIndex, String itemId) onRemoveFood;

  const DayPlanWidget({
    Key? key,
    required this.dayIndex,
    required this.dayPlan,
    this.isCompleted = false,
    required this.onAddFood,
    required this.onRemoveFood,
  }) : super(key: key);

  @override
  ConsumerState<DayPlanWidget> createState() => _DayPlanWidgetState();
}

class _DayPlanWidgetState extends ConsumerState<DayPlanWidget> {
  // Track which items have been confirmed as consumed
  final Set<String> _confirmedItems = {};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Día ${widget.dayIndex + 1}',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${widget.dayPlan.totalProtein.toStringAsFixed(1)}p | ${widget.dayPlan.totalCarbs.toStringAsFixed(1)}c | ${widget.dayPlan.totalFats.toStringAsFixed(1)}g',
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          ...widget.dayPlan.meals.asMap().entries.map((entry) {
            int mIndex = entry.key;
            MealModel meal = entry.value;
            
            return _MealSection(
              meal: meal,
              confirmedItems: _confirmedItems,
              isCompleted: widget.isCompleted,
              onAddFood: () => widget.onAddFood(mIndex),
              onRemoveFood: (itemId) => widget.onRemoveFood(mIndex, itemId),
              onConfirmItem: (CartItemModel item) {
                if (_confirmedItems.contains(item.id)) return; // Already confirmed
                
                setState(() {
                  _confirmedItems.add(item.id);
                });

                // Register to the global daily meals provider
                final foodItem = FoodItem(
                  id: item.food.id,
                  name: item.food.name,
                  calories: item.food.calories.round(),
                  protein: item.food.protein,
                  carbs: item.food.carbs,
                  fat: item.food.fats,
                  category: item.food.category,
                  imageUrl: item.food.imageUrl,
                  servingSize: item.quantity,
                );

                // Convert lb to grams for the daily dashboard
                final quantityInGrams = item.quantity * 453.592;
                ref.read(dailyMealsProvider.notifier).addFoodWithQuantity(foodItem, quantityInGrams);

                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('✅ ${item.food.name} registrado (${item.quantity.toStringAsFixed(1)} lb)'),
                  duration: const Duration(seconds: 2),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ));
              },
            );
          }).toList(),
          
          const SizedBox(height: 48),
        ],
      ),
    );
  }
}

class _MealSection extends StatelessWidget {
  final MealModel meal;
  final Set<String> confirmedItems;
  final bool isCompleted;
  final VoidCallback onAddFood;
  final Function(String) onRemoveFood;
  final Function(CartItemModel) onConfirmItem;

  const _MealSection({
    required this.meal,
    required this.confirmedItems,
    this.isCompleted = false,
    required this.onAddFood,
    required this.onRemoveFood,
    required this.onConfirmItem,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                meal.name,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'P: ${meal.totalProtein.toStringAsFixed(1)} | C: ${meal.totalCarbs.toStringAsFixed(1)} | G: ${meal.totalFats.toStringAsFixed(1)}',
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                  fontWeight: FontWeight.bold,
                ),
              )
            ],
          ),
          const SizedBox(height: 12),
          if (meal.items.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text('Sin comidas registradas', style: TextStyle(
                  color: theme.colorScheme.onSurface.withOpacity(0.3),
                )),
              ),
            )
          else
            ...meal.items.map((item) {
              final isConfirmed = confirmedItems.contains(item.id);
              final pMacro = (item.food.protein * item.quantity * 4.53592).toStringAsFixed(1);
              final cMacro = (item.food.carbs * item.quantity * 4.53592).toStringAsFixed(1);
              final fMacro = (item.food.fats * item.quantity * 4.53592).toStringAsFixed(1);

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      item.food.imageUrl,
                      width: 44, height: 44, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 44, height: 44,
                        color: theme.colorScheme.surface,
                        child: Icon(Icons.fastfood, color: theme.colorScheme.onSurface.withOpacity(0.3), size: 20),
                      ),
                    ),
                  ),
                  title: Text(item.food.name, style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                    decoration: isConfirmed ? TextDecoration.lineThrough : null,
                  )),
                  subtitle: Text(
                    '${item.quantity.toStringAsFixed(1)} lb · P: $pMacro | C: $cMacro | G: $fMacro',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withOpacity(0.5),
                      fontSize: 12,
                    ),
                  ),
                  trailing: isCompleted
                      ? Icon(Icons.lock, color: theme.colorScheme.onSurface.withOpacity(0.3), size: 20)
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Confirm button
                            IconButton(
                              icon: Icon(
                                isConfirmed ? Icons.check_circle : Icons.check_circle_outline,
                                color: isConfirmed ? Colors.green : theme.colorScheme.onSurface.withOpacity(0.3),
                              ),
                              onPressed: () => onConfirmItem(item),
                              tooltip: isConfirmed ? 'Confirmado' : 'Confirmar consumo',
                            ),
                            // Remove button
                            IconButton(
                              icon: Icon(Icons.close, size: 18, color: Colors.red.withOpacity(0.6)),
                              onPressed: () => onRemoveFood(item.id),
                            ),
                          ],
                        ),
                ),
              );
            }).toList(),
          
          if (!isCompleted) ...[
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                onPressed: onAddFood,
                icon: const Icon(Icons.add_circle_outline),
                label: Text('Agregar a ${meal.name}'),
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.primary,
                ),
              ),
            )
          ] else ...[
            const SizedBox(height: 8),
            Center(
              child: Text('Plan Cerrado 🔒', style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.4))),
            )
          ],
        ],
      ),
    );
  }
}
