import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutri_app/features/food_search/presentation/providers/food_search_provider.dart';
import 'package:nutri_app/shared/widgets/animations/fade_in_widget.dart';

class FoodSearchScreen extends ConsumerWidget {
  const FoodSearchScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(foodSearchProvider);
    final notifier = ref.read(foodSearchProvider.notifier);
    final theme = Theme.of(context);
    
    final categories = ['Todos', 'Frutas', 'Verduras', 'Proteínas', 'Carbohidratos', 'Lácteos', 'Snacks'];

    return Scaffold(
      appBar: AppBar(
        title: Text('Buscar Alimentos', style: theme.textTheme.titleLarge),
        centerTitle: true,
      ),
      body: Column(
        children: [
          FadeInWidget(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Ej. Manzana, Pollo, Arroz...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  filled: true,
                  fillColor: theme.colorScheme.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: notifier.updateQuery,
              ),
            ),
          ),
          FadeInWidget(
            delay: const Duration(milliseconds: 100),
            child: SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final isSelected = state.selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      label: Text(cat, style: TextStyle(color: isSelected ? Colors.white : theme.colorScheme.onBackground, fontWeight: FontWeight.w600, fontSize: 13)),
                      selected: isSelected,
                      onSelected: (_) => notifier.updateCategory(cat),
                      selectedColor: theme.colorScheme.primary,
                      checkmarkColor: Colors.white,
                      backgroundColor: theme.colorScheme.surface,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isSelected ? Colors.transparent : Colors.grey.withOpacity(0.1))),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.results.isEmpty
                    ? FadeInWidget(
                        delay: const Duration(milliseconds: 200),
                        child: const Center(child: Text('No se encontraron resultados')),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        itemCount: state.results.length,
                        itemBuilder: (context, index) {
                          final food = state.results[index];
                          return FadeInWidget(
                            delay: Duration(milliseconds: 200 + (index * 50).clamp(0, 300)),
                            child: Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(Icons.fastfood_rounded, color: theme.colorScheme.primary, size: 20),
                                ),
                                title: Text(food.name, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                                subtitle: Text(
                                  '${food.calories.toInt()} kcal • ${food.protein.toInt()}g P • ${food.carbs.toInt()}g C',
                                  style: theme.textTheme.bodySmall,
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.add_circle_outline, color: Color(0xFF30D158), size: 24),
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('${food.name} agregado')),
                                    );
                                    Navigator.pop(context);
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
