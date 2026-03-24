import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/models/food_item.dart';
import '../../../meals/presentation/providers/meals_provider.dart';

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

class FoodSearchNotifier extends StateNotifier<FoodSearchState> {
  FoodSearchNotifier() : super(FoodSearchState()) {
    _search('');
  }

  void updateQuery(String newQuery) {
    _search(newQuery, category: state.selectedCategory);
  }

  void updateCategory(String category) {
    _search(state.query, category: category);
  }

  Future<void> _search(String query, {String category = 'Todos'}) async {
    state = state.copyWith(isLoading: true, query: query, selectedCategory: category);
    await Future.delayed(const Duration(milliseconds: 200));
    
    // Use the shared real food database
    var filtered = localFoodDatabase.toList();
    if (query.isNotEmpty) {
      filtered = filtered.where((f) => f.name.toLowerCase().contains(query.toLowerCase())).toList();
    }
    if (category != 'Todos') {
      filtered = filtered.where((f) => f.category == category).toList();
    }

    state = state.copyWith(isLoading: false, results: filtered);
  }
}

final foodSearchProvider = StateNotifierProvider<FoodSearchNotifier, FoodSearchState>((ref) {
  return FoodSearchNotifier();
});
