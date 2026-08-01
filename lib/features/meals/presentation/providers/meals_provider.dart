import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutri_app/core/constants/app_strings.dart';
import '../../../../shared/models/food_item.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import 'package:nutri_app/core/utils/nutrition_logic.dart';
import 'package:nutri_app/core/utils/food_translator.dart';
import 'package:nutri_app/features/settings/presentation/providers/settings_provider.dart';
import 'package:nutri_app/features/settings/domain/models/settings_model.dart';
import 'package:nutri_app/shared/services/nutrition/nutrition_providers.dart';
import 'package:nutri_app/shared/models/food_consumption.dart';
import 'package:nutri_app/shared/models/daily_nutrition_data.dart';
import 'package:nutri_app/features/hydration/presentation/providers/hydration_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nutri_app/features/meal_plan/presentation/providers/meal_plan_provider.dart';

// ==========================================
// 1. BASE DE DATOS LOCAL (80+ Alimentos)
// ==========================================
final localFoodDatabase = <FoodItem>[
  // --- FRUITS ---
  FoodItem(
    id: 'f1',
    name: 'Apple',
    category: 'Fruits',
    calories: 52,
    protein: 0.3,
    carbs: 14,
    fat: 0.2,
    imageUrl: 'https://img.icons8.com/color/96/apple.png',
  ),
  FoodItem(
    id: 'f2',
    name: 'Banana',
    category: 'Fruits',
    calories: 89,
    protein: 1.1,
    carbs: 23,
    fat: 0.3,
    imageUrl: 'https://img.icons8.com/color/96/banana.png',
  ),
  FoodItem(
    id: 'f3',
    name: 'Strawberry',
    category: 'Fruits',
    calories: 32,
    protein: 0.7,
    carbs: 7.7,
    fat: 0.3,
    imageUrl: 'https://img.icons8.com/color/96/strawberry.png',
  ),
  FoodItem(
    id: 'f4',
    name: 'Blueberries',
    category: 'Fruits',
    calories: 57,
    protein: 0.7,
    carbs: 14.5,
    fat: 0.3,
    imageUrl:
        'https://img.icons8.com/?size=100&id=gliul3LO5hl8&format=png&color=000000',
  ),
  FoodItem(
    id: 'f5',
    name: 'Mango',
    category: 'Fruits',
    calories: 60,
    protein: 0.8,
    carbs: 15,
    fat: 0.4,
    imageUrl: 'https://img.icons8.com/color/96/mango.png',
  ),
  FoodItem(
    id: 'f6',
    name: 'Pineapple',
    category: 'Fruits',
    calories: 50,
    protein: 0.5,
    carbs: 13,
    fat: 0.1,
    imageUrl: 'https://img.icons8.com/color/96/pineapple.png',
  ),
  FoodItem(
    id: 'f7',
    name: 'Grapes',
    category: 'Fruits',
    calories: 69,
    protein: 0.7,
    carbs: 18,
    fat: 0.2,
    imageUrl: 'https://img.icons8.com/color/96/grapes.png',
  ),
  FoodItem(
    id: 'f8',
    name: 'Orange',
    category: 'Fruits',
    calories: 47,
    protein: 0.9,
    carbs: 12,
    fat: 0.1,
    imageUrl: 'https://img.icons8.com/color/96/orange.png',
  ),
  FoodItem(
    id: 'f9',
    name: 'Kiwi',
    category: 'Fruits',
    calories: 61,
    protein: 1.1,
    carbs: 15,
    fat: 0.5,
    imageUrl: 'https://img.icons8.com/color/96/kiwi.png',
  ),
  FoodItem(
    id: 'f10',
    name: 'Pear',
    category: 'Fruits',
    calories: 57,
    protein: 0.4,
    carbs: 15,
    fat: 0.1,
    imageUrl: 'https://img.icons8.com/color/96/pear.png',
  ),
  FoodItem(
    id: 'f11',
    name: 'Watermelon',
    category: 'Fruits',
    calories: 30,
    protein: 0.6,
    carbs: 8,
    fat: 0.2,
    imageUrl: 'https://img.icons8.com/color/96/watermelon.png',
  ),
  FoodItem(
    id: 'f12',
    name: 'Melon',
    category: 'Fruits',
    calories: 34,
    protein: 0.8,
    carbs: 8.2,
    fat: 0.2,
    imageUrl: 'https://img.icons8.com/color/96/melon.png',
  ),

  // --- VEGETABLES ---
  FoodItem(
    id: 'v1',
    name: 'Broccoli',
    category: 'Vegetables',
    calories: 34,
    protein: 2.8,
    carbs: 6.6,
    fat: 0.4,
    imageUrl: 'https://img.icons8.com/color/96/broccoli.png',
  ),
  FoodItem(
    id: 'v2',
    name: 'Spinach',
    category: 'Vegetables',
    calories: 23,
    protein: 2.9,
    carbs: 3.6,
    fat: 0.4,
    imageUrl: 'https://img.icons8.com/color/96/spinach.png',
  ),
  FoodItem(
    id: 'v3',
    name: 'Carrot',
    category: 'Vegetables',
    calories: 41,
    protein: 0.9,
    carbs: 10,
    fat: 0.2,
    imageUrl: 'https://img.icons8.com/color/96/carrot.png',
  ),
  FoodItem(
    id: 'v4',
    name: 'Lettuce',
    category: 'Vegetables',
    calories: 15,
    protein: 1.4,
    carbs: 2.9,
    fat: 0.2,
    imageUrl: 'https://img.icons8.com/color/96/lettuce.png',
  ),
  FoodItem(
    id: 'v5',
    name: 'Cucumber',
    category: 'Vegetables',
    calories: 15,
    protein: 0.7,
    carbs: 3.6,
    fat: 0.1,
    imageUrl: 'https://img.icons8.com/color/96/cucumber.png',
  ),
  FoodItem(
    id: 'v6',
    name: 'Zucchini',
    category: 'Vegetables',
    calories: 17,
    protein: 1.2,
    carbs: 3.1,
    fat: 0.3,
    imageUrl: 'https://img.icons8.com/color/96/zucchini.png',
  ),
  FoodItem(
    id: 'v7',
    name: 'Tomato',
    category: 'Vegetables',
    calories: 18,
    protein: 0.9,
    carbs: 3.9,
    fat: 0.2,
    imageUrl: 'https://img.icons8.com/color/96/tomato.png',
  ),
  FoodItem(
    id: 'v8',
    name: 'Onion',
    category: 'Vegetables',
    calories: 40,
    protein: 1.1,
    carbs: 9,
    fat: 0.1,
    imageUrl: 'https://img.icons8.com/color/96/onion.png',
  ),
  FoodItem(
    id: 'v9',
    name: 'Red Bell Pepper',
    category: 'Vegetables',
    calories: 31,
    protein: 1,
    carbs: 6,
    fat: 0.3,
    imageUrl: 'https://img.icons8.com/color/96/paprika.png',
  ),
  FoodItem(
    id: 'v10',
    name: 'Avocado',
    category: 'Vegetables',
    calories: 160,
    protein: 2,
    carbs: 8.5,
    fat: 14.7,
    imageUrl: 'https://img.icons8.com/color/96/avocado.png',
  ),
  FoodItem(
    id: 'v11',
    name: 'Mushroom',
    category: 'Vegetables',
    calories: 22,
    protein: 3.1,
    carbs: 3.3,
    fat: 0.3,
    imageUrl: 'https://img.icons8.com/color/96/mushroom.png',
  ),
  FoodItem(
    id: 'v12',
    name: 'Cauliflower',
    category: 'Vegetables',
    calories: 25,
    protein: 1.9,
    carbs: 5,
    fat: 0.3,
    imageUrl: 'https://img.icons8.com/color/96/cauliflower.png',
  ),

  // --- PROTEINS ---
  FoodItem(
    id: 'p1',
    name: 'Chicken Breast',
    category: 'Proteins',
    calories: 165,
    protein: 31,
    carbs: 0,
    fat: 3.6,
    imageUrl: 'https://cdn-icons-png.flaticon.com/512/5572/5572048.png',
  ),
  FoodItem(
    id: 'p2',
    name: 'Lean Beef',
    category: 'Proteins',
    calories: 250,
    protein: 26,
    carbs: 0,
    fat: 15,
    imageUrl: 'https://img.icons8.com/color/96/steak.png',
  ),
  FoodItem(
    id: 'p3',
    name: 'Canned Tuna',
    category: 'Proteins',
    calories: 116,
    protein: 25,
    carbs: 0,
    fat: 1,
    imageUrl:
        'https://img.icons8.com/?size=100&id=97327&format=png&color=000000',
  ),
  FoodItem(
    id: 'p4',
    name: 'Egg (1 pc)',
    category: 'Proteins',
    calories: 78,
    protein: 6,
    carbs: 0.6,
    fat: 5,
    imageUrl: 'https://img.icons8.com/color/96/egg.png',
  ),
  FoodItem(
    id: 'p5',
    name: 'Egg White',
    category: 'Proteins',
    calories: 17,
    protein: 3.6,
    carbs: 0.2,
    fat: 0.1,
    imageUrl: 'https://img.icons8.com/color/96/egg.png',
  ),
  FoodItem(
    id: 'p6',
    name: 'Salmon',
    category: 'Proteins',
    calories: 208,
    protein: 20,
    carbs: 0,
    fat: 13,
    imageUrl:
        'https://img.icons8.com/?size=100&id=GDLu68hanYhl&format=png&color=000000',
  ),
  FoodItem(
    id: 'p7',
    name: 'Tofu',
    category: 'Proteins',
    calories: 144,
    protein: 16,
    carbs: 2.8,
    fat: 8.7,
    imageUrl:
        'https://img.icons8.com/?size=100&id=5INcNoMBcs01&format=png&color=000000',
  ),
  FoodItem(
    id: 'p8',
    name: 'Lean Turkey',
    category: 'Proteins',
    calories: 189,
    protein: 29,
    carbs: 0,
    fat: 7,
    imageUrl:
        'https://img.icons8.com/?size=100&id=ofHLeqQX1OCd&format=png&color=000000',
  ),
  FoodItem(
    id: 'p9',
    name: 'Lentils (100g)',
    category: 'Proteins',
    calories: 116,
    protein: 9,
    carbs: 20,
    fat: 0.4,
    imageUrl:
        'https://img.icons8.com/?size=100&id=cjMPIjXadTph&format=png&color=000000',
  ),
  FoodItem(
    id: 'p10',
    name: 'Chickpeas',
    category: 'Proteins',
    calories: 164,
    protein: 8.9,
    carbs: 27,
    fat: 2.6,
    imageUrl: 'https://img.icons8.com/color/96/chickpeas.png',
  ),
  FoodItem(
    id: 'p11',
    name: 'Shrimp',
    category: 'Proteins',
    calories: 99,
    protein: 24,
    carbs: 0.2,
    fat: 0.3,
    imageUrl: 'https://img.icons8.com/color/96/prawn.png',
  ),
  FoodItem(
    id: 'p12',
    name: 'Tilapia Fillet',
    category: 'Proteins',
    calories: 96,
    protein: 20,
    carbs: 0,
    fat: 1.7,
    imageUrl:
        'https://img.icons8.com/?size=100&id=j5U6Y8S7pizB&format=png&color=000000',
  ),

  // --- GRAINS ---
  FoodItem(
    id: 'g1',
    name: 'White Rice',
    category: 'Grains',
    calories: 130,
    protein: 2.7,
    carbs: 28,
    fat: 0.3,
    imageUrl: 'https://img.icons8.com/color/96/rice-bowl.png',
  ),
  FoodItem(
    id: 'g2',
    name: 'Brown Rice',
    category: 'Grains',
    calories: 111,
    protein: 2.6,
    carbs: 23,
    fat: 0.9,
    imageUrl: 'https://img.icons8.com/color/96/rice-bowl.png',
  ),
  FoodItem(
    id: 'g3',
    name: 'Oats (100g)',
    category: 'Grains',
    calories: 389,
    protein: 16.9,
    carbs: 66,
    fat: 6.9,
    imageUrl:
        'https://img.icons8.com/?size=100&id=8byShMEGgjzZ&format=png&color=000000',
  ),
  FoodItem(
    id: 'g4',
    name: 'Quinoa',
    category: 'Grains',
    calories: 120,
    protein: 4.4,
    carbs: 21.3,
    fat: 1.9,
    imageUrl:
        'https://img.icons8.com/?size=100&id=Fo8CKUpKZqn0&format=png&color=000000',
  ),
  FoodItem(
    id: 'g5',
    name: 'Cooked Pasta',
    category: 'Grains',
    calories: 131,
    protein: 5,
    carbs: 25,
    fat: 1.1,
    imageUrl: 'https://img.icons8.com/color/96/spaghetti.png',
  ),
  FoodItem(
    id: 'g6',
    name: 'Whole Wheat Bread',
    category: 'Grains',
    calories: 247,
    protein: 13,
    carbs: 41,
    fat: 3.4,
    imageUrl: 'https://img.icons8.com/color/96/bread.png',
  ),
  FoodItem(
    id: 'g7',
    name: 'White Bread',
    category: 'Grains',
    calories: 265,
    protein: 9,
    carbs: 49,
    fat: 3.2,
    imageUrl: 'https://img.icons8.com/color/96/bread.png',
  ),
  FoodItem(
    id: 'g8',
    name: 'Corn Tortilla',
    category: 'Grains',
    calories: 218,
    protein: 6,
    carbs: 45,
    fat: 3,
    imageUrl:
        'https://img.icons8.com/?size=100&id=9kpgCk80KDsl&format=png&color=000000',
  ),
  FoodItem(
    id: 'g9',
    name: 'Amaranth',
    category: 'Grains',
    calories: 371,
    protein: 14,
    carbs: 65,
    fat: 7,
    imageUrl:
        'https://img.icons8.com/?size=100&id=BiPR2UOvKi5q&format=png&color=000000',
  ),
  FoodItem(
    id: 'g10',
    name: 'Corn Cereal',
    category: 'Grains',
    calories: 357,
    protein: 8,
    carbs: 85,
    fat: 0.4,
    imageUrl: 'https://img.icons8.com/color/96/cereal.png',
  ),

  // --- DAIRY ---
  FoodItem(
    id: 'l1',
    name: 'Whole Milk',
    category: 'Dairy',
    calories: 61,
    protein: 3.2,
    carbs: 4.8,
    fat: 3.3,
    imageUrl: 'https://img.icons8.com/color/96/milk-bottle.png',
  ),
  FoodItem(
    id: 'l2',
    name: 'Skim Milk',
    category: 'Dairy',
    calories: 34,
    protein: 3.4,
    carbs: 5,
    fat: 0.1,
    imageUrl: 'https://img.icons8.com/color/96/milk-bottle.png',
  ),
  FoodItem(
    id: 'l3',
    name: 'Greek Yogurt',
    category: 'Dairy',
    calories: 59,
    protein: 10,
    carbs: 3.6,
    fat: 0.4,
    imageUrl: 'https://img.icons8.com/color/96/yogurt.png',
  ),
  FoodItem(
    id: 'l4',
    name: 'Panela Cheese',
    category: 'Dairy',
    calories: 293,
    protein: 18,
    carbs: 3,
    fat: 23,
    imageUrl:
        'https://img.icons8.com/?size=100&id=12888&format=png&color=000000',
  ),
  FoodItem(
    id: 'l5',
    name: 'Oaxaca Cheese',
    category: 'Dairy',
    calories: 356,
    protein: 22,
    carbs: 2,
    fat: 28,
    imageUrl:
        'https://img.icons8.com/?size=100&id=12888&format=png&color=000000',
  ),
  FoodItem(
    id: 'l6',
    name: 'Ricotta Cheese',
    category: 'Dairy',
    calories: 98,
    protein: 11,
    carbs: 3.4,
    fat: 4.3,
    imageUrl:
        'https://img.icons8.com/?size=100&id=8PzH81AMsdIS&format=png&color=000000',
  ),
  FoodItem(
    id: 'l7',
    name: 'Butter',
    category: 'Dairy',
    calories: 717,
    protein: 0.9,
    carbs: 0.1,
    fat: 81,
    imageUrl: 'https://img.icons8.com/color/96/butter.png',
  ),

  // --- SNACKS ---
  FoodItem(
    id: 's1',
    name: 'Almonds',
    category: 'Snacks',
    calories: 579,
    protein: 21,
    carbs: 22,
    fat: 50,
    imageUrl: 'https://img.icons8.com/color/96/almond.png',
  ),
  FoodItem(
    id: 's2',
    name: 'Walnuts',
    category: 'Snacks',
    calories: 654,
    protein: 15,
    carbs: 14,
    fat: 65,
    imageUrl:
        'https://img.icons8.com/?size=100&id=18055&format=png&color=000000',
  ),
  FoodItem(
    id: 's3',
    name: 'Protein Bar',
    category: 'Snacks',
    calories: 200,
    protein: 20,
    carbs: 22,
    fat: 6,
    imageUrl:
        'https://img.icons8.com/?size=100&id=EMTE3k2k4HXy&format=png&color=000000',
  ),
  FoodItem(
    id: 's4',
    name: 'Dark Chocolate 85%',
    category: 'Snacks',
    calories: 598,
    protein: 7.8,
    carbs: 46,
    fat: 43,
    imageUrl: 'https://img.icons8.com/color/96/chocolate-bar.png',
  ),
  FoodItem(
    id: 's5',
    name: 'Peanuts',
    category: 'Snacks',
    calories: 567,
    protein: 26,
    carbs: 16,
    fat: 49,
    imageUrl: 'https://img.icons8.com/color/96/peanuts.png',
  ),
  FoodItem(
    id: 's6',
    name: 'Natural Popcorn',
    category: 'Snacks',
    calories: 387,
    protein: 13,
    carbs: 78,
    fat: 4.5,
    imageUrl: 'https://img.icons8.com/color/96/popcorn.png',
  ),
  FoodItem(
    id: 's7',
    name: 'Sugar-Free Gelatin',
    category: 'Snacks',
    calories: 10,
    protein: 1.2,
    carbs: 0,
    fat: 0,
    imageUrl: 'https://img.icons8.com/color/96/jelly.png',
  ),
  FoodItem(
    id: 's8',
    name: 'Maria Cookies',
    category: 'Snacks',
    calories: 436,
    protein: 7.5,
    carbs: 75,
    fat: 11,
    imageUrl: 'https://img.icons8.com/color/96/cookies.png',
  ),

  // --- DRINKS ---
  FoodItem(
    id: 'b1',
    name: 'Natural Water',
    category: 'Drinks',
    calories: 0,
    protein: 0,
    carbs: 0,
    fat: 0,
    imageUrl: 'https://img.icons8.com/color/96/water-bottle.png',
  ),
  FoodItem(
    id: 'b2',
    name: 'Black Coffee',
    category: 'Drinks',
    calories: 2,
    protein: 0.1,
    carbs: 0,
    fat: 0,
    imageUrl: 'https://img.icons8.com/color/96/coffee-to-go.png',
  ),
  FoodItem(
    id: 'b3',
    name: 'Green Tea',
    category: 'Drinks',
    calories: 0,
    protein: 0,
    carbs: 0,
    fat: 0,
    imageUrl: 'https://img.icons8.com/color/96/tea-cup.png',
  ),
  FoodItem(
    id: 'b4',
    name: 'Orange Juice',
    category: 'Drinks',
    calories: 45,
    protein: 0.7,
    carbs: 10,
    fat: 0.2,
    imageUrl: 'https://img.icons8.com/color/96/orange-juice.png',
  ),
  FoodItem(
    id: 'b5',
    name: 'Protein Shake',
    category: 'Drinks',
    calories: 120,
    protein: 24,
    carbs: 3,
    fat: 1,
    imageUrl:
        'https://img.icons8.com/?size=100&id=HB7YagJ1EheS&format=png&color=000000',
  ),
  FoodItem(
    id: 'b6',
    name: 'Sugar-Free Soda',
    category: 'Drinks',
    calories: 1,
    protein: 0,
    carbs: 0,
    fat: 0,
    imageUrl: 'https://img.icons8.com/color/96/soda-can.png',
  ),
  FoodItem(
    id: 'b7',
    name: 'Coconut Water',
    category: 'Drinks',
    calories: 19,
    protein: 0.7,
    carbs: 3.7,
    fat: 0.2,
    imageUrl: 'https://img.icons8.com/color/96/coconut-cocktail.png',
  ),
  FoodItem(
    id: 'b8',
    name: 'Sports Drink',
    category: 'Drinks',
    calories: 24,
    protein: 0,
    carbs: 6,
    fat: 0,
    imageUrl:
        'https://img.icons8.com/?size=100&id=zTvB9iLgc4tN&format=png&color=000000',
  ),

  // --- PRODUCTS ---
  FoodItem(
    id: 'pr1',
    name: 'Marshmallow Hot Chocolate',
    category: 'Products',
    calories: 90,
    protein: 15.0,
    carbs: 6.0,
    fat: 1.0,
    servingSize: 1.0,
    imageUrl:
        'https://www.nutritionalresourcesinc.com/wp-content/uploads/2025/11/127-Marshmallow-Hot-Chocolate-box.jpg',
  ),
  FoodItem(
    id: 'pr2',
    name: 'Chicken Alfredo Pasta',
    category: 'Products',
    calories: 120,
    protein: 15.0,
    carbs: 12.0,
    fat: 2.0,
    servingSize: 1.0,
    imageUrl:
        'https://www.nutritionalresourcesinc.com/wp-content/uploads/2025/10/006-Chicken-Alfreda-Pasta-box.jpg',
  ),
  FoodItem(
    id: 'pr3',
    name: 'Hot Chocolate',
    category: 'Products',
    calories: 90,
    protein: 15.0,
    carbs: 5.0,
    fat: 1.0,
    servingSize: 1.0,
    imageUrl:
        'https://www.nutritionalresourcesinc.com/wp-content/uploads/2025/08/126-Hot-Chocolate-box.jpg',
  ),
  FoodItem(
    id: 'pr4',
    name: 'Strawberry Banana Smoothie',
    category: 'Products',
    calories: 100,
    protein: 15,
    carbs: 7,
    fat: 1,
    servingSize: 1,
    imageUrl:
        'https://www.nutritionalresourcesinc.com/wp-content/uploads/2025/11/003-Strawberry-Banana-Smoothie-box.jpg',
  ),
];

// ==========================================
// 2. STATE PROVIDERS FOR SEARCH & LIST
// ==========================================

// This exposes the full local database, filtered by standard query parameters
final foodListProvider = Provider.family<List<FoodItem>, String>((ref, query) {
  final lang = ref.watch(settingsProvider).language;
  // Rebuild on user change
  ref.watch(authProvider);

  if (query.isEmpty) return localFoodDatabase;

  final q = query.toLowerCase();

  return localFoodDatabase.where((item) {
    final translatedName = FoodTranslator.translate(
      item.name,
      lang,
    ).toLowerCase();
    final category = item.category.toLowerCase();

    return translatedName.contains(q) || category.contains(q);
  }).toList();
});

// A simple provider for the selected category filter
final selectedCategoryProvider = StateProvider<String>((ref) => 'Todos');

// Returns the filtered list based on the search query AND the selected category
final filteredFoodListProvider = Provider.family<List<FoodItem>, String>((
  ref,
  query,
) {
  final list = ref.watch(foodListProvider(query));
  final category = ref.watch(selectedCategoryProvider);
  final lang = ref.watch(settingsProvider).language;

  // 🔥 convertir categoría traducida → español base
  String normalizedCategory;

  switch (category) {
    case 'Fruits':
    case 'Frutas':
    case 'Frutta':
      normalizedCategory = 'Fruits';
      break;

    case 'Vegetables':
    case 'Verdure':
    case 'Verduras':
      normalizedCategory = 'Vegetables';
      break;

    case 'Proteins':
    case 'Proteína':
    case 'Proteine':
      normalizedCategory = 'Proteins';
      break;

    case 'Grains':
    case 'Granos':
    case 'Cereali':
      normalizedCategory = 'Grains';
      break;

    case 'Dairy':
    case 'Lácteos':
    case 'Latticini':
      normalizedCategory = 'Dairy';
      break;

    case 'Snacks':
      normalizedCategory = 'Snacks';
      break;

    case 'Drinks':
    case 'Bebidas':
    case 'Bevande':
      normalizedCategory = 'Drinks';
      break;

    case 'Products':
    case 'Productos':
    case 'Prodotti':
      normalizedCategory = 'Products';
      break;

    default:
      if (category == 'Todos' || category == 'All') {
        normalizedCategory = 'All';
      } else {
        normalizedCategory = category;
      }
  }

  if (normalizedCategory == 'All') return list;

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

  // Formula: valor_total = (valor_base / servingSize) * cantidad
  int get scaledCalories =>
      ((food.calories / food.servingSize) * quantityGrams).round();
  double get scaledProtein => (food.protein / food.servingSize) * quantityGrams;
  double get scaledCarbs => (food.carbs / food.servingSize) * quantityGrams;
  double get scaledFat => (food.fat / food.servingSize) * quantityGrams;

  double get quantityLb => quantityGrams / 453.592;
}

// ==========================================
// 4. DAILY MEALS PROVIDER (LOG ITEMS)
//    SINGLE SOURCE OF TRUTH
// ==========================================
class DailyMealsNotifier extends StateNotifier<List<ConsumedFood>> {
  final Ref ref;

  DailyMealsNotifier(this.ref) : super([]) {
    ref.listen<AsyncValue<DailyNutritionData>>(dailyNutritionProvider, (
      prev,
      next,
    ) {
      if (next is AsyncData<DailyNutritionData>) {
        state = next.value.foodConsumptions
            .map(
              (fc) => ConsumedFood(
                entryId: fc.id,
                food: fc.foodItem,
                quantityGrams: fc.quantity,
                timestamp: fc.consumedAt,
              ),
            )
            .toList();
      }
    }, fireImmediately: true);
  }

  void addFoodWithQuantity(FoodItem food, double quantityGrams) {
    final hour = DateTime.now().hour;
    MealType type = MealType.snack;
    if (hour >= 6 && hour < 11)
      type = MealType.breakfast;
    else if (hour >= 11 && hour < 16)
      type = MealType.lunch;
    else if (hour >= 18 && hour < 23)
      type = MealType.dinner;

    ref
        .read(dailyNutritionProvider.notifier)
        .addFoodConsumption(food, quantityGrams, 'g', type);
  }

  void addFood(FoodItem food) {
    addFoodWithQuantity(food, 100.0);
  }

  void removeFood(ConsumedFood entry) {
    ref
        .read(dailyNutritionProvider.notifier)
        .removeFoodConsumption(entry.entryId);
  }

  void removeById(String entryId) {
    ref.read(dailyNutritionProvider.notifier).removeFoodConsumption(entryId);
  }
}

final dailyMealsProvider =
    StateNotifierProvider<DailyMealsNotifier, List<ConsumedFood>>((ref) {
      // Watch auth to rebuild for different users
      ref.watch(authProvider);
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
  int mealCount = meals.length;

  // 1. Añadimos alimentos registrados y confirmados
  for (var entry in meals) {
    cals += entry.scaledCalories;
    p += entry.scaledProtein;
    c += entry.scaledCarbs;
    f += entry.scaledFat;
  }

  // 2. Sincronización en Tiempo Real: Solo contamos lo que el usuario realmente
  // ha consumido y registrado en dailyMealsProvider.
  // Eliminamos la lógica de sumar el plan futuro para que el progreso sea continuo y real.

  return ComputedTotals(
    cals,
    p,
    c,
    f,
    mealCount,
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

  DailyTargets(
    this.targetCalories,
    this.targetProtein,
    this.targetCarbs,
    this.targetFat,
  );
}

final dailyTargetsProvider = Provider<DailyTargets>((ref) {
  final user = ref.watch(authProvider).user;
  if (user == null) return DailyTargets(2000, 100, 200, 60); // Default fallback

  return DailyTargets(
    NutritionLogic.getDailyCalories(user),
    NutritionLogic.getProteinGrams(user),
    NutritionLogic.getCarbsGrams(user),
    NutritionLogic.getFatGrams(user),
  );
});

// ==========================================
// 7. STREAK PROVIDER (Persistent with date tracking)
// ==========================================
class StreakNotifier extends StateNotifier<int> {
  final Ref ref;

  String get _streakKey {
    final user = ref.read(authProvider).user;
    return 'streak_count_${user?.id ?? "default"}';
  }

  String get _lastDateKey {
    final user = ref.read(authProvider).user;
    return 'streak_last_date_${user?.id ?? "default"}';
  }

  StreakNotifier(this.ref) : super(1) {
    _loadFromStorage();
    ref.listen(authProvider, (prev, next) {
      if (prev?.user?.id != next.user?.id) {
        _loadFromStorage();
      }
    });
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
      if (!mounted) return;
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
      if (!mounted) return;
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
  // Watch auth to rebuild for different users
  ref.watch(authProvider);
  return StreakNotifier(ref);
});

// For backward compatibility
class MealsState {
  final bool isLoading = false;
  final List<dynamic> todayMeals = [];
}
