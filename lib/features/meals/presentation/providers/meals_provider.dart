import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/models/food_item.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../dashboard/presentation/screens/dashboard_screen.dart'; // To use NutritionCalculator

// ==========================================
// 1. BASE DE DATOS LOCAL (80+ Alimentos)
// ==========================================
final localFoodDatabase = <FoodItem>[
  // --- FRUTAS ---
  FoodItem(id: 'f1', name: 'Manzana', category: 'Frutas', calories: 52, protein: 0.3, carbs: 14, fat: 0.2, imageUrl: 'https://images.unsplash.com/photo-1560806887-1e4cd0b6faa6?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'f2', name: 'Plátano', category: 'Frutas', calories: 89, protein: 1.1, carbs: 23, fat: 0.3, imageUrl: 'https://images.unsplash.com/photo-1587132137056-bfbf0137329b?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'f3', name: 'Fresa', category: 'Frutas', calories: 32, protein: 0.7, carbs: 7.7, fat: 0.3, imageUrl: 'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'f4', name: 'Arándanos', category: 'Frutas', calories: 57, protein: 0.7, carbs: 14.5, fat: 0.3, imageUrl: 'https://images.unsplash.com/photo-1498557850523-fd3d118b962e?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'f5', name: 'Mango', category: 'Frutas', calories: 60, protein: 0.8, carbs: 15, fat: 0.4, imageUrl: 'https://images.unsplash.com/photo-1553279768-865429fa0078?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'f6', name: 'Piña', category: 'Frutas', calories: 50, protein: 0.5, carbs: 13, fat: 0.1, imageUrl: 'https://images.unsplash.com/photo-1550258987-190a2d41a8ba?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'f7', name: 'Uva', category: 'Frutas', calories: 69, protein: 0.7, carbs: 18, fat: 0.2, imageUrl: 'https://images.unsplash.com/photo-1537640538966-79f369143f8f?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'f8', name: 'Naranja', category: 'Frutas', calories: 47, protein: 0.9, carbs: 12, fat: 0.1, imageUrl: 'https://images.unsplash.com/photo-1582979512210-99b6a53386f9?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'f9', name: 'Kiwi', category: 'Frutas', calories: 61, protein: 1.1, carbs: 15, fat: 0.5, imageUrl: 'https://images.unsplash.com/photo-1585059895524-72359e06138a?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'f10', name: 'Pera', category: 'Frutas', calories: 57, protein: 0.4, carbs: 15, fat: 0.1, imageUrl: 'https://images.unsplash.com/photo-1614832560592-be224e756c9a?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'f11', name: 'Sandía', category: 'Frutas', calories: 30, protein: 0.6, carbs: 8, fat: 0.2, imageUrl: 'https://images.unsplash.com/photo-1587049352851-8d4e89134b12?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'f12', name: 'Melón', category: 'Frutas', calories: 34, protein: 0.8, carbs: 8.2, fat: 0.2, imageUrl: 'https://images.unsplash.com/photo-1571575173700-afb9492e6a50?auto=format&fit=crop&w=200&q=80'),

  // --- VERDURAS ---
  FoodItem(id: 'v1', name: 'Brócoli', category: 'Verduras', calories: 34, protein: 2.8, carbs: 6.6, fat: 0.4, imageUrl: 'https://images.unsplash.com/photo-1583663848850-46af132dc08e?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'v2', name: 'Espinaca', category: 'Verduras', calories: 23, protein: 2.9, carbs: 3.6, fat: 0.4, imageUrl: 'https://images.unsplash.com/photo-1576045057995-568f588f82fb?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'v3', name: 'Zanahoria', category: 'Verduras', calories: 41, protein: 0.9, carbs: 10, fat: 0.2, imageUrl: 'https://images.unsplash.com/photo-1598170845058-32b9d6a5da37?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'v4', name: 'Lechuga', category: 'Verduras', calories: 15, protein: 1.4, carbs: 2.9, fat: 0.2, imageUrl: 'https://images.unsplash.com/photo-1622206151226-18ca2c9ab4a1?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'v5', name: 'Pepino', category: 'Verduras', calories: 15, protein: 0.7, carbs: 3.6, fat: 0.1, imageUrl: 'https://images.unsplash.com/photo-1604908176997-125f25cc6f3d?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'v6', name: 'Calabacín', category: 'Verduras', calories: 17, protein: 1.2, carbs: 3.1, fat: 0.3, imageUrl: 'https://images.unsplash.com/photo-1518568740560-333139a07c9b?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'v7', name: 'Tomate', category: 'Verduras', calories: 18, protein: 0.9, carbs: 3.9, fat: 0.2, imageUrl: 'https://images.unsplash.com/photo-1592924357228-91a4daadcfea?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'v8', name: 'Cebolla', category: 'Verduras', calories: 40, protein: 1.1, carbs: 9, fat: 0.1, imageUrl: 'https://images.unsplash.com/photo-1618512496248-a07fe83aa8cb?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'v9', name: 'Pimiento Rojo', category: 'Verduras', calories: 31, protein: 1, carbs: 6, fat: 0.3, imageUrl: 'https://images.unsplash.com/photo-1563514227147-6d2ff665a6a0?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'v10', name: 'Aguacate', category: 'Verduras', calories: 160, protein: 2, carbs: 8.5, fat: 14.7, imageUrl: 'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'v11', name: 'Champiñón', category: 'Verduras', calories: 22, protein: 3.1, carbs: 3.3, fat: 0.3, imageUrl: 'https://images.unsplash.com/photo-1611077543936-398fe4112e84?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'v12', name: 'Coliflor', category: 'Verduras', calories: 25, protein: 1.9, carbs: 5, fat: 0.3, imageUrl: 'https://images.unsplash.com/photo-1568584711075-3d021a7c3ca3?auto=format&fit=crop&w=200&q=80'),

  // --- PROTEÍNAS ---
  FoodItem(id: 'p1', name: 'Pechuga de pollo', category: 'Proteínas', calories: 165, protein: 31, carbs: 0, fat: 3.6, imageUrl: 'https://images.unsplash.com/photo-1604503468506-a8da13d82791?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'p2', name: 'Carne de res magra', category: 'Proteínas', calories: 250, protein: 26, carbs: 0, fat: 15, imageUrl: 'https://images.unsplash.com/photo-1603048297172-c92544798d5e?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'p3', name: 'Atún en lata', category: 'Proteínas', calories: 116, protein: 25, carbs: 0, fat: 1, imageUrl: 'https://images.unsplash.com/photo-1588636254705-cb60da324c43?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'p4', name: 'Huevo (1 ud)', category: 'Proteínas', calories: 78, protein: 6, carbs: 0.6, fat: 5, imageUrl: 'https://images.unsplash.com/photo-1587486913049-53fc88980cfc?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'p5', name: 'Clara de huevo', category: 'Proteínas', calories: 17, protein: 3.6, carbs: 0.2, fat: 0.1, imageUrl: 'https://images.unsplash.com/photo-1587486913049-53fc88980cfc?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'p6', name: 'Salmón', category: 'Proteínas', calories: 208, protein: 20, carbs: 0, fat: 13, imageUrl: 'https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'p7', name: 'Tofu', category: 'Proteínas', calories: 144, protein: 16, carbs: 2.8, fat: 8.7, imageUrl: 'https://images.unsplash.com/photo-1559561853-08451507cbe7?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'p8', name: 'Pavo magro', category: 'Proteínas', calories: 189, protein: 29, carbs: 0, fat: 7, imageUrl: 'https://plus.unsplash.com/premium_photo-1664300900130-9b4ef55e8104?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'p9', name: 'Lentejas (100g)', category: 'Proteínas', calories: 116, protein: 9, carbs: 20, fat: 0.4, imageUrl: 'https://images.unsplash.com/photo-1515543904379-3d757afe72e1?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'p10', name: 'Garbanzos', category: 'Proteínas', calories: 164, protein: 8.9, carbs: 27, fat: 2.6, imageUrl: 'https://images.unsplash.com/photo-1515543904379-3d757afe72e1?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'p11', name: 'Camarones', category: 'Proteínas', calories: 99, protein: 24, carbs: 0.2, fat: 0.3, imageUrl: 'https://images.unsplash.com/photo-1565680018434-b513d5e5fd47?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'p12', name: 'Filete de tilapia', category: 'Proteínas', calories: 96, protein: 20, carbs: 0, fat: 1.7, imageUrl: 'https://images.unsplash.com/photo-1510130113356-d94de141cff8?auto=format&fit=crop&w=200&q=80'),

  // --- GRANOS ---
  FoodItem(id: 'g1', name: 'Arroz blanco', category: 'Granos', calories: 130, protein: 2.7, carbs: 28, fat: 0.3, imageUrl: 'https://images.unsplash.com/photo-1536304929831-ee1ca9d44906?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'g2', name: 'Arroz integral', category: 'Granos', calories: 111, protein: 2.6, carbs: 23, fat: 0.9, imageUrl: 'https://images.unsplash.com/photo-1536304929831-ee1ca9d44906?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'g3', name: 'Avena (100g)', category: 'Granos', calories: 389, protein: 16.9, carbs: 66, fat: 6.9, imageUrl: 'https://images.unsplash.com/photo-1517673400267-0251440c45dc?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'g4', name: 'Quinoa', category: 'Granos', calories: 120, protein: 4.4, carbs: 21.3, fat: 1.9, imageUrl: 'https://images.unsplash.com/photo-1586201375761-83865001e8ac?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'g5', name: 'Pasta cocida', category: 'Granos', calories: 131, protein: 5, carbs: 25, fat: 1.1, imageUrl: 'https://images.unsplash.com/photo-1551183053-bf91a1d81141?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'g6', name: 'Pan integral', category: 'Granos', calories: 247, protein: 13, carbs: 41, fat: 3.4, imageUrl: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'g7', name: 'Pan blanco', category: 'Granos', calories: 265, protein: 9, carbs: 49, fat: 3.2, imageUrl: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'g8', name: 'Tortilla de maíz', category: 'Granos', calories: 218, protein: 6, carbs: 45, fat: 3, imageUrl: 'https://images.unsplash.com/photo-1551504734-5ee1c4a1479b?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'g9', name: 'Amaranto', category: 'Granos', calories: 371, protein: 14, carbs: 65, fat: 7, imageUrl: 'https://images.unsplash.com/photo-1586201375761-83865001e8ac?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'g10', name: 'Cereal de maíz', category: 'Granos', calories: 357, protein: 8, carbs: 85, fat: 0.4, imageUrl: 'https://images.unsplash.com/photo-1504544750208-dc0358e63f7f?auto=format&fit=crop&w=200&q=80'),

  // --- LÁCTEOS ---
  FoodItem(id: 'l1', name: 'Leche entera', category: 'Lácteos', calories: 61, protein: 3.2, carbs: 4.8, fat: 3.3, imageUrl: 'https://images.unsplash.com/photo-1550583724-b2692b85b150?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'l2', name: 'Leche descremada', category: 'Lácteos', calories: 34, protein: 3.4, carbs: 5, fat: 0.1, imageUrl: 'https://images.unsplash.com/photo-1550583724-b2692b85b150?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'l3', name: 'Yogurt griego', category: 'Lácteos', calories: 59, protein: 10, carbs: 3.6, fat: 0.4, imageUrl: 'https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'l4', name: 'Queso panela', category: 'Lácteos', calories: 293, protein: 18, carbs: 3, fat: 23, imageUrl: 'https://images.unsplash.com/photo-1486297678162-eb2a19b0a32d?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'l5', name: 'Queso oaxaca', category: 'Lácteos', calories: 356, protein: 22, carbs: 2, fat: 28, imageUrl: 'https://images.unsplash.com/photo-1486297678162-eb2a19b0a32d?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'l6', name: 'Requesón', category: 'Lácteos', calories: 98, protein: 11, carbs: 3.4, fat: 4.3, imageUrl: 'https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'l7', name: 'Mantequilla', category: 'Lácteos', calories: 717, protein: 0.9, carbs: 0.1, fat: 81, imageUrl: 'https://images.unsplash.com/photo-1589134739556-94e803e05a2e?auto=format&fit=crop&w=200&q=80'),

  // --- SNACKS ---
  FoodItem(id: 's1', name: 'Almendras', category: 'Snacks', calories: 579, protein: 21, carbs: 22, fat: 50, imageUrl: 'https://images.unsplash.com/photo-1508061253366-f7da158b6d46?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 's2', name: 'Nueces', category: 'Snacks', calories: 654, protein: 15, carbs: 14, fat: 65, imageUrl: 'https://images.unsplash.com/photo-1554522432-6bf79b4a44d0?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 's3', name: 'Barra de proteína', category: 'Snacks', calories: 200, protein: 20, carbs: 22, fat: 6, imageUrl: 'https://images.unsplash.com/photo-1622484211148-51f67b140ddf?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 's4', name: 'Chocolate oscuro 85%', category: 'Snacks', calories: 598, protein: 7.8, carbs: 46, fat: 43, imageUrl: 'https://images.unsplash.com/photo-1548840428-f6ed1c03aacc?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 's5', name: 'Cacahuates', category: 'Snacks', calories: 567, protein: 26, carbs: 16, fat: 49, imageUrl: 'https://images.unsplash.com/photo-1582283526955-44280b15b50d?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 's6', name: 'Palomitas naturales', category: 'Snacks', calories: 387, protein: 13, carbs: 78, fat: 4.5, imageUrl: 'https://images.unsplash.com/photo-1578849278619-e73505e9610f?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 's7', name: 'Gelatina sin azúcar', category: 'Snacks', calories: 10, protein: 1.2, carbs: 0, fat: 0, imageUrl: 'https://images.unsplash.com/photo-1551024506-0baa27542d31?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 's8', name: 'Galletas María', category: 'Snacks', calories: 436, protein: 7.5, carbs: 75, fat: 11, imageUrl: 'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?auto=format&fit=crop&w=200&q=80'),

  // --- BEBIDAS ---
  FoodItem(id: 'b1', name: 'Agua natural', category: 'Bebidas', calories: 0, protein: 0, carbs: 0, fat: 0, imageUrl: 'https://images.unsplash.com/photo-1548839140-29a749e1abc4?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'b2', name: 'Café negro', category: 'Bebidas', calories: 2, protein: 0.1, carbs: 0, fat: 0, imageUrl: 'https://images.unsplash.com/photo-1497935586351-b67a49e012bf?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'b3', name: 'Té verde', category: 'Bebidas', calories: 0, protein: 0, carbs: 0, fat: 0, imageUrl: 'https://images.unsplash.com/photo-1564890369478-c89ca6d9cde9?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'b4', name: 'Jugo de naranja', category: 'Bebidas', calories: 45, protein: 0.7, carbs: 10, fat: 0.2, imageUrl: 'https://images.unsplash.com/photo-1621506289937-a8e4df240d0b?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'b5', name: 'Batido de proteína', category: 'Bebidas', calories: 120, protein: 24, carbs: 3, fat: 1, imageUrl: 'https://images.unsplash.com/photo-1550461716-ba4681283eac?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'b6', name: 'Refresco sin azúcar', category: 'Bebidas', calories: 1, protein: 0, carbs: 0, fat: 0, imageUrl: 'https://images.unsplash.com/photo-1622483767028-3f66f32aef97?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'b7', name: 'Agua de coco', category: 'Bebidas', calories: 19, protein: 0.7, carbs: 3.7, fat: 0.2, imageUrl: 'https://images.unsplash.com/photo-1523362628745-0c100150b504?auto=format&fit=crop&w=200&q=80'),
  FoodItem(id: 'b8', name: 'Bebida deportiva', category: 'Bebidas', calories: 24, protein: 0, carbs: 6, fat: 0, imageUrl: 'https://images.unsplash.com/photo-1546416198-d76263ebf902?auto=format&fit=crop&w=200&q=80'),
];

// ==========================================
// 2. STATE PROVIDERS FOR SEARCH & LIST
// ==========================================

// This exposes the full local database, filtered by standard query parameters
final foodListProvider = Provider.family<List<FoodItem>, String>((ref, query) {
  if (query.isEmpty) return localFoodDatabase;
  final q = query.toLowerCase();
  return localFoodDatabase.where((item) => 
    item.name.toLowerCase().contains(q) || item.category.toLowerCase().contains(q)
  ).toList();
});

// A simple provider for the selected category filter
final selectedCategoryProvider = StateProvider<String>((ref) => 'Todos');

// Returns the filtered list based on the search query AND the selected category
final filteredFoodListProvider = Provider.family<List<FoodItem>, String>((ref, query) {
  final list = ref.watch(foodListProvider(query));
  final category = ref.watch(selectedCategoryProvider);
  if (category == 'Todos') return list;
  return list.where((f) => f.category == category).toList();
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
}

// ==========================================
// 4. DAILY MEALS PROVIDER (LOG ITEMS)
//    SINGLE SOURCE OF TRUTH
// ==========================================
class DailyMealsNotifier extends StateNotifier<List<ConsumedFood>> {
  DailyMealsNotifier() : super([]);

  void addFoodWithQuantity(FoodItem food, double quantityGrams) {
    final entry = ConsumedFood(
      entryId: '${food.id}_${DateTime.now().millisecondsSinceEpoch}',
      food: food,
      quantityGrams: quantityGrams,
      timestamp: DateTime.now(),
    );
    state = [...state, entry];
  }

  void addFood(FoodItem food) {
    // Default to serving size (100g) for quick add
    addFoodWithQuantity(food, food.servingSize);
  }

  void removeFood(ConsumedFood entry) {
    state = state.where((item) => item.entryId != entry.entryId).toList();
  }

  void removeById(String entryId) {
    state = state.where((item) => item.entryId != entryId).toList();
  }
}

final dailyMealsProvider = StateNotifierProvider<DailyMealsNotifier, List<ConsumedFood>>((ref) {
  return DailyMealsNotifier();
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

  ComputedTotals(this.currentCalories, this.currentProtein, this.currentCarbs, this.currentFat, this.mealCount);
}

final computedProvider = Provider<ComputedTotals>((ref) {
  final meals = ref.watch(dailyMealsProvider);
  int cals = 0;
  double p = 0, c = 0, f = 0;
  for (var entry in meals) {
    cals += entry.scaledCalories;
    p += entry.scaledProtein;
    c += entry.scaledCarbs;
    f += entry.scaledFat;
  }
  return ComputedTotals(cals, p, c, f, meals.length);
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
// 7. STREAK PROVIDER
// ==========================================
class StreakNotifier extends StateNotifier<int> {
  StreakNotifier() : super(1); // At least 1 if user is opening the app today

  void increment() {
    state = state + 1;
  }

  void reset() {
    state = 1;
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
