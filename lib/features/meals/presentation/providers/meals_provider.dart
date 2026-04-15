import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutri_app/core/constants/app_strings.dart';
import '../../../../shared/models/food_item.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../dashboard/presentation/screens/dashboard_screen.dart'; // To use NutritionCalculator
import 'package:nutri_app/core/utils/food_translator.dart';
import 'package:nutri_app/features/settings/presentation/providers/settings_provider.dart';
import 'package:nutri_app/features/settings/domain/models/settings_model.dart';
import 'package:nutri_app/shared/services/nutrition/nutrition_providers.dart';
import 'package:nutri_app/shared/models/food_consumption.dart';
import 'package:nutri_app/shared/models/daily_nutrition_data.dart';
import 'package:nutri_app/features/hydration/presentation/providers/hydration_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ==========================================
// 1. BASE DE DATOS LOCAL (80+ Alimentos)
// ==========================================
final localFoodDatabase = <FoodItem>[
  // --- FRUTAS ---
  FoodItem(id: 'f1', name: 'Manzana', category: 'Frutas', calories: 52, protein: 0.3, carbs: 14, fat: 0.2, imageUrl: 'https://img.icons8.com/color/96/apple.png'),
  FoodItem(id: 'f2', name: 'Plátano', category: 'Frutas', calories: 89, protein: 1.1, carbs: 23, fat: 0.3, imageUrl: 'https://img.icons8.com/color/96/banana.png'),
  FoodItem(id: 'f3', name: 'Fresa', category: 'Frutas', calories: 32, protein: 0.7, carbs: 7.7, fat: 0.3, imageUrl: 'https://img.icons8.com/color/96/strawberry.png'),
  FoodItem(id: 'f4', name: 'Arándanos', category: 'Frutas', calories: 57, protein: 0.7, carbs: 14.5, fat: 0.3, imageUrl: 'https://img.icons8.com/?size=100&id=gliul3LO5hl8&format=png&color=000000'),
  FoodItem(id: 'f5', name: 'Mango', category: 'Frutas', calories: 60, protein: 0.8, carbs: 15, fat: 0.4, imageUrl: 'https://img.icons8.com/color/96/mango.png'),
  FoodItem(id: 'f6', name: 'Piña', category: 'Frutas', calories: 50, protein: 0.5, carbs: 13, fat: 0.1, imageUrl: 'https://img.icons8.com/color/96/pineapple.png'),
  FoodItem(id: 'f7', name: 'Uva', category: 'Frutas', calories: 69, protein: 0.7, carbs: 18, fat: 0.2, imageUrl: 'https://img.icons8.com/color/96/grapes.png'),
  FoodItem(id: 'f8', name: 'Naranja', category: 'Frutas', calories: 47, protein: 0.9, carbs: 12, fat: 0.1, imageUrl: 'https://img.icons8.com/color/96/orange.png'),
  FoodItem(id: 'f9', name: 'Kiwi', category: 'Frutas', calories: 61, protein: 1.1, carbs: 15, fat: 0.5, imageUrl: 'https://img.icons8.com/color/96/kiwi.png'),
  FoodItem(id: 'f10', name: 'Pera', category: 'Frutas', calories: 57, protein: 0.4, carbs: 15, fat: 0.1, imageUrl: 'https://img.icons8.com/color/96/pear.png'),
  FoodItem(id: 'f11', name: 'Sandía', category: 'Frutas', calories: 30, protein: 0.6, carbs: 8, fat: 0.2, imageUrl: 'https://img.icons8.com/color/96/watermelon.png'),
  FoodItem(id: 'f12', name: 'Melón', category: 'Frutas', calories: 34, protein: 0.8, carbs: 8.2, fat: 0.2, imageUrl: 'https://img.icons8.com/color/96/melon.png'),

  // --- VERDURAS ---
  FoodItem(id: 'v1', name: 'Brócoli', category: 'Verduras', calories: 34, protein: 2.8, carbs: 6.6, fat: 0.4, imageUrl: 'https://img.icons8.com/color/96/broccoli.png'),
  FoodItem(id: 'v2', name: 'Espinaca', category: 'Verduras', calories: 23, protein: 2.9, carbs: 3.6, fat: 0.4, imageUrl: 'https://img.icons8.com/color/96/spinach.png'),
  FoodItem(id: 'v3', name: 'Zanahoria', category: 'Verduras', calories: 41, protein: 0.9, carbs: 10, fat: 0.2, imageUrl: 'https://img.icons8.com/color/96/carrot.png'),
  FoodItem(id: 'v4', name: 'Lechuga', category: 'Verduras', calories: 15, protein: 1.4, carbs: 2.9, fat: 0.2, imageUrl: 'https://img.icons8.com/color/96/lettuce.png'),
  FoodItem(id: 'v5', name: 'Pepino', category: 'Verduras', calories: 15, protein: 0.7, carbs: 3.6, fat: 0.1, imageUrl: 'https://img.icons8.com/color/96/cucumber.png'),
  FoodItem(id: 'v6', name: 'Calabacín', category: 'Verduras', calories: 17, protein: 1.2, carbs: 3.1, fat: 0.3, imageUrl: 'https://img.icons8.com/color/96/zucchini.png'),
  FoodItem(id: 'v7', name: 'Tomate', category: 'Verduras', calories: 18, protein: 0.9, carbs: 3.9, fat: 0.2, imageUrl: 'https://img.icons8.com/color/96/tomato.png'),
  FoodItem(id: 'v8', name: 'Cebolla', category: 'Verduras', calories: 40, protein: 1.1, carbs: 9, fat: 0.1, imageUrl: 'https://img.icons8.com/color/96/onion.png'),
  FoodItem(id: 'v9', name: 'Pimiento Rojo', category: 'Verduras', calories: 31, protein: 1, carbs: 6, fat: 0.3, imageUrl: 'https://img.icons8.com/color/96/paprika.png'),
  FoodItem(id: 'v10', name: 'Aguacate', category: 'Verduras', calories: 160, protein: 2, carbs: 8.5, fat: 14.7, imageUrl: 'https://img.icons8.com/color/96/avocado.png'),
  FoodItem(id: 'v11', name: 'Champiñón', category: 'Verduras', calories: 22, protein: 3.1, carbs: 3.3, fat: 0.3, imageUrl: 'https://img.icons8.com/color/96/mushroom.png'),
  FoodItem(id: 'v12', name: 'Coliflor', category: 'Verduras', calories: 25, protein: 1.9, carbs: 5, fat: 0.3, imageUrl: 'https://img.icons8.com/color/96/cauliflower.png'),

  // --- PROTEÍNAS ---
  FoodItem(id: 'p1', name: 'Pechuga de pollo', category: 'Proteínas', calories: 165, protein: 31, carbs: 0, fat: 3.6, imageUrl: 'https://cdn-icons-png.flaticon.com/512/5572/5572048.png'),
  FoodItem(id: 'p2', name: 'Carne de res magra', category: 'Proteínas', calories: 250, protein: 26, carbs: 0, fat: 15, imageUrl: 'https://img.icons8.com/color/96/steak.png'),
  FoodItem(id: 'p3', name: 'Atún en lata', category: 'Proteínas', calories: 116, protein: 25, carbs: 0, fat: 1, imageUrl: 'https://img.icons8.com/?size=100&id=97327&format=png&color=000000'),
  FoodItem(id: 'p4', name: 'Huevo (1 ud)', category: 'Proteínas', calories: 78, protein: 6, carbs: 0.6, fat: 5, imageUrl: 'https://img.icons8.com/color/96/egg.png'),
  FoodItem(id: 'p5', name: 'Clara de huevo', category: 'Proteínas', calories: 17, protein: 3.6, carbs: 0.2, fat: 0.1, imageUrl: 'https://img.icons8.com/color/96/egg.png'),
  FoodItem(id: 'p6', name: 'Salmón', category: 'Proteínas', calories: 208, protein: 20, carbs: 0, fat: 13, imageUrl: 'https://img.icons8.com/?size=100&id=GDLu68hanYhl&format=png&color=000000'),
  FoodItem(id: 'p7', name: 'Tofu', category: 'Proteínas', calories: 144, protein: 16, carbs: 2.8, fat: 8.7, imageUrl: 'https://img.icons8.com/?size=100&id=5INcNoMBcs01&format=png&color=000000'),
  FoodItem(id: 'p8', name: 'Pavo magro', category: 'Proteínas', calories: 189, protein: 29, carbs: 0, fat: 7, imageUrl: 'https://img.icons8.com/?size=100&id=ofHLeqQX1OCd&format=png&color=000000'),
  FoodItem(id: 'p9', name: 'Lentejas (100g)', category: 'Proteínas', calories: 116, protein: 9, carbs: 20, fat: 0.4, imageUrl: 'https://img.icons8.com/?size=100&id=cjMPIjXadTph&format=png&color=000000'),
  FoodItem(id: 'p10', name: 'Garbanzos', category: 'Proteínas', calories: 164, protein: 8.9, carbs: 27, fat: 2.6, imageUrl: 'https://img.icons8.com/color/96/chickpeas.png'),
  FoodItem(id: 'p11', name: 'Camarones', category: 'Proteínas', calories: 99, protein: 24, carbs: 0.2, fat: 0.3, imageUrl: 'https://img.icons8.com/color/96/prawn.png'),
  FoodItem(id: 'p12', name: 'Filete de tilapia', category: 'Proteínas', calories: 96, protein: 20, carbs: 0, fat: 1.7, imageUrl: 'https://img.icons8.com/?size=100&id=j5U6Y8S7pizB&format=png&color=000000'),

  // --- GRANOS ---
  FoodItem(id: 'g1', name: 'Arroz blanco', category: 'Granos', calories: 130, protein: 2.7, carbs: 28, fat: 0.3, imageUrl: 'https://img.icons8.com/color/96/rice-bowl.png'),
  FoodItem(id: 'g2', name: 'Arroz integral', category: 'Granos', calories: 111, protein: 2.6, carbs: 23, fat: 0.9, imageUrl: 'https://img.icons8.com/color/96/rice-bowl.png'),
  FoodItem(id: 'g3', name: 'Avena (100g)', category: 'Granos', calories: 389, protein: 16.9, carbs: 66, fat: 6.9, imageUrl: 'https://img.icons8.com/?size=100&id=8byShMEGgjzZ&format=png&color=000000'),
  FoodItem(id: 'g4', name: 'Quinoa', category: 'Granos', calories: 120, protein: 4.4, carbs: 21.3, fat: 1.9, imageUrl: 'https://img.icons8.com/?size=100&id=Fo8CKUpKZqn0&format=png&color=000000'),
  FoodItem(id: 'g5', name: 'Pasta cocida', category: 'Granos', calories: 131, protein: 5, carbs: 25, fat: 1.1, imageUrl: 'https://img.icons8.com/color/96/spaghetti.png'),
  FoodItem(id: 'g6', name: 'Pan integral', category: 'Granos', calories: 247, protein: 13, carbs: 41, fat: 3.4, imageUrl: 'https://img.icons8.com/color/96/bread.png'),
  FoodItem(id: 'g7', name: 'Pan blanco', category: 'Granos', calories: 265, protein: 9, carbs: 49, fat: 3.2, imageUrl: 'https://img.icons8.com/color/96/bread.png'),
  FoodItem(id: 'g8', name: 'Tortilla de maíz', category: 'Granos', calories: 218, protein: 6, carbs: 45, fat: 3, imageUrl: 'https://img.icons8.com/?size=100&id=9kpgCk80KDsl&format=png&color=000000'),
  FoodItem(id: 'g9', name: 'Amaranto', category: 'Granos', calories: 371, protein: 14, carbs: 65, fat: 7, imageUrl: 'https://img.icons8.com/?size=100&id=BiPR2UOvKi5q&format=png&color=000000'),
  FoodItem(id: 'g10', name: 'Cereal de maíz', category: 'Granos', calories: 357, protein: 8, carbs: 85, fat: 0.4, imageUrl: 'https://img.icons8.com/color/96/cereal.png'),

  // --- LÁCTEOS ---
  FoodItem(id: 'l1', name: 'Leche entera', category: 'Lácteos', calories: 61, protein: 3.2, carbs: 4.8, fat: 3.3, imageUrl: 'https://img.icons8.com/color/96/milk-bottle.png'),
  FoodItem(id: 'l2', name: 'Leche descremada', category: 'Lácteos', calories: 34, protein: 3.4, carbs: 5, fat: 0.1, imageUrl: 'https://img.icons8.com/color/96/milk-bottle.png'),
  FoodItem(id: 'l3', name: 'Yogurt griego', category: 'Lácteos', calories: 59, protein: 10, carbs: 3.6, fat: 0.4, imageUrl: 'https://img.icons8.com/color/96/yogurt.png'),
  FoodItem(id: 'l4', name: 'Queso panela', category: 'Lácteos', calories: 293, protein: 18, carbs: 3, fat: 23, imageUrl: 'https://img.icons8.com/?size=100&id=12888&format=png&color=000000'),
  FoodItem(id: 'l5', name: 'Queso oaxaca', category: 'Lácteos', calories: 356, protein: 22, carbs: 2, fat: 28, imageUrl: 'https://img.icons8.com/?size=100&id=12888&format=png&color=000000'),
  FoodItem(id: 'l6', name: 'Requesón', category: 'Lácteos', calories: 98, protein: 11, carbs: 3.4, fat: 4.3, imageUrl: 'https://img.icons8.com/?size=100&id=8PzH81AMsdIS&format=png&color=000000'),
  FoodItem(id: 'l7', name: 'Mantequilla', category: 'Lácteos', calories: 717, protein: 0.9, carbs: 0.1, fat: 81, imageUrl: 'https://img.icons8.com/color/96/butter.png'),

  // --- SNACKS ---
  FoodItem(id: 's1', name: 'Almendras', category: 'Snacks', calories: 579, protein: 21, carbs: 22, fat: 50, imageUrl: 'https://img.icons8.com/color/96/almond.png'),
  FoodItem(id: 's2', name: 'Nueces', category: 'Snacks', calories: 654, protein: 15, carbs: 14, fat: 65, imageUrl: 'https://img.icons8.com/?size=100&id=18055&format=png&color=000000'),
  FoodItem(id: 's3', name: 'Barra de proteína', category: 'Snacks', calories: 200, protein: 20, carbs: 22, fat: 6, imageUrl: 'https://img.icons8.com/?size=100&id=EMTE3k2k4HXy&format=png&color=000000'),
  FoodItem(id: 's4', name: 'Chocolate oscuro 85%', category: 'Snacks', calories: 598, protein: 7.8, carbs: 46, fat: 43, imageUrl: 'https://img.icons8.com/color/96/chocolate-bar.png'),
  FoodItem(id: 's5', name: 'Cacahuates', category: 'Snacks', calories: 567, protein: 26, carbs: 16, fat: 49, imageUrl: 'https://img.icons8.com/color/96/peanuts.png'),
  FoodItem(id: 's6', name: 'Palomitas naturales', category: 'Snacks', calories: 387, protein: 13, carbs: 78, fat: 4.5, imageUrl: 'https://img.icons8.com/color/96/popcorn.png'),
  FoodItem(id: 's7', name: 'Gelatina sin azúcar', category: 'Snacks', calories: 10, protein: 1.2, carbs: 0, fat: 0, imageUrl: 'https://img.icons8.com/color/96/jelly.png'),
  FoodItem(id: 's8', name: 'Galletas María', category: 'Snacks', calories: 436, protein: 7.5, carbs: 75, fat: 11, imageUrl: 'https://img.icons8.com/color/96/cookies.png'),

  // --- BEBIDAS ---
  FoodItem(id: 'b1', name: 'Agua natural', category: 'Bebidas', calories: 0, protein: 0, carbs: 0, fat: 0, imageUrl: 'https://img.icons8.com/color/96/water-bottle.png'),
  FoodItem(id: 'b2', name: 'Café negro', category: 'Bebidas', calories: 2, protein: 0.1, carbs: 0, fat: 0, imageUrl: 'https://img.icons8.com/color/96/coffee-to-go.png'),
  FoodItem(id: 'b3', name: 'Té verde', category: 'Bebidas', calories: 0, protein: 0, carbs: 0, fat: 0, imageUrl: 'https://img.icons8.com/color/96/tea-cup.png'),
  FoodItem(id: 'b4', name: 'Jugo de naranja', category: 'Bebidas', calories: 45, protein: 0.7, carbs: 10, fat: 0.2, imageUrl: 'https://img.icons8.com/color/96/orange-juice.png'),
  FoodItem(id: 'b5', name: 'Batido de proteína', category: 'Bebidas', calories: 120, protein: 24, carbs: 3, fat: 1, imageUrl: 'https://img.icons8.com/?size=100&id=HB7YagJ1EheS&format=png&color=000000'),
  FoodItem(id: 'b6', name: 'Refresco sin azúcar', category: 'Bebidas', calories: 1, protein: 0, carbs: 0, fat: 0, imageUrl: 'https://img.icons8.com/color/96/soda-can.png'),
  FoodItem(id: 'b7', name: 'Agua de coco', category: 'Bebidas', calories: 19, protein: 0.7, carbs: 3.7, fat: 0.2, imageUrl: 'https://img.icons8.com/color/96/coconut-cocktail.png'),
  FoodItem(id: 'b8', name: 'Bebida deportiva', category: 'Bebidas', calories: 24, protein: 0, carbs: 6, fat: 0, imageUrl: 'https://img.icons8.com/?size=100&id=zTvB9iLgc4tN&format=png&color=000000'),
];

// ==========================================
// 2. STATE PROVIDERS FOR SEARCH & LIST
// ==========================================

// This exposes the full local database, filtered by standard query parameters
final foodListProvider = Provider.family<List<FoodItem>, String>((ref, query) {
  final lang = ref.watch(settingsProvider).language;

  if (query.isEmpty) return localFoodDatabase;

  final q = query.toLowerCase();

  return localFoodDatabase.where((item) {
    final translatedName = FoodTranslator.translate(item.name, lang).toLowerCase();
    final category = item.category.toLowerCase();

    return translatedName.contains(q) || category.contains(q);
  }).toList();
});

// A simple provider for the selected category filter
final selectedCategoryProvider = StateProvider<String>((ref) => 'Todos');

// Returns the filtered list based on the search query AND the selected category
final filteredFoodListProvider = Provider.family<List<FoodItem>, String>((ref, query) {
  final list = ref.watch(foodListProvider(query));
  final category = ref.watch(selectedCategoryProvider);
  final lang = ref.watch(settingsProvider).language;

  // 🔥 convertir categoría traducida → español base
  String normalizedCategory;

  switch (category) {
    case 'All':
    case 'Tous':
    case 'Tutti':
      normalizedCategory = 'Todos';
      break;

    case 'Fruits':
    case 'Frutta':
      normalizedCategory = 'Frutas';
      break;

    case 'Vegetables':
    case 'Légumes':
    case 'Verdure':
      normalizedCategory = 'Verduras';
      break;

    case 'Proteins':
    case 'Protéines':
    case 'Proteine':
      normalizedCategory = 'Proteínas';
      break;

    case 'Grains':
    case 'Céréales':
    case 'Cereali':
      normalizedCategory = 'Granos';
      break;

    case 'Dairy':
    case 'Produits laitiers':
    case 'Latticini':
      normalizedCategory = 'Lácteos';
      break;

    case 'Snacks':
    case 'Snack':
      normalizedCategory = 'Snacks';
      break;

    case 'Drinks':
    case 'Boissons':
    case 'Bevande':
      normalizedCategory = 'Bebidas';
      break;

    default:
      normalizedCategory = category; // español
  }

  if (normalizedCategory == 'Todos') return list;

  return list.where((f) => f.category == normalizedCategory).toList();
});

// ==========================================
// 3. CONSUMED FOOD ENTRY (with quantity)
// ==========================================
class ConsumedFood {
  final String entryId; // unique entry ID
  final FoodItem food;
  final double quantityGrams; // user-entered quantity in grams
  final DateTime timestamp;

  ConsumedFood({
    required this.entryId,
    required this.food,
    required this.quantityGrams,
    required this.timestamp,
  });

  // Formula: valor_total = (valor_base / 100) * cantidad
  int get scaledCalories => ((food.calories / 100) * quantityGrams).round();
  double get scaledProtein => (food.protein / 100) * quantityGrams;
  double get scaledCarbs => (food.carbs / 100) * quantityGrams;
  double get scaledFat => (food.fat / 100) * quantityGrams;

  double get quantityLb => quantityGrams / 453.592;
}

// ==========================================
// 4. DAILY MEALS PROVIDER (LOG ITEMS)
//    SINGLE SOURCE OF TRUTH
// ==========================================
class DailyMealsNotifier extends StateNotifier<List<ConsumedFood>> {
  final Ref ref;

  DailyMealsNotifier(this.ref) : super([]) {
    ref.listen<AsyncValue<DailyNutritionData>>(dailyNutritionProvider, (prev, next) {
      if (next is AsyncData<DailyNutritionData>) {
        state = next.value.foodConsumptions.map((fc) => ConsumedFood(
          entryId: fc.id,
          food: fc.foodItem,
          quantityGrams: fc.quantity,
          timestamp: fc.consumedAt,
        )).toList();
      }
    }, fireImmediately: true);
  }

  void addFoodWithQuantity(FoodItem food, double quantityGrams) {
    final hour = DateTime.now().hour;
    MealType type = MealType.snack;
    if (hour >= 6 && hour < 11) type = MealType.breakfast;
    else if (hour >= 11 && hour < 16) type = MealType.lunch;
    else if (hour >= 18 && hour < 23) type = MealType.dinner;

    ref.read(dailyNutritionProvider.notifier).addFoodConsumption(
      food, quantityGrams, 'g', type
    );
  }

  void addFood(FoodItem food) {
    addFoodWithQuantity(food, 100.0);
  }

  void removeFood(ConsumedFood entry) {
    ref.read(dailyNutritionProvider.notifier).removeFoodConsumption(entry.entryId);
  }

  void removeById(String entryId) {
    ref.read(dailyNutritionProvider.notifier).removeFoodConsumption(entryId);
  }
}

final dailyMealsProvider = StateNotifierProvider<DailyMealsNotifier, List<ConsumedFood>>((ref) {
  return DailyMealsNotifier(ref);
});

// ==========================================
// 5. COMPUTED TOTALS PROVIDER (MACROS)
//    Reactive - recalculates on any meal change
// ==========================================
class ComputedTotals {
  final int currentCalories;
  final double currentProtein;
  final double currentCarbs;
  final double currentFat;
  final int mealCount;
  final double currentHydrationMl;
  final double targetHydrationMl;

  ComputedTotals(
    this.currentCalories,
    this.currentProtein,
    this.currentCarbs,
    this.currentFat,
    this.mealCount,
    this.currentHydrationMl,
    this.targetHydrationMl,
  );

  /// Composite daily progress: average of calories, protein, carbs, fat, and hydration progress
  double dailyProgress(DailyTargets targets) {
    final calP = targets.targetCalories > 0
        ? (currentCalories / targets.targetCalories).clamp(0.0, 1.0)
        : 0.0;
    final proP = targets.targetProtein > 0
        ? (currentProtein / targets.targetProtein).clamp(0.0, 1.0)
        : 0.0;
    final carbP = targets.targetCarbs > 0
        ? (currentCarbs / targets.targetCarbs).clamp(0.0, 1.0)
        : 0.0;
    final fatP = targets.targetFat > 0
        ? (currentFat / targets.targetFat).clamp(0.0, 1.0)
        : 0.0;
    final hydP = targetHydrationMl > 0
        ? (currentHydrationMl / targetHydrationMl).clamp(0.0, 1.0)
        : 0.0;
    return ((calP + proP + carbP + fatP + hydP) / 5).clamp(0.0, 1.0);
  }
}

final computedProvider = Provider<ComputedTotals>((ref) {
  final meals = ref.watch(dailyMealsProvider);
  final hydration = ref.watch(hydrationProvider);
  int cals = 0;
  double p = 0, c = 0, f = 0;
  for (var entry in meals) {
    cals += entry.scaledCalories;
    p += entry.scaledProtein;
    c += entry.scaledCarbs;
    f += entry.scaledFat;
  }
  return ComputedTotals(
    cals, p, c, f, meals.length,
    hydration.currentMl,
    hydration.targetMl,
  );
});

// ==========================================
// 6. DAILY TARGETS PROVIDER 
// ==========================================
// Integrates precisely with the same math used in Dashboard
class DailyTargets {
  final int targetCalories;
  final double targetProtein;
  final double targetCarbs;
  final double targetFat;

  DailyTargets(this.targetCalories, this.targetProtein, this.targetCarbs, this.targetFat);
}

final dailyTargetsProvider = Provider<DailyTargets>((ref) {
  final user = ref.watch(authProvider).user;
  if (user == null) return DailyTargets(2000, 100, 200, 60); // Default fallback
  
  return DailyTargets(
    NutritionCalculator.getDailyCalories(user),
    NutritionCalculator.getProteinGrams(user),
    NutritionCalculator.getCarbsGrams(user),
    NutritionCalculator.getFatGrams(user),
  );
});

// ==========================================
// 7. STREAK PROVIDER (Persistent with date tracking)
// ==========================================
class StreakNotifier extends StateNotifier<int> {
  static const _streakKey = 'streak_count';
  static const _lastDateKey = 'streak_last_date';

  StreakNotifier() : super(1) {
    _loadFromStorage();
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  String _yesterdayKey() {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
  }

  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedStreak = prefs.getInt(_streakKey) ?? 0;
      final lastDate = prefs.getString(_lastDateKey) ?? '';
      final today = _todayKey();
      final yesterday = _yesterdayKey();

      if (lastDate == today) {
        // Already opened today - restore streak
        state = savedStreak > 0 ? savedStreak : 1;
      } else if (lastDate == yesterday) {
        // Consecutive day - increment streak
        state = savedStreak + 1;
        await _persist();
      } else {
        // Missed a day or first time - reset streak
        state = 1;
        await _persist();
      }
    } catch (_) {
      state = 1;
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_streakKey, state);
      await prefs.setString(_lastDateKey, _todayKey());
    } catch (_) {}
  }

  Future<void> recordActivity() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final today = _todayKey();
      final lastDate = prefs.getString(_lastDateKey) ?? '';

      if (lastDate != today) {
        await _persist();
      }
    } catch (_) {}
  }
}

final streakProvider = StateNotifierProvider<StreakNotifier, int>((ref) {
  return StreakNotifier();
});

// For backward compatibility
class MealsState {
  final bool isLoading = false;
  final List<dynamic> todayMeals = [];
}
