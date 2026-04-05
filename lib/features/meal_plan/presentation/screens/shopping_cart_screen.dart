import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutri_app/features/meal_plan/presentation/providers/cart_provider.dart';
import 'package:nutri_app/features/meal_plan/presentation/widgets/food_item_card.dart';
import 'package:nutri_app/features/meal_plan/presentation/widgets/cart_item_card.dart';
import 'package:nutri_app/shared/widgets/animations/fade_in_widget.dart';

class ShoppingCartScreen extends ConsumerStatefulWidget {
  const ShoppingCartScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ShoppingCartScreen> createState() => _ShoppingCartScreenState();
}

class _ShoppingCartScreenState extends ConsumerState<ShoppingCartScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartItems = ref.watch(cartProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Lista de Compras', style: theme.textTheme.titleLarge),
        centerTitle: true,
        actions: [
          if (cartItems.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent),
              onPressed: () => ref.read(cartProvider.notifier).clearCart(),
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            const Tab(text: 'Catálogo', icon: Icon(Icons.search_rounded, size: 20)),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Mi Carrito'),
                  if (cartItems.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(left: 6),
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                      child: Text('${cartItems.length}', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCatalogTab(),
          _buildCartTab(),
        ],
      ),
    );
  }

  Widget _buildCatalogTab() {
    final filteredFood = ref.watch(filteredFoodCatalogProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final categories = ['Todos', 'Proteínas', 'Verduras', 'Frutas', 'Granos', 'Lácteos', 'Snacks', 'Bebidas', 'Grasas'];
    final theme = Theme.of(context);

    return Column(
      children: [
        // Search and Filter Section
        FadeInWidget(
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (val) => ref.read(searchQueryProvider.notifier).state = val,
                  decoration: InputDecoration(
                    hintText: 'Buscar alimento...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    filled: true,
                    fillColor: theme.colorScheme.surface,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      final isSel = cat == selectedCategory;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(cat, style: TextStyle(color: isSel ? Colors.white : theme.colorScheme.onBackground, fontWeight: FontWeight.w600, fontSize: 13)),
                          selected: isSel,
                          selectedColor: theme.colorScheme.primary,
                          checkmarkColor: Colors.white,
                          backgroundColor: theme.colorScheme.surface,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isSel ? Colors.transparent : Colors.grey.withOpacity(0.1))),
                          onSelected: (_) => ref.read(selectedCategoryProvider.notifier).state = cat,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        // List Section
        Expanded(
          child: filteredFood.isEmpty
              ? FadeInWidget(
                  delay: const Duration(milliseconds: 200),
                  child: Center(child: Text('No se encontraron alimentos', style: theme.textTheme.bodyMedium)),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(left: 16, right: 16, bottom: 24),
                  itemCount: filteredFood.length,
                  itemBuilder: (context, index) => FadeInWidget(
                    delay: Duration(milliseconds: 100 + (index * 50).clamp(0, 300)),
                    child: FoodItemCard(food: filteredFood[index]),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildCartTab() {
    final cartItems = ref.watch(cartProvider);
    final nutrition = ref.watch(cartNutritionProvider);
    final theme = Theme.of(context);

    if (cartItems.isEmpty) {
      return FadeInWidget(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_cart_outlined, size: 80, color: theme.colorScheme.onSurface.withOpacity(0.1)),
                const SizedBox(height: 16),
                Text('Tu lista está vacía', style: theme.textTheme.titleMedium),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => _tabController.animateTo(0),
                  child: const Text('Explorar Catálogo'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        // Macro Summary
        FadeInWidget(
          child: Card(
            margin: const EdgeInsets.all(16),
            color: theme.colorScheme.primary,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                   _buildMacroInfo('Proteína Acum.', '${nutrition['protein']?.round()} g'),
                  _buildMacroInfo('Calorías Totales', '${nutrition['calories']?.round()} kcal'),
                  Container(width: 1, height: 32, color: Colors.white24),
                 
                ],
              ),
            ),
          ),
        ),
        // Cart List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 24),
            itemCount: cartItems.length,
            itemBuilder: (context, index) => FadeInWidget(
              delay: Duration(milliseconds: 100 + (index * 50).clamp(0, 300)),
              child: CartItemCard(cartItem: cartItems[index]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMacroInfo(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
