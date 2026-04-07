import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nutri_app/core/constants/app_constants.dart';
import 'package:nutri_app/core/constants/app_strings.dart';
import 'package:nutri_app/features/meal_plan/presentation/providers/meal_plan_provider.dart';
import 'package:nutri_app/features/meal_plan/presentation/widgets/generate_plan_modal.dart';
import 'package:nutri_app/features/meal_plan/presentation/widgets/manual_meal_form.dart';
import 'package:nutri_app/features/meal_plan/presentation/widgets/day_plan_widget.dart';
import 'package:nutri_app/features/settings/presentation/providers/settings_provider.dart';
import 'package:nutri_app/shared/widgets/animations/fade_in_widget.dart';

class MealPlanScreen extends ConsumerWidget {
  const MealPlanScreen({Key? key}) : super(key: key);

  void _showGenerateModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const GeneratePlanModal(),
    );
  }

  void _showManualMealForm(BuildContext context, int dayIndex, int mealIndex) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ManualMealForm(
        dayIndex: dayIndex,
        mealIndex: mealIndex,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mealPlan = ref.watch(mealPlanProvider);
    final currentDayIndex = ref.watch(currentDayIndexProvider);
    final theme = Theme.of(context);
    final lang = ref.watch(settingsProvider).language;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.mealPlan.title(lang), style: theme.textTheme.titleLarge),
        actions: [
          if (mealPlan != null)
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Generar Nuevo Plan',
              onPressed: () {
                ref.read(mealPlanProvider.notifier).clearPlan();
                _showGenerateModal(context);
              },
            ),
        ],
      ),
      body: mealPlan == null
          ? FadeInWidget(child: _buildEmptyState(context,lang))
          : _buildPlanView(context, ref, mealPlan, currentDayIndex,lang),
    );
  }

  Widget _buildEmptyState(BuildContext context,lang) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.restaurant_menu, size: 80, color: theme.colorScheme.onSurface.withOpacity(0.1)),
            const SizedBox(height: 24),
            Text(
              AppStrings.mealPlan.emptyTitle(lang),
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              AppStrings.mealPlan.emptySubtitle(lang),
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _showGenerateModal(context),
              icon: const Icon(Icons.add, size: 20),
              label: Text(AppStrings.mealPlan.generateButton(lang)),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => context.push(AppConstants.routeShopping),
              icon: const Icon(Icons.shopping_cart_outlined, size: 20),
              label: Text(AppStrings.mealPlan.shoppingList(lang)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanView(BuildContext context, WidgetRef ref, dynamic plan, int dayIndex,lang) {
    final dailyPlan = plan.dailyPlans[dayIndex];
    final theme = Theme.of(context);
    final progress = (dailyPlan.totalCalories / dailyPlan.targetCalories).clamp(0.0, 1.0);

    return Column(
      children: [
        // Summary Card
        FadeInWidget(
          child: Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.primary.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                     Text(AppStrings.mealPlan.summary(lang), style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(
                      '${dailyPlan.meals.length} comidas',
                      style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _MacroStat(AppStrings.mealPlan.calories(lang), '${dailyPlan.totalCalories.toStringAsFixed(0)} / ${dailyPlan.targetCalories.toStringAsFixed(0)}', progress),
                    _MacroStat(AppStrings.mealPlan.protein(lang), '${dailyPlan.totalProtein.toStringAsFixed(0)}g', (dailyPlan.totalProtein / dailyPlan.targetProtein).clamp(0.0, 1.0)),
                  ],
                ),
              ],
            ),
          ),
        ),
        
        // Days Selector
        FadeInWidget(
          delay: const Duration(milliseconds: 100),
          child: SizedBox(
            height: 64,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 7,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemBuilder: (context, index) {
                final isSelected = index == dayIndex;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: InkWell(
                    onTap: () => ref.read(currentDayIndexProvider.notifier).state = index,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 56,
                      decoration: BoxDecoration(
                        color: isSelected ? theme.colorScheme.primary : theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: isSelected ? null : Border.all(color: Colors.grey.withOpacity(0.1)),
                      ),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Día',
                            style: TextStyle(
                              color: isSelected ? Colors.white70 : theme.textTheme.bodySmall?.color,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: isSelected ? Colors.white : theme.textTheme.titleMedium?.color,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        
        const SizedBox(height: 12),

        // Timeline of meals
        Expanded(
          child: FadeInWidget(
            delay: const Duration(milliseconds: 200),
            child: DayPlanWidget(
              dayIndex: dayIndex,
              dayPlan: dailyPlan,
              onAddFood: (mealIndex) => _showManualMealForm(context, dayIndex, mealIndex),
              onRemoveFood: (mealIndex, itemId) {
                  ref.read(mealPlanProvider.notifier).removeFoodFromMeal(dayIndex, mealIndex, itemId);
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _MacroStat extends StatelessWidget {
  final String label;
  final String value;
  final double progress;

  const _MacroStat(this.label, this.value, this.progress);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 11)),
        const SizedBox(height: 8),
        SizedBox(
          width: 80,
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.white.withOpacity(0.15),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            minHeight: 4,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }
}
