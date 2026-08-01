import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nutri_app/core/constants/app_strings.dart';
import 'package:nutri_app/core/constants/app_constants.dart';
import 'package:nutri_app/features/meal_plan/presentation/providers/meal_plan_provider.dart';
import 'package:nutri_app/features/meal_plan/presentation/widgets/generate_plan_modal.dart';
import 'package:nutri_app/features/meal_plan/presentation/widgets/manual_meal_form.dart';
import 'package:nutri_app/features/meal_plan/presentation/widgets/day_plan_widget.dart';
import 'package:nutri_app/features/meals/presentation/providers/meals_provider.dart';
import 'package:nutri_app/features/settings/presentation/providers/settings_provider.dart';
import 'package:nutri_app/features/settings/domain/models/settings_model.dart';
import 'package:nutri_app/shared/widgets/animations/fade_in_widget.dart';

class MealPlanScreen extends ConsumerStatefulWidget {
  const MealPlanScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends ConsumerState<MealPlanScreen> {
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _showGenerateModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const GeneratePlanModal(),
    );
  }

  void _showManualMealForm(BuildContext context, WidgetRef ref, int dayIndex, int mealIndex) {
    final plan = ref.read(mealPlanProvider);
    if (plan == null) {
      ref.read(mealPlanProvider.notifier).createManualPlanIfNull();
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ManualMealForm(dayIndex: dayIndex, mealIndex: mealIndex),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mealPlan = ref.watch(mealPlanProvider);
    final currentDayIndex = ref.watch(currentDayIndexProvider);
    final activeDayIndex = ref.watch(activeDayIndexProvider);
    final theme = Theme.of(context);
    final lang = ref.watch(settingsProvider).language;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.mealPlan.title(lang), style: theme.textTheme.titleLarge),
        actions: [
          if (mealPlan != null)
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Generate New Plan',
              onPressed: () {
                ref.read(mealPlanProvider.notifier).clearPlan();
                _showGenerateModal(context);
              },
            ),
        ],
      ),
      body: mealPlan == null
          ? FadeInWidget(child: _buildEmptyState(context, lang))
          : _buildPlanView(context, ref, mealPlan, currentDayIndex, activeDayIndex, lang),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLanguage lang) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.restaurant_menu, size: 80, color: theme.colorScheme.onSurface.withOpacity(0.1)),
            const SizedBox(height: 24),
            Text(AppStrings.mealPlan.emptyTitle(lang), style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(AppStrings.mealPlan.emptySubtitle(lang), style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _showGenerateModal(context),
              icon: const Icon(Icons.add, size: 20),
              label: Text(AppStrings.mealPlan.generateButton(lang)),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => context.push(AppConstants.routeShopping),
              icon: const Icon(Icons.shopping_cart_outlined, size: 20),
              label: Text(AppStrings.mealPlan.shoppingList(lang)),
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanView(BuildContext context, WidgetRef ref, dynamic plan, int dayIndex, int activeDayIndex, AppLanguage lang) {
    final dailyPlan = plan.dailyPlans[dayIndex];
    final theme = Theme.of(context);
    final totals = ref.watch(computedProvider);
    final targets = ref.watch(dailyTargetsProvider);
    final completedDays = ref.watch(completedDaysProvider);
    final streak = ref.watch(mealPlanStreakProvider);
    final dayStatus = ref.watch(dayStatusProvider(dayIndex));

    bool isDayCompleted = completedDays.contains(dayIndex);

    double totalCalories = 0, totalProtein = 0, totalCarbs = 0, totalFiber = 0;
    for (var meal in dailyPlan.meals) {
      for (var item in meal.items) {
        double factor = item.quantity * 4.53592;
        totalCalories += item.food.calories * factor;
        totalProtein += item.food.protein * factor;
        totalCarbs += item.food.carbs * factor;
        totalFiber += item.food.fiber * factor;
      }
    }

    return Column(
      children: [
        // ── Streak Banner ──
        _StreakBanner(streak: streak),

        // ── Macros Summary ──
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Row(
              children: [
                _MiniStat('Kcal', '${totalCalories.round()}', theme.colorScheme.onSurface),
                const SizedBox(width: 16),
                _MiniStat('Protein', '${totalProtein.round()}g', Colors.green.shade600),
                const SizedBox(width: 16),
                _MiniStat('Carbs', '${totalCarbs.round()}g', Colors.orange.shade600),
                const SizedBox(width: 16),
                _MiniStat('Fiber', '${totalFiber.round()}g', Colors.redAccent.shade200),
                const Spacer(),
              ],
            ),
          ),
        ),

        // ── Day Selector ──
        FadeInWidget(
          delay: const Duration(milliseconds: 100),
          child: SizedBox(
            height: 72,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 7,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              itemBuilder: (context, index) {
                final status = ref.watch(dayStatusProvider(index));
                final isSelected = index == dayIndex;
                final dayDate = plan.startDate.add(Duration(days: index));
                final allDays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
                final dayName = allDays[dayDate.weekday - 1];
                return _DaySelectorChip(
                  dayName: dayName,
                  dayNumber: index + 1,
                  status: status,
                  isSelected: isSelected,
                  onTap: () => ref.read(currentDayIndexProvider.notifier).state = index,
                );
              },
            ),
          ),
        ),

        // ── Countdown Timer (if waiting) ──
        if (dayStatus == DayStatus.waitingPeriod)
          _CountdownBanner(
            dayIndex: dayIndex,
            timestamps: ref.watch(completionTimestampsProvider),
          ),

        // ── Locked Banner ──
        if (dayStatus == DayStatus.locked)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock_outline, color: Colors.grey, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Day Locked', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.grey)),
                        const SizedBox(height: 2),
                        Text('Complete the previous day first to unlock this one.', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

        // ── Mark Day Complete Button ──
        if (dayStatus == DayStatus.active && !isDayCompleted)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: _CompleteButton(
              dayIndex: dayIndex,
              ref: ref,
              plan: plan,
            ),
          ),

        const SizedBox(height: 4),

        // ── Day Content ──
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(opacity: animation, child: SlideTransition(
                position: Tween<Offset>(begin: const Offset(0.05, 0), end: Offset.zero).animate(animation),
                child: child,
              ));
            },
            child: DayPlanWidget(
              key: ValueKey<int>(dayIndex),
              dayIndex: dayIndex,
              dayPlan: dailyPlan,
              isCompleted: isDayCompleted,
              isReadOnly: dayStatus != DayStatus.active,
              isPreviewMode: dayStatus == DayStatus.waitingPeriod || dayStatus == DayStatus.locked,
              onAddFood: (mealIndex) => _showManualMealForm(context, ref, dayIndex, mealIndex),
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

// ── Streak Banner ──
class _StreakBanner extends StatelessWidget {
  final int streak;
  const _StreakBanner({required this.streak});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (streak == 0) return const SizedBox.shrink();

    Color streakColor;
    String emoji;
    if (streak >= 7) {
      streakColor = Colors.deepOrange;
      emoji = '🏆';
    } else if (streak >= 3) {
      streakColor = Colors.orange;
      emoji = '🔥';
    } else {
      streakColor = Colors.amber;
      emoji = '⚡';
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [streakColor.withOpacity(0.15), streakColor.withOpacity(0.05)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: streakColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$streak Day Streak!', style: TextStyle(fontWeight: FontWeight.bold, color: streakColor, fontSize: 14)),
                Text(streak >= 7 ? 'Amazing consistency! Keep going!' : 'Stay consistent to keep your streak!',
                    style: theme.textTheme.bodySmall?.copyWith(color: streakColor.withOpacity(0.8), fontSize: 11)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: streakColor.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
            child: Text('$streak 🔥', style: TextStyle(fontWeight: FontWeight.w900, color: streakColor, fontSize: 16)),
          ),
        ],
      ),
    );
  }
}

// ── Day Selector Chip ──
class _DaySelectorChip extends StatelessWidget {
  final String dayName;
  final int dayNumber;
  final DayStatus status;
  final bool isSelected;
  final VoidCallback onTap;

  const _DaySelectorChip({
    required this.dayName,
    required this.dayNumber,
    required this.status,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Color bgColor, textColor, borderColor;
    IconData? statusIcon;

    switch (status) {
      case DayStatus.completed:
        bgColor = Colors.green.withOpacity(isSelected ? 0.2 : 0.08);
        textColor = Colors.green;
        borderColor = isSelected ? Colors.green : Colors.green.withOpacity(0.3);
        statusIcon = Icons.check_circle;
        break;
      case DayStatus.active:
        bgColor = isSelected ? theme.colorScheme.primary.withOpacity(0.12) : theme.cardColor;
        textColor = isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface;
        borderColor = isSelected ? theme.colorScheme.primary : Colors.grey.withOpacity(0.2);
        statusIcon = null;
        break;
      case DayStatus.waitingPeriod:
        bgColor = Colors.amber.withOpacity(isSelected ? 0.15 : 0.05);
        textColor = Colors.amber.shade700;
        borderColor = isSelected ? Colors.amber : Colors.amber.withOpacity(0.3);
        statusIcon = Icons.hourglass_top;
        break;
      case DayStatus.locked:
        bgColor = Colors.grey.withOpacity(0.05);
        textColor = Colors.grey.withOpacity(0.4);
        borderColor = Colors.grey.withOpacity(0.15);
        statusIcon = Icons.lock;
        break;
    }

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 56,
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: isSelected ? 2 : 1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(dayName, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textColor, letterSpacing: 0.5)),
              const SizedBox(height: 2),
              Text('$dayNumber', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: textColor)),
              if (statusIcon != null)
                Icon(statusIcon, size: 12, color: textColor),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Countdown Banner ──
class _CountdownBanner extends StatefulWidget {
  final int dayIndex;
  final Map<int, DateTime> timestamps;
  const _CountdownBanner({required this.dayIndex, required this.timestamps});

  @override
  State<_CountdownBanner> createState() => _CountdownBannerState();
}

class _CountdownBannerState extends State<_CountdownBanner> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final previousDay = widget.dayIndex - 1;
    if (previousDay < 0) return const SizedBox.shrink();

    final completedAt = widget.timestamps[previousDay];
    if (completedAt == null) return const SizedBox.shrink();

    final unlockTime = completedAt.add(const Duration(hours: 24));
    final remaining = unlockTime.difference(DateTime.now());

    if (remaining.isNegative) return const SizedBox.shrink();

    final hours = remaining.inHours;
    final minutes = remaining.inMinutes % 60;
    final seconds = remaining.inSeconds % 60;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.amber.withOpacity(0.12), Colors.orange.withOpacity(0.06)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.hourglass_top, color: Colors.amber, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Waiting Period', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber.shade800, fontSize: 13)),
                const SizedBox(height: 2),
                Text('You can preview this day but cannot interact until the timer ends.',
                    style: theme.textTheme.bodySmall?.copyWith(color: Colors.amber.shade700, fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
              style: TextStyle(fontWeight: FontWeight.w900, color: Colors.amber.shade800, fontSize: 18, fontFamily: 'monospace'),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Complete Button ──
class _CompleteButton extends ConsumerWidget {
  final int dayIndex;
  final WidgetRef ref;
  final dynamic plan;

  const _CompleteButton({required this.dayIndex, required this.ref, required this.plan});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Column(
                children: [
                  const Icon(Icons.check_circle, size: 64, color: Colors.green),
                  const SizedBox(height: 16),
                  Text('Complete Day ${dayIndex + 1}?', textAlign: TextAlign.center),
                ],
              ),
              content: const Text(
                'Marking this day as completed will start a 24-hour waiting period before the next day unlocks. This helps build consistent habits.',
                textAlign: TextAlign.center,
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    final currentPlan = ref.read(mealPlanProvider);
                    if (currentPlan != null) {
                      final dayPlan = currentPlan.dailyPlans[dayIndex];
                      for (var meal in dayPlan.meals) {
                        for (var item in meal.items) {
                          try {
                            final dbFood = localFoodDatabase.firstWhere((f) => f.id == item.food.id);
                            double grams = item.quantity;
                            if (item.food.unit != 'unidad') {
                              grams = item.quantity * 453.59;
                              if (grams > 1000) grams = item.quantity;
                            } else {
                              grams = item.quantity * 100.0;
                            }
                            ref.read(dailyMealsProvider.notifier).addFoodWithQuantity(dbFood, grams);
                          } catch (_) {}
                        }
                      }
                    }
                    ref.read(completedDaysProvider.notifier).markCompleted(dayIndex);
                    ref.read(completionTimestampsProvider.notifier).markDayCompleted(dayIndex);
                    ref.read(mealPlanStreakProvider.notifier).incrementStreak();
                  },
                  child: const Text('Yes, Complete Day', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green)),
                ),
              ],
            ),
          );
        },
        icon: const Icon(Icons.done_all, size: 24),
        label: const Text('MARK DAY AS COMPLETED', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 4,
        ),
      ),
    );
  }
}

// ── Mini Stat ──
class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MiniStat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: color)),
        Text(label.toUpperCase(), style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
