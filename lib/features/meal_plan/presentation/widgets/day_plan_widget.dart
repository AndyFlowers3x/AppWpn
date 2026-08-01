import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutri_app/features/meal_plan/domain/models/meal_plan_models.dart';
import 'package:nutri_app/features/meal_plan/domain/engine/recipe_engine.dart';
import 'package:nutri_app/features/meals/presentation/providers/meals_provider.dart';
import 'package:nutri_app/shared/models/food_item.dart';
import 'package:nutri_app/core/utils/food_translator.dart';
import 'package:nutri_app/features/settings/presentation/providers/settings_provider.dart';
import 'package:nutri_app/features/settings/domain/models/settings_model.dart';
import 'package:nutri_app/core/constants/app_strings.dart';
import 'package:nutri_app/features/meal_plan/presentation/providers/meal_plan_provider.dart';


class DayPlanWidget extends ConsumerStatefulWidget {
  final int dayIndex;
  final DailyMealPlanModel dayPlan;
  final bool isCompleted;
  final bool isReadOnly;
  final bool isPreviewMode;
  final Function(int mealIndex) onAddFood;
  final Function(int mealIndex, String itemId) onRemoveFood;

  const DayPlanWidget({
    Key? key,
    required this.dayIndex,
    required this.dayPlan,
    this.isCompleted = false,
    this.isReadOnly = false,
    this.isPreviewMode = false,
    required this.onAddFood,
    required this.onRemoveFood,
  }) : super(key: key);

  @override
  ConsumerState<DayPlanWidget> createState() => _DayPlanWidgetState();
}

class _DayPlanWidgetState extends ConsumerState<DayPlanWidget> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final lang = ref.watch(settingsProvider).language;

    return Stack(
      children: [
        SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Day Header ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        '${AppStrings.mealPlan.dayLabel(lang)} ${widget.dayIndex + 1}',
                        style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.onSurface),
                      ),
                      if (widget.isCompleted)
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.check_circle, color: Colors.green, size: 14),
                                const SizedBox(width: 4),
                                Text('Completed', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green)),
                              ],
                            ),
                          ),
                        ),
                      if (widget.isPreviewMode && !widget.isCompleted)
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.amber.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.visibility, color: Colors.amber.shade700, size: 14),
                                const SizedBox(width: 4),
                                Text('Preview', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.amber.shade700)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ...widget.dayPlan.meals.asMap().entries.map((entry) {
                int mIndex = entry.key;
                MealModel meal = entry.value;
                return _MealSection(
                  meal: meal,
                  isCompleted: widget.isCompleted,
                  isReadOnly: widget.isReadOnly,
                  isPreviewMode: widget.isPreviewMode,
                  onAddFood: () => widget.onAddFood(mIndex),
                  onRemoveFood: (itemId) => widget.onRemoveFood(mIndex, itemId),
                  onConfirmItem: (CartItemModel item) {
                    if (item.isCompleted) return;
                    
                    // Dispatch persistent update
                    ref.read(mealPlanProvider.notifier).markItemCompleted(widget.dayIndex, mIndex, item.id);
                    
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
                    final quantityInGrams = item.quantity * 453.592;
                    ref.read(dailyMealsProvider.notifier).addFoodWithQuantity(foodItem, quantityInGrams);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('✅ ${FoodTranslator.translate(item.food.name, lang)} ${
                        lang == AppLanguage.es ? 'registrado' :
                        lang == AppLanguage.en ? 'registered' :
                        lang == AppLanguage.fr ? 'enregistré' : 'registrato'
                      } (${item.quantity.toStringAsFixed(1)} lb)'),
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
        ),
        // ── Frosted overlay for preview mode ──
        if (widget.isPreviewMode && !widget.isCompleted)
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor.withOpacity(0.3),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MealSection extends StatelessWidget {
  final MealModel meal;
  final bool isCompleted;
  final bool isReadOnly;
  final bool isPreviewMode;
  final VoidCallback onAddFood;
  final Function(String) onRemoveFood;
  final Function(CartItemModel) onConfirmItem;

  const _MealSection({
    required this.meal,
    this.isCompleted = false,
    this.isReadOnly = false,
    this.isPreviewMode = false,
    required this.onAddFood,
    required this.onRemoveFood,
    required this.onConfirmItem,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer(
      builder: (context, ref, child) {
        final lang = ref.watch(settingsProvider).language;
        
        // Count completed items
        final totalItems = meal.items.length;
        final completedItems = meal.items.where((i) => i.isCompleted).length;
        final allDone = totalItems > 0 && completedItems == totalItems;
        
        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: allDone
                  ? Colors.green.withOpacity(0.04)
                  : theme.cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: allDone
                    ? Colors.green.withOpacity(0.3)
                    : theme.colorScheme.onSurface.withOpacity(0.06),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Meal Header ──
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: allDone
                                ? Colors.green.withOpacity(0.1)
                                : theme.colorScheme.primary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            _getMealIcon(meal.name),
                            size: 18,
                            color: allDone ? Colors.green : theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          AppStrings.mealPlan.mealName(meal.name, lang),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    if (totalItems > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: allDone
                              ? Colors.green.withOpacity(0.1)
                              : theme.colorScheme.onSurface.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$completedItems/$totalItems',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: allDone ? Colors.green : theme.colorScheme.onSurface.withOpacity(0.5),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (meal.items.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(AppStrings.mealPlan.noMeals(lang), style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.3))),
                    ),
                  )
                else
                  ...meal.items.map((item) {
                    final isConfirmed = item.isCompleted;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                      color: isConfirmed
                          ? Colors.green.withOpacity(0.05)
                          : null,
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            item.food.imageUrl,
                            width: 44, height: 44, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 44, height: 44,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surface,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.fastfood, color: theme.colorScheme.onSurface.withOpacity(0.3), size: 20),
                            ),
                          ),
                        ),
                        title: Text(FoodTranslator.translate(item.food.name, lang), style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isConfirmed ? Colors.green.shade700 : theme.colorScheme.onSurface,
                          decoration: isConfirmed ? TextDecoration.lineThrough : null,
                        )),
                        subtitle: Text(
                          '${item.quantity.toStringAsFixed(1)} lb',
                          style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.5), fontSize: 12),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isConfirmed || (!isReadOnly && !isPreviewMode))
                              IconButton(
                                icon: Icon(
                                  isConfirmed ? Icons.check_circle : Icons.check_circle_outline,
                                  color: isConfirmed ? Colors.green : theme.colorScheme.onSurface.withOpacity(0.3),
                                ),
                                onPressed: (isReadOnly || isConfirmed || isPreviewMode) ? null : () => onConfirmItem(item),
                              ),
                            if (!isReadOnly && !isConfirmed && !isPreviewMode)
                              IconButton(
                                icon: const Icon(Icons.close, size: 18, color: Colors.grey),
                                onPressed: () => onRemoveFood(item.id),
                              ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                  const SizedBox(height: 8),
                  Builder(builder: (context) {
                    final steps = RecipeEngine.getStepsForRecipe(meal.name);
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('\ud83d\udc68\u200d\ud83c\udf73 Preparation:', style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.primary, fontSize: 13)),
                          const SizedBox(height: 4),
                          ...steps.asMap().entries.map((e) => Padding(
                            padding: const EdgeInsets.only(bottom: 2),
                            child: Text('${e.key + 1}. ${e.value}', style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurface.withOpacity(0.7))),
                          )),
                        ],
                      ),
                    );
                  }),
                
                if (!isReadOnly && !isPreviewMode) ...[
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton.icon(
                      onPressed: onAddFood,
                      icon: const Icon(Icons.add_circle_outline),
                      label: Text(AppStrings.mealPlan.addToMeal(lang, meal.name)),
                      style: TextButton.styleFrom(foregroundColor: theme.colorScheme.primary),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  IconData _getMealIcon(String name) {
    final n = name.toLowerCase();
    if (n.contains('breakfast') || n.contains('desayuno')) return Icons.free_breakfast;
    if (n.contains('lunch') || n.contains('almuerzo')) return Icons.lunch_dining;
    if (n.contains('dinner') || n.contains('cena')) return Icons.dinner_dining;
    if (n.contains('snack')) return Icons.cookie;
    return Icons.restaurant;
  }
}
