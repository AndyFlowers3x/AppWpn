import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutri_app/features/food_search/presentation/providers/food_search_provider.dart';
import 'package:nutri_app/features/meals/presentation/providers/meals_provider.dart';
import 'package:nutri_app/shared/models/food_item.dart';
import 'package:nutri_app/shared/widgets/animations/fade_in_widget.dart';
import 'package:nutri_app/features/settings/presentation/providers/settings_provider.dart';
import 'package:nutri_app/features/settings/domain/models/settings_model.dart';

class FoodSearchScreen extends ConsumerStatefulWidget {
  const FoodSearchScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends ConsumerState<FoodSearchScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Categorías con traducción dinámica
  Map<String, String> _getCategories(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.en:
        return {
          'Todos': 'All',
          'Frutas': 'Fruits',
          'Verduras': 'Vegetables',
          'Proteínas': 'Proteins',
          'Carbohidratos': 'Carbs',
          'Lácteos': 'Dairy',
          'Snacks': 'Snacks',
          'Bebidas': 'Drinks',
        };
      case AppLanguage.fr:
        return {
          'Todos': 'Tous',
          'Frutas': 'Fruits',
          'Verduras': 'Légumes',
          'Proteínas': 'Protéines',
          'Carbohidratos': 'Glucides',
          'Lácteos': 'Produits laitiers',
          'Snacks': 'Snacks',
          'Bebidas': 'Boissons',
        };
      case AppLanguage.it:
        return {
          'Todos': 'Tutti',
          'Frutas': 'Frutta',
          'Verduras': 'Verdure',
          'Proteínas': 'Proteine',
          'Carbohidratos': 'Carboidrati',
          'Lácteos': 'Latticini',
          'Snacks': 'Snack',
          'Bebidas': 'Bevande',
        };
      default: // en
        return {
          'Todos': 'All',
          'Frutas': 'Fruits',
          'Verduras': 'Vegetables',
          'Proteínas': 'Proteins',
          'Carbohidratos': 'Carbs',
          'Lácteos': 'Dairy',
          'Snacks': 'Snacks',
          'Bebidas': 'Drinks',
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(foodSearchProvider);
    final notifier = ref.read(foodSearchProvider.notifier);
    final theme = Theme.of(context);
    final lang = ref.watch(settingsProvider).language;
    final catMap = _getCategories(lang);
    final categories = catMap.keys.toList(); // Keys son siempre en español (para normalización)

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(_getTitle(lang), style: theme.textTheme.titleLarge),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // BUSCADOR
          FadeInWidget(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: _getSearchHint(lang),
                  prefixIcon:
                      const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            notifier.updateQuery('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: theme.colorScheme.surface,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: notifier.updateQuery,
              ),
            ),
          ),

          // FILTROS DE CATEGORÍA
          FadeInWidget(
            delay: const Duration(milliseconds: 100),
            child: SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final catKey = categories[index];
                  final catLabel = catMap[catKey]!;
                  final isSelected = state.selectedCategory == catKey;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      label: Text(
                        catLabel,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      selected: isSelected,
                      onSelected: (_) => notifier.updateCategory(catKey),
                      selectedColor: theme.colorScheme.primary,
                      checkmarkColor: Colors.white,
                      backgroundColor: theme.colorScheme.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isSelected
                              ? Colors.transparent
                              : Colors.grey.withOpacity(0.15),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 8),

          // RESULTADOS
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.results.isEmpty
                    ? FadeInWidget(
                        delay: const Duration(milliseconds: 200),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.search_off_rounded,
                                  size: 64,
                                  color: theme.colorScheme.onSurface
                                      .withOpacity(0.3)),
                              const SizedBox(height: 16),
                              Text(
                                _getNoResults(lang),
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withOpacity(0.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        itemCount: state.results.length,
                        itemBuilder: (context, index) {
                          final food = state.results[index];
                          return FadeInWidget(
                            delay: Duration(
                                milliseconds:
                                    100 + (index * 30).clamp(0, 400)),
                            child: _buildFoodCard(context, food, lang, theme),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodCard(BuildContext context, FoodItem food, AppLanguage lang,
      ThemeData theme) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: food.imageUrl.isNotEmpty
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    food.imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.fastfood_rounded,
                      color: theme.colorScheme.primary,
                      size: 24,
                    ),
                  ),
                )
              : Icon(Icons.fastfood_rounded,
                  color: theme.colorScheme.primary, size: 24),
        ),
        title: Text(
          food.name,
          style: theme.textTheme.bodyLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(
              '${_getCategoryLabel(food.category, lang)} · ${food.calories} kcal',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.primary),
            ),
            Text(
              'P: ${food.protein.toStringAsFixed(1)}g  C: ${food.carbs.toStringAsFixed(1)}g  G: ${food.fat.toStringAsFixed(1)}g',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.add_circle_rounded,
              color: Color(0xFF30D158), size: 28),
          onPressed: () {
            ref.read(dailyMealsProvider.notifier).addFood(food);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${food.name} ${_getAdded(lang)}'),
                duration: const Duration(seconds: 1),
                behavior: SnackBarBehavior.floating,
              ),
            );
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  // =========================================================
  // STRINGS I18N
  // =========================================================
  String _getTitle(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.en: return 'Search foods';
      case AppLanguage.fr: return 'Rechercher des Aliments';
      case AppLanguage.it: return 'Cerca Alimenti';
      default: return 'Search foods';
    }
  }

  String _getSearchHint(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.en: return 'E.g. Apple, chicken, and rice...';
      case AppLanguage.fr: return 'Ex. Pomme, Poulet, Riz...';
      case AppLanguage.it: return 'Es. Mela, Pollo, Riso...';
      default: return 'E.g. Apple, chicken, and rice...';
    }
  }

  String _getNoResults(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.en: return 'No results found';
      case AppLanguage.fr: return 'Aucun résultat trouvé';
      case AppLanguage.it: return 'Nessun risultato trovato';
      default: return 'No results found';
    }
  }

  String _getAdded(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.en: return 'added';
      case AppLanguage.fr: return 'ajouté';
      case AppLanguage.it: return 'aggiunto';
      default: return 'added';
    }
  }

  String _getCategoryLabel(String category, AppLanguage lang) {
    final map = _getCategories(lang);
    return map[category] ?? category;
  }
}
