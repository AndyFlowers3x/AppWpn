import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/meal_plan_models.dart';
import 'food_database_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

// StateNotifier para manejar los items en el carrito
class CartNotifier extends StateNotifier<List<CartItemModel>> {
  CartNotifier() : super([]);

  void addItem(FoodItemModel food, double quantity) {
    final index = state.indexWhere((item) => item.food.id == food.id);
    if (index >= 0) {
      final updatedCart = [...state];
      updatedCart[index] = CartItemModel(
        id: updatedCart[index].id,
        food: food,
        quantity: updatedCart[index].quantity + quantity,
      );
      state = updatedCart;
    } else {
      state = [
        ...state,
        CartItemModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          food: food,
          quantity: quantity,
        )
      ];
    }
  }

  void updateQuantity(String cartItemId, double newQuantity) {
    if (newQuantity <= 0) {
      removeItem(cartItemId);
      return;
    }
    state = [
      for (final item in state)
        if (item.id == cartItemId)
          CartItemModel(id: item.id, food: item.food, quantity: newQuantity)
        else
          item,
    ];
  }

  void removeItem(String cartItemId) {
    state = state.where((item) => item.id != cartItemId).toList();
  }

  void clearCart() {
    state = [];
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItemModel>>((ref) {
  // Reset cart when user changes
  ref.watch(authProvider.select((s) => s.user?.id));
  return CartNotifier();
});

// Proveedor de nutrición acumulada (Solo Protein y Calories)
final cartNutritionProvider = Provider<Map<String, double>>((ref) {
  final cartItems = ref.watch(cartProvider);
  double totalCalories = 0;
  double totalProtein = 0;
  double totalCarbs = 0;
  double totalFats = 0;
  
  for (final item in cartItems) {
    if (item.food.unit == 'unidad') {
      totalCalories += item.food.calories * item.quantity;
      totalProtein += item.food.protein * item.quantity;
      totalCarbs += item.food.carbs * item.quantity;
      totalFats += item.food.fats * item.quantity;
    } else {
      totalCalories += (item.food.calories * item.quantity * 4.53592);
      totalProtein += (item.food.protein * item.quantity * 4.53592);
      totalCarbs += (item.food.carbs * item.quantity * 4.53592);
      totalFats += (item.food.fats * item.quantity * 4.53592);
    }
  }
  
  return {
    'calories': totalCalories,
    'protein': totalProtein,
    'carbs': totalCarbs,
    'fats': totalFats,
  };
});

// Proveedores para búsqueda y filtrado
final searchQueryProvider = StateProvider<String>((ref) => '');
final selectedCategoryProvider = StateProvider<String>((ref) => 'Todos');

final filteredFoodCatalogProvider = Provider<List<FoodItemModel>>((ref) {
  final query = ref.watch(searchQueryProvider).toLowerCase();
  final category = ref.watch(selectedCategoryProvider);
  final allFood = ref.watch(foodDatabaseProvider);

  return allFood.where((food) {
    final matchesQuery = food.name.toLowerCase().contains(query);
    final matchesCategory = category == 'Todos' || food.category == category;
    return matchesQuery && matchesCategory;
  }).toList();
});
