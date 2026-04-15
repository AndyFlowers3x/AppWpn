import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../shared/nutrition_exports.dart';
import '../widgets/bot_and_notes.dart';
import '../widgets/status_cards.dart';

/// Pantalla principal del dashboard de progreso nutricional
class ProgressDashboard extends ConsumerWidget {
  const ProgressDashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentDate = ref.watch(currentDateProvider);
    final dailyNotifier = ref.watch(dailyNutritionProvider.notifier);
    final dailyData = ref.watch(dailyNutritionProvider);
    final goalsAsync = ref.watch(nutritionGoalsProvider);
    final insightsAsync = ref.watch(insightsProvider(currentDate));
    final historyAsync = ref.watch(historicalProgressProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seguimiento Nutricional'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () {
              _showDatePicker(context, currentDate, ref, dailyNotifier);
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.refresh(historicalProgressProvider);
          await ref.refresh(insightsProvider(currentDate));
        },
        child: dailyData.when(
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (error, st) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Error: $error'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    ref.invalidate(dailyNutritionProvider);
                  },
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
          data: (data) => _buildDashboard(
            context,
            ref,
            currentDate,
            data,
            goalsAsync,
            insightsAsync,
            dailyNotifier,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddFoodDialog(context, ref, dailyNotifier);
        },
        child: const Icon(Icons.add),
        tooltip: 'Añadir alimento',
      ),
    );
  }

  Widget _buildDashboard(
    BuildContext context,
    WidgetRef ref,
    DateTime currentDate,
    DailyNutritionData data,
    AsyncValue<NutritionGoals?> goalsAsync,
    AsyncValue<List<BotInsight>> insightsAsync,
    DailyNutritionNotifier dailyNotifier,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: goalsAsync.when(
        data: (goals) => goals != null
            ? _buildContentWithGoals(
                context,
                data,
                goals,
                insightsAsync,
                dailyNotifier,
              )
            : _buildNoGoalsWidget(context),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, st) => Center(
          child: Text('Error cargando objetivos: $error'),
        ),
      ),
    );
  }

  Widget _buildContentWithGoals(
    BuildContext context,
    DailyNutritionData data,
    NutritionGoals goals,
    AsyncValue<List<BotInsight>> insightsAsync,
    DailyNutritionNotifier dailyNotifier,
  ) {
    final totalMacros = data.totalMacros;
    final remaining = goals.targetMacros - totalMacros;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Fecha
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.formattedDateLong,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                '${data.mealCount} comida${data.mealCount != 1 ? 's' : ''} registrada${data.mealCount != 1 ? 's' : ''}',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),

        // Tarjeta de calorías
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: CaloriesCard(
            consumed: totalMacros.calories,
            target: goals.dailyCalories,
            remaining: remaining.calories.clamp(0, 99999),
          ),
        ),

        // Tarjetas de macronutrientes
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.1,
          children: [
            MacroNutrientCard(
              label: 'Proteína',
              current: totalMacros.protein,
              target: goals.proteinGrams,
              unit: 'g',
              color: Colors.red,
              icon: Icons.fitness_center,
            ),
            MacroNutrientCard(
              label: 'Carbohidratos',
              current: totalMacros.carbs,
              target: goals.carbsGrams,
              unit: 'g',
              color: Colors.amber,
              icon: Icons.grain,
            ),
            MacroNutrientCard(
              label: 'Grasas',
              current: totalMacros.fat,
              target: goals.fatGrams,
              unit: 'g',
              color: Colors.orange,
              icon: Icons.opacity,
            ),
            MacroNutrientCard(
              label: 'Agua',
              current: data.waterGlassesConsumed.toDouble(),
              target: goals.waterGlassesPerDay.toDouble(),
              unit: 'vasos',
              color: Colors.blue,
              icon: Icons.local_drink,
              onTap: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Registrar Agua'),
                    content: const Text('¿Añadir un vaso de agua?'),
                    actions: [
                      TextButton(
                        onPressed: () {
                          if (data.waterGlassesConsumed > 0) {
                            dailyNotifier.updateWaterGlasses(data.waterGlassesConsumed - 1);
                          }
                          Navigator.pop(ctx);
                        },
                        child: const Text('Quitar Vaso (-\u{1F4A7})'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          dailyNotifier.updateWaterGlasses(data.waterGlassesConsumed + 1);
                          Navigator.pop(ctx);
                        },
                        child: const Text('Añadir Vaso (+\u{1F4A7})'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Bot de insights
        insightsAsync.when(
          data: (insights) => NutritionBotWidget(
            insights: insights,
          ),
          loading: () => Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Column(
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 12),
                    Text(
                      'Generando insights...',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
          error: (error, st) => Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Error cargando insights: $error'),
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Notas de rendimiento
        PerformanceNotesWidget(
          date: DateFormat('dd/MM/yyyy').format(DateTime.now()),
          mealCount: data.mealCount,
          calories: totalMacros.calories,
          targetCalories: goals.dailyCalories,
          protein: totalMacros.protein,
          targetProtein: goals.proteinGrams,
        ),

        const SizedBox(height: 20),

        // Comidas registradas
        MealsCard(
          mealCount: data.mealCount,
          targetMeals: goals.targetMealsPerDay,
          mealsByType: data.mealCountByType,
        ),

        const SizedBox(height: 20),

        // Historial de comidas del día
        if (data.foodConsumptions.isNotEmpty) ...[
          Text(
            'Alimentos registrados',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _buildFoodList(data, dailyNotifier),
          const SizedBox(height: 20),
        ] else ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.restaurant,
                    size: 48,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No hay alimentos registrados',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ],
    );
  }

  Widget _buildFoodList(
    DailyNutritionData data,
    DailyNutritionNotifier dailyNotifier,
  ) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: data.foodConsumptions.length,
      itemBuilder: (context, index) {
        final consumption = data.foodConsumptions[index];
        final macros = consumption.adjustedMacronutrients;

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Icon(
              _getMealTypeIcon(consumption.mealType),
              color: _getMealTypeColor(consumption.mealType),
            ),
            title: Text(consumption.foodItem.name),
            subtitle: Text(
              '${consumption.quantity}${consumption.unit} • ${macros.calories} kcal',
              style: const TextStyle(fontSize: 12),
            ),
            trailing: PopupMenuButton(
              itemBuilder: (context) => [
                PopupMenuItem(
                  child: const Text('Eliminar'),
                  onTap: () {
                    dailyNotifier
                        .removeFoodConsumption(consumption.id);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNoGoalsWidget(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.track_changes,
            size: 64,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          Text(
            'No tienes objetivos nutricionales',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Establece tus objetivos para comenzar a registrar tu progreso',
            style: TextStyle(color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              // Navegar a configuración de objetivos
            },
            child: const Text('Establecer Objetivos'),
          ),
        ],
      ),
    );
  }

  void _showDatePicker(
    BuildContext context,
    DateTime currentDate,
    WidgetRef ref,
    DailyNutritionNotifier dailyNotifier,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: currentDate.subtract(const Duration(days: 365)),
      lastDate: currentDate,
    );

    if (picked != null) {
      ref.read(currentDateProvider.notifier).state = picked;
      await dailyNotifier.changeDate(picked);
    }
  }

  void _showAddFoodDialog(
    BuildContext context,
    WidgetRef ref,
    DailyNutritionNotifier dailyNotifier,
  ) {
    showDialog(
      context: context,
      builder: (context) => _AddFoodDialog(
        onAdd: (food, quantity, unit, mealType) {
          dailyNotifier.addFoodConsumption(food, quantity, unit, mealType);
          Navigator.pop(context);
        },
      ),
    );
  }

  IconData _getMealTypeIcon(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return Icons.wb_sunny;
      case MealType.lunch:
        return Icons.restaurant;
      case MealType.dinner:
        return Icons.nights_stay;
      case MealType.snack:
        return Icons.fastfood;
      case MealType.other:
        return Icons.more_horiz;
      default:
        return Icons.more_horiz;
    }
  }

  Color _getMealTypeColor(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return Colors.orange;
      case MealType.lunch:
        return Colors.green;
      case MealType.dinner:
        return Colors.indigo;
      case MealType.snack:
        return Colors.red;
      case MealType.other:
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }
}

/// Diálogo para añadir alimentos
class _AddFoodDialog extends ConsumerWidget {
  final Function(FoodItem, double, String, MealType) onAdd;

  const _AddFoodDialog({required this.onAdd});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foods = ref.watch(sampleFoodItemsProvider);
    final quantityController = TextEditingController(text: '100');
    final unitController = TextEditingController(text: 'g');
    FoodItem? selectedFood;
    MealType selectedMealType = MealType.lunch;

    return StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: const Text('Añadir Alimento'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Alimento'),
              const SizedBox(height: 8),
              DropdownButton<FoodItem>(
                isExpanded: true,
                hint: const Text('Selecciona un alimento'),
                value: selectedFood,
                items: foods
                    .map((f) => DropdownMenuItem(value: f, child: Text(f.name)))
                    .toList(),
                onChanged: (food) {
                  setState(() => selectedFood = food);
                },
              ),
              const SizedBox(height: 16),
              const Text('Cantidad'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: quantityController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: '100',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: unitController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'g',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Tipo de Comida'),
              const SizedBox(height: 8),
              DropdownButton<MealType>(
                isExpanded: true,
                value: selectedMealType,
                items: MealType.values
                    .map((mt) => DropdownMenuItem(
                          value: mt,
                          child: Text(_getMealTypeName(mt)),
                        ))
                    .toList(),
                onChanged: (meal) {
                  if (meal != null) setState(() => selectedMealType = meal);
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: selectedFood != null
                ? () {
                    final quantity =
                        double.tryParse(quantityController.text) ?? 100;
                    const unit = 'g';
                    onAdd(selectedFood!, quantity, unit, selectedMealType);
                  }
                : null,
            child: const Text('Añadir'),
          ),
        ],
      ),
    );
  }

  String _getMealTypeName(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return 'Desayuno';
      case MealType.lunch:
        return 'Almuerzo';
      case MealType.dinner:
        return 'Cena';
      case MealType.snack:
        return 'Snack';
      case MealType.other:
        return 'Otro';
      default:
        return 'Otro';
    }
  }
}
