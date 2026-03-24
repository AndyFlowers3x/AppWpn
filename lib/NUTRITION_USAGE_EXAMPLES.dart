/// Ejemplo de uso completo del sistema de seguimiento nutricional
///
/// Este archivo demuestra cómo utilizar todos los componentes del módulo
/// de nutrición de forma integrada.

// ================================
// 1. SETUP INICIAL (en main.dart o app initiation)
// ================================

/*
void initializeNutritionSystem() async {
  final repository = NutritionRepository();
  await repository.init();
  
  // Cargar o crear objetivos iniciales
  final goals = await repository.getNutritionGoals();
  if (goals == null) {
    final newGoals = NutritionGoals.fromCalories(
      dailyCalories: 2000,
      proteinPercentage: 0.30,
      carbsPercentage: 0.45,
      fatPercentage: 0.25,
    );
    await repository.saveNutritionGoals(newGoals);
  }
}
*/

// ================================
// 2. USAR EN LA UI CON RIVERPOD
// ================================

/*
class DemoUsage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Obtener datos
    final daily = ref.watch(dailyNutritionProvider);
    final goals = ref.watch(nutritionGoalsProvider);
    final insights = ref.watch(insightsProvider(DateTime.now()));
    
    return daily.when(
      data: (dailyData) {
        return Column(
          children: [
            // Mostrar consumo
            Text('Consumidas: ${dailyData.totalMacros.calories} kcal'),
            
            // Añadir alimento
            ElevatedButton(
              onPressed: () async {
                final food = FoodItem(
                  id: '1',
                  name: 'Pollo',
                  calories: 165,
                  protein: 31,
                  carbs: 0,
                  fat: 3.6,
                );
                
                await ref.read(dailyNutritionProvider.notifier)
                  .addFoodConsumption(food, 150, 'g', MealType.lunch);
              },
              child: const Text('Añadir Alimento'),
            ),
            
            // Mostrar insights
            insights.when(
              data: (insightsList) => NutritionBotWidget(
                insights: insightsList,
              ),
              loading: () => CircularProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
            ),
          ],
        );
      },
      loading: () => CircularProgressIndicator(),
      error: (e, _) => Text('Error: $e'),
    );
  }
}
*/

// ================================
// 3. EJEMPLO DE ANÁLISIS SEMANAL
// ================================

/*
void analyzeWeeklyProgress(WidgetRef ref) async {
  final history = ref.watch(historicalProgressProvider);
  final analysisService = ref.watch(progressAnalysisServiceProvider);
  final goals = ref.watch(nutritionGoalsProvider);
  
  history.when(
    data: (historicalData) {
      goals.when(
        data: (nutritionGoals) {
          if (nutritionGoals != null) {
            // Análisis semanal
            final summary = analysisService.analyzProgress(
              historicalData,
              nutritionGoals,
              DateTime.now(),
            );
            
            print('Días registrados: ${summary.daysRecorded}');
            print('Tendencia: ${summary.trendLabel}');
            print('Adherencia semanal: ${(summary.weeklyStats.adherenceRate * 100).toStringAsFixed(0)}%');
            
            // Patrones
            final patterns = analysisService.detectPatterns(historicalData);
            for (final warning in patterns.warnings) {
              print('⚠️ $warning');
            }
          }
        },
        loading: () {},
        error: (_, __) {},
      );
    },
    loading: () {},
    error: (_, __) {},
  );
}
*/

// ================================
// 4. FLUJO COMPLETO DE UN DÍA
// ================================

/*
Future<void> completeDayFlow(WidgetRef ref) async {
  final dailyNotifier = ref.read(dailyNutritionProvider.notifier);
  final goalsAsync = ref.watch(nutritionGoalsProvider);
  final insightService = ref.watch(insightGenerationServiceProvider);
  
  // Mañana: Desayuno
  final huevo = FoodItem(
    id: '1',
    name: 'Huevo cocido',
    calories: 78,
    protein: 6.3,
    carbs: 0.6,
    fat: 5.3,
  );
  await dailyNotifier.addFoodConsumption(huevo, 2, 'units', MealType.breakfast);
  
  final avena = FoodItem(
    id: '2',
    name: 'Avena',
    calories: 150,
    protein: 5,
    carbs: 27,
    fat: 3,
  );
  await dailyNotifier.addFoodConsumption(avena, 50, 'g', MealType.breakfast);
  
  // Mediodía: Almuerzo
  final pollo = FoodItem(
    id: '3',
    name: 'Pechuga de pollo',
    calories: 165,
    protein: 31,
    carbs: 0,
    fat: 3.6,
  );
  await dailyNotifier.addFoodConsumption(pollo, 150, 'g', MealType.lunch);
  
  final arroz = FoodItem(
    id: '4',
    name: 'Arroz blanco',
    calories: 130,
    protein: 2.7,
    carbs: 28,
    fat: 0.3,
  );
  await dailyNotifier.addFoodConsumption(arroz, 150, 'g', MealType.lunch);
  
  // Tarde: Snack
  final manzana = FoodItem(
    id: '5',
    name: 'Manzana',
    calories: 52,
    protein: 0.3,
    carbs: 14,
    fat: 0.2,
  );
  await dailyNotifier.addFoodConsumption(manzana, 200, 'g', MealType.snack);
  
  // Noche: Cena
  final salmon = FoodItem(
    id: '6',
    name: 'Salmón',
    calories: 208,
    protein: 20,
    carbs: 0,
    fat: 13,
  );
  await dailyNotifier.addFoodConsumption(salmon, 150, 'g', MealType.dinner);
  
  // Generar insights
  final daily = ref.watch(dailyNutritionProvider);
  final goals = ref.watch(nutritionGoalsProvider);
  final history = ref.watch(historicalProgressProvider);
  
  daily.whenData((dailyData) {
    goals.whenData((goal) {
      history.whenData((hist) {
        if (goal != null) {
          final insights = insightService.generateDailyInsights(
            dailyData,
            goal,
            hist,
          );
          
          print('=== Insights del día ===');
          for (final insight in insights) {
            print('${insight.icon} ${insight.message}');
            if (insight.metric != null) {
              print('   📊 ${insight.metric}');
            }
            if (insight.suggestion != null) {
              print('   💡 ${insight.suggestion}');
            }
          }
        }
      });
    });
  });
}
*/

// ================================
// 5. CÁLCULO AUTOMÁTICO DE NECESIDADES
// ================================

/*
void calculateNutritionNeeds() {
  final calculationService = NutritionCalculationService();
  
  // Datos personales
  const weight = 75.0;  // kg
  const height = 180.0; // cm
  const age = 30;
  const gender = 'M';
  
  // Paso 1: Calcular TMB (Tasa Metabólica Basal)
  final bmr = calculationService.calculateBMR(gender, weight, height, age);
  print('Tu TMB: $bmr kcal/día');
  
  // Paso 2: Calcular TDEE con actividad
  final activityLevels = calculationService.activityLevels;
  final tdee = calculationService.calculateTDEE(
    bmr,
    activityLevels['moderadamente_activa']!,
  );
  print('Tu TDEE: $tdee kcal/día');
  
  // Paso 3: Crear objetivo según meta
  final goals = NutritionGoals.fromCalories(
    dailyCalories: tdee, // Mantenimiento
  );
  print('Objetivo de proteína: ${goals.proteinGrams}g');
  print('Objetivo de carbs: ${goals.carbsGrams}g');
  print('Objetivo de grasas: ${goals.fatGrams}g');
  
  // Para déficit de peso (-15%)
  final deficitCalories = calculationService.calculateDeficitCalories(tdee, 0.15);
  print('Calorías para perder peso: $deficitCalories kcal/día');
  
  // Para ganancia muscular (+10%)
  final surplusCalories = calculationService.calculateSurplusCalories(tdee, 0.10);
  print('Calorías para ganar músculo: $surplusCalories kcal/día');
}
*/

// ================================
// 6. COMPARACIÓN ENTRE PERÍODOS
// ================================

/*
void comparePeriods(WidgetRef ref) {
  final analysisService = ref.watch(progressAnalysisServiceProvider);
  final history = ref.watch(historicalProgressProvider);
  
  history.whenData((data) {
    final now = DateTime.now();
    final comparison = analysisService.comparePeriods(
      now.subtract(const Duration(days: 14)), // 2 semanas atrás
      now.subtract(const Duration(days: 7)),   // 1 semana atrás
      now.subtract(const Duration(days: 7)),   // 1 semana atrás
      now,                                      // Hoy
      data,
    );
    
    print('Cambio en calorías: ${comparison.calorieChange}');
    print('Cambio en proteína: ${comparison.proteinChange.toStringAsFixed(1)}g');
    print('Cambio en carbohidratos: ${comparison.carbsChange.toStringAsFixed(1)}g');
    print('Cambio en grasas: ${comparison.fatChange.toStringAsFixed(1)}g');
  });
}
*/

// ================================
// 7. INTEGRACIÓN CON NAVEGACIÓN
// ================================

/*
// En tu app_router.dart
final appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/progress',
      name: 'progress',
      builder: (context, state) => const ProgressDashboard(),
    ),
    GoRoute(
      path: '/progress/analytics',
      name: 'analytics',
      builder: (context, state) => const ProgressAnalyticsScreen(),
    ),
    GoRoute(
      path: '/progress/goals',
      name: 'goals',
      builder: (context, state) => const NutritionGoalsSetupScreen(),
    ),
  ],
);
*/

// ================================
// 8. BÚSQUEDA DE ALIMENTOS DE EJEMPLO
// ================================

/*
// Los alimentos de ejemplo están en sampleFoodItemsProvider
final sampleFoods = [
  FoodItem(
    id: 'chicken',
    name: 'Pollo a la parrilla',
    calories: 165,
    protein: 31,
    carbs: 0,
    fat: 3.6,
    category: 'Proteína',
  ),
  FoodItem(
    id: 'rice',
    name: 'Arroz blanco',
    calories: 130,
    protein: 2.7,
    carbs: 28,
    fat: 0.3,
    category: 'Carbohidratos',
  ),
  FoodItem(
    id: 'broccoli',
    name: 'Brócoli',
    calories: 34,
    protein: 2.8,
    carbs: 7,
    fat: 0.4,
    category: 'Vegetales',
  ),
  // ... más alimentos
];
*/

// ================================
// 9. MONITOREO EN TIEMPO REAL
// ================================

/*
class RealTimeMonitoring extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final daily = ref.watch(dailyNutritionProvider);
    
    return daily.when(
      data: (data) {
        final macros = data.totalMacros;
        
        return Column(
          children: [
            Text('Calorías: ${macros.calories}'),
            Text('Proteína: ${macros.protein.toStringAsFixed(1)}g'),
            Text('Carbohidratos: ${macros.carbs.toStringAsFixed(1)}g'),
            Text('Grasas: ${macros.fat.toStringAsFixed(1)}g'),
            // Los datos se actualizan automáticamente cuando se añaden alimentos
          ],
        );
      },
      loading: () => CircularProgressIndicator(),
      error: (e, _) => Text('Error: $e'),
    );
  }
}
*/

// ================================
// 10. EXPORTACIÓN E INTEGRACIÓN
// ================================

// En tu archivo principal, importa todo de una vez:
// import 'package:nutri_app/shared/nutrition_exports.dart';
// import 'package:nutri_app/features/progress/presentation/progress_exports.dart';

// Y listo - ¡todo el sistema está disponible!
