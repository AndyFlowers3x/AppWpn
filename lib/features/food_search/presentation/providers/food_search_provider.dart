import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/models/food_item.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../meals/presentation/providers/meals_provider.dart';

// ============================================
// STATE
// ============================================
class FoodSearchState {
  final bool isLoading;
  final String query;
  final String selectedCategory;
  final List<FoodItem> results;

  FoodSearchState({
    this.isLoading = false,
    this.query = '',
    this.selectedCategory = 'Todos',
    this.results = const [],
  });

  FoodSearchState copyWith({
    bool? isLoading,
    String? query,
    String? selectedCategory,
    List<FoodItem>? results,
  }) {
    return FoodSearchState(
      isLoading: isLoading ?? this.isLoading,
      query: query ?? this.query,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      results: results ?? this.results,
    );
  }
}

// ============================================
// NOTIFIER
// ============================================
class FoodSearchNotifier extends StateNotifier<FoodSearchState> {
  final Ref ref;

  FoodSearchNotifier(this.ref) : super(FoodSearchState()) {
    _search(''); // Carga inicial: todos los alimentos
  }

  void updateQuery(String newQuery) {
    _search(newQuery, category: state.selectedCategory);
  }

  void updateCategory(String category) {
    state = state.copyWith(selectedCategory: category);
    _search(state.query, category: category);
  }

  Future<void> _search(String query, {String category = 'Todos'}) async {
    state = state.copyWith(isLoading: true, query: query, selectedCategory: category);

    // Pequeño delay para feedback visual
    await Future.delayed(const Duration(milliseconds: 150));

    // 1. Filtrar por restricciones dietéticas del usuario
    final dietaryPreferences = ref.read(authProvider).user?.dietaryPreferences ?? [];
    var filtered = _applyDietaryFilter(localFoodDatabase.toList(), dietaryPreferences);

    // 2. Filtrar por query de búsqueda
    if (query.isNotEmpty) {
      final q = query.toLowerCase().trim();
      filtered = filtered.where((f) => f.name.toLowerCase().contains(q)).toList();
    }

    // 3. Filtrar por categoría (con normalización ES → inglés de la UI)
    final normalizedCategory = _normalizeCategory(category);
    if (normalizedCategory != 'Todos') {
      filtered = filtered.where((f) => f.category == normalizedCategory).toList();
    }

    // 4. Si no hay resultados con restricciones estrictas, mostrar todos filtrados por query/cat
    // Esto evita listas vacías incorrectas
    if (filtered.isEmpty && (query.isNotEmpty || normalizedCategory != 'Todos')) {
      var fallback = localFoodDatabase.toList();
      if (query.isNotEmpty) {
        fallback = fallback.where((f) => f.name.toLowerCase().contains(query.toLowerCase())).toList();
      }
      if (normalizedCategory != 'Todos') {
        fallback = fallback.where((f) => f.category == normalizedCategory).toList();
      }
      state = state.copyWith(isLoading: false, results: fallback);
      return;
    }

    state = state.copyWith(isLoading: false, results: filtered);
  }

  /// Aplica el filtro dietético: excluye alimentos según preferencias
  List<FoodItem> _applyDietaryFilter(List<FoodItem> items, List<String> prefs) {
    if (prefs.isEmpty || prefs.contains('Sin restricciones')) return items;

    return items.where((food) {
      final cat = food.category;
      final name = food.name.toLowerCase();

      if (prefs.contains('Vegano')) {
        // Excluir todo origen animal
        if (cat == 'Proteins' &&
            (name.contains('pollo') ||
                name.contains('chicken') ||
                name.contains('beef') ||
                name.contains('res') ||
                name.contains('carne') ||
                name.contains('atún') ||
                name.contains('tuna') ||
                name.contains('salmón') ||
                name.contains('salmon') ||
                name.contains('tilapia') ||
                name.contains('camarón') ||
                name.contains('shrimp') ||
                name.contains('huevo') ||
                name.contains('egg') ||
                name.contains('pavo') ||
                name.contains('turkey'))) {
          return false;
        }
        if (cat == 'Dairy') return false;
        return true;
      }

      if (prefs.contains('Vegetariano')) {
        // Excluir carnes pero permitir lácteos, huevo
        if (cat == 'Proteins' &&
            (name.contains('pollo') ||
                name.contains('chicken') ||
                name.contains('beef') ||
                name.contains('res') ||
                name.contains('carne') ||
                name.contains('atún') ||
                name.contains('tuna') ||
                name.contains('salmón') ||
                name.contains('salmon') ||
                name.contains('tilapia') ||
                name.contains('camarón') ||
                name.contains('shrimp') ||
                name.contains('pavo') ||
                name.contains('turkey'))) {
          return false;
        }
        return true;
      }

      if (prefs.contains('Keto')) {
        // Excluir alimentos altos en carbohidratos (>25g por 100g)
        // Permitir siempre carnes, lácteos, verduras
        if (cat == 'Grains') return false;
        if (food.carbs > 25 && cat != 'Vegetables' && cat != 'Proteins') return false;
        return true;
      }

      if (prefs.contains('Alto en proteína')) {
        // Solo mostrar alimentos con más de 5g de proteína por 100g
        return food.protein >= 5;
      }

      if (prefs.contains('Sin gluten')) {
        // Excluir granos que tienen gluten
        if (cat == 'Grains' &&
            (name.contains('pan') ||
                name.contains('bread') ||
                name.contains('pasta') ||
                name.contains('cereal') ||
                name.contains('tortilla'))) {
          return false;
        }
        return true;
      }

      return true;
    }).toList();
  }

  String _normalizeCategory(String category) {
    switch (category) {
      case 'Todos':
      case 'All':
      case 'Tous':
      case 'Tutti':
        return 'Todos';
      case 'Frutas':
      case 'Fruits':
      case 'Frutta':
        return 'Fruits';
      case 'Verduras':
      case 'Vegetables':
      case 'Légumes':
      case 'Verdure':
        return 'Vegetables';
      case 'Proteínas':
      case 'Proteins':
      case 'Protéines':
      case 'Proteine':
        return 'Proteins';
      case 'Carbohidratos':
      case 'Carbs':
      case 'Glucides':
      case 'Carboidrati':
      case 'Granos':
      case 'Grains':
      case 'Céréales':
      case 'Cereali':
        return 'Grains';
      case 'Lácteos':
      case 'Dairy':
      case 'Produits laitiers':
      case 'Latticini':
        return 'Dairy';
      case 'Snacks':
      case 'Snack':
        return 'Snacks';
      case 'Bebidas':
      case 'Drinks':
      case 'Boissons':
      case 'Bevande':
        return 'Drinks';
      default:
        return category;
    }
  }
}

// ============================================
// PROVIDER
// ============================================
final foodSearchProvider =
    StateNotifierProvider<FoodSearchNotifier, FoodSearchState>((ref) {
  return FoodSearchNotifier(ref);
});
