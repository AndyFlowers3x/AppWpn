import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutri_app/core/constants/app_strings.dart';
import 'package:nutri_app/features/meal_plan/presentation/providers/cart_provider.dart';
import 'package:nutri_app/features/meal_plan/presentation/widgets/food_item_card.dart';
import 'package:nutri_app/features/meal_plan/presentation/widgets/cart_item_card.dart';
import 'package:nutri_app/features/settings/presentation/providers/settings_provider.dart';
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
    _tabController = TabController(length: 3, vsync: this);
  }

  List<int> _productQuantities = List.filled(5, 0);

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
    final lang = ref.watch(settingsProvider).language;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.cart.title(lang), style: theme.textTheme.titleLarge),
        centerTitle: true,
        actions: [
          if (cartItems.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined, color: Colors.blueAccent),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Modify weekly list?'),
                    content: const Text('The list is blocked until the end of the week. Are you sure you want to clear it?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          ref.read(cartProvider.notifier).clearCart();
                          Navigator.pop(ctx);
                        },
                        child: const Text('Modify', style: TextStyle(color: Colors.redAccent)),
                      ),
                    ],
                  )
                );
              },
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
           Tab(text: AppStrings.cart.catalog(lang), icon: Icon(Icons.search_rounded, size: 20)),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                 Text(AppStrings.cart.cart(lang)),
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
            const Tab(text: 'Products', icon: Icon(Icons.inventory_2_outlined, size: 20)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCatalogTab(lang),
          _buildCartTab(lang),
          _buildProductsTab(),
        ],
      ),
    );
  }

  Widget _buildCatalogTab(lang) {
    final filteredFood = ref.watch(filteredFoodCatalogProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final categories = [
  AppStrings.categories.all(lang),
  AppStrings.categories.proteins(lang),
  AppStrings.categories.vegetables(lang),
  AppStrings.categories.fruits(lang),
  AppStrings.categories.grains(lang),
  AppStrings.categories.dairy(lang),
  AppStrings.categories.snacks(lang),
  AppStrings.categories.drinks(lang),
  AppStrings.dash.fat(lang),
];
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
                    hintText: AppStrings.cart.search(lang),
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
                  child: Center(child: Text(AppStrings.cart.noResults(lang), style: theme.textTheme.bodyMedium)),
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

  Widget _buildCartTab(lang) {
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
                Text(AppStrings.cart.emptyCart(lang), style: theme.textTheme.titleMedium),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => _tabController.animateTo(0),
                  child: Text(AppStrings.cart.explore(lang)),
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
                  _buildMacroInfo(AppStrings.cart.protein(lang), '${nutrition['protein']?.round()} g'),
                  Container(width: 1, height: 32, color: Colors.white24),
                  _buildMacroInfo(AppStrings.dash.carbs(lang), '${nutrition['carbs']?.round()} g'),
                  Container(width: 1, height: 32, color: Colors.white24),
                  _buildMacroInfo(AppStrings.dash.fats(lang), '${nutrition['fats']?.round()} g'),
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

  Widget _buildProductsTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Product ${index + 1}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent),
                      onPressed: () {
                        if (_productQuantities[index] > 0) {
                          setState(() => _productQuantities[index]--);
                        }
                      },
                    ),
                    Text(
                      'Qty: ${_productQuantities[index]}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                      onPressed: () {
                        setState(() => _productQuantities[index]++);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
