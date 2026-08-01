import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutri_app/features/meals/presentation/providers/meals_provider.dart';
import 'package:nutri_app/shared/models/food_item.dart';
import 'package:nutri_app/shared/widgets/animations/fade_in_widget.dart';
import 'package:nutri_app/core/constants/app_strings.dart';
import 'package:nutri_app/features/settings/presentation/providers/settings_provider.dart';
import 'package:nutri_app/features/settings/domain/models/settings_model.dart';
import 'package:nutri_app/core/utils/food_translator.dart';

class MealsScreen extends ConsumerStatefulWidget {
  const MealsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends ConsumerState<MealsScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // 5 generic products
  final List<String> _productNames = [
    'Product 1', 'Product 2', 'Product 3', 'Product 4', 'Product 5'
  ];
  late List<int> _productQty;

  @override
  void initState() {
    super.initState();
    _productQty = List.filled(5, 0);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showQuantityDialog(BuildContext context, FoodItem food, AppLanguage lang) {
  final quantityController = TextEditingController(text: '0.2');
  final theme = Theme.of(context);
  double quantity = 0.2;

  showDialog(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setDialogState) {

          final grams = quantity * 453.59;
          final previewCal = ((food.calories / food.servingSize) * grams).round();
          final previewP = ((food.protein / food.servingSize) * grams);
          final previewC = ((food.carbs / food.servingSize) * grams);
          final previewF = ((food.fat / food.servingSize) * grams);

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    food.imageUrl,
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 40,
                      height: 40,
                      color: theme.colorScheme.surface,
                      child: const Icon(Icons.fastfood, size: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(FoodTranslator.translate(food.name, lang), style: theme.textTheme.titleMedium),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                /// 🔹 Vista previa (igual que antes pero traducido)
                Text(
                  AppStrings.meals.preview(lang, 100),
                  style: theme.textTheme.bodySmall,
                ),

                const SizedBox(height: 16),

                /// 🔹 Campo de cantidad (igual que tu original)
                TextField(
                  controller: quantityController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: AppStrings.meals.quantity(lang),
                    suffixText: food.servingSize == 1.0 ? 'serving' : 'lb',
                  ),
                  onChanged: (val) {
                    setDialogState(() {
                      quantity = double.tryParse(val) ?? 0.2;
                    });
                  },
                ),

                const SizedBox(height: 16),

                /// 🔹 Vista previa dinámica
                Text(
                  '${quantity.toStringAsFixed(2)} lb = ${(quantity * 453.59).round()} g',
                  style: theme.textTheme.bodySmall,
                ),

                const SizedBox(height: 8),

                /// 🔹 Stats (sin cambiar diseño)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _previewStat(AppStrings.dash.carbs(lang), '${previewC.toStringAsFixed(1)}g', Colors.green),
                    _previewStat(AppStrings.dash.protein(lang), '${previewP.toStringAsFixed(1)}g', Colors.blue),
                    _previewStat(AppStrings.dash.fat(lang), '${previewF.toStringAsFixed(1)}g', Colors.red),
                  ],
                ),
              ],
            ),
            actions: [

              /// 🔹 Cancelar
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(AppStrings.general.cancel(lang)),
              ),

              /// 🔹 Agregar
              ElevatedButton.icon(
                onPressed: () {
                  final gramsToAdd = quantity * 453.59;
                  ref.read(dailyMealsProvider.notifier).addFoodWithQuantity(food, gramsToAdd);
                  Navigator.pop(ctx);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                       AppStrings.meals.added(
  lang,
  FoodTranslator.translate(food.name, lang),
  gramsToAdd.round(),
)
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: Text(AppStrings.general.save(lang)),
              ),
            ],
          );
        },
      );
    },
  );
}

  Widget _previewStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color)),
        Text(label, style: TextStyle(fontSize: 10, color: color.withOpacity(0.7))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(settingsProvider).language;
    final computed = ref.watch(computedProvider);
    final targets = ref.watch(dailyTargetsProvider);
    final meals = ref.watch(dailyMealsProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final foodList = ref.watch(filteredFoodListProvider(_searchQuery));
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // --- APP BAR ---
            SliverAppBar(
              title: Text(AppStrings.meals.title(lang), style: theme.textTheme.titleLarge),
              floating: true,
              centerTitle: true,
            ),

            // --- SUMMARY SECTION ---
            SliverToBoxAdapter(
              child: FadeInWidget(
                child: _buildSummarySection(context, computed, targets,lang),
              ),
            ),

            // --- TODAY'S LOG SECTION ---
            SliverToBoxAdapter(
              child: FadeInWidget(
                delay: const Duration(milliseconds: 100),
                child: _buildTodaysLogSection(context, meals,lang),
              ),
            ),


            // --- SEARCH AND FILTER SECTION ---
            SliverToBoxAdapter(
              child: FadeInWidget(
                delay: const Duration(milliseconds: 200),
                child: _buildSearchAndFilter(context, selectedCategory,lang),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              sliver: foodList.isEmpty
                  ? SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(40.0),
                          child: Column(
                            children: [
                              Icon(Icons.search_off_rounded, size: 48, color: theme.colorScheme.onSurface.withOpacity(0.3)),
                              const SizedBox(height: 12),
                              Text(AppStrings.meals.notFound(lang), style: theme.textTheme.bodyMedium),
                            ],
                          ),
                        ),
                      ),
                    )
                  : SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final food = foodList[index];
                          return FadeInWidget(
                            delay: Duration(milliseconds: 100 + (index * 50).clamp(0, 300)),
                            child: _buildFoodItemCard(context, food, lang),
                          );
                        },
                        childCount: foodList.length,
                      ),
                    ),
            ),
            
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // WIDGETS DE UI
  // ==========================================

  Widget _buildSummarySection(BuildContext context, ComputedTotals computed, DailyTargets targets,lang) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.meals.summary(lang), style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface,
            )),
            const SizedBox(height: 16),
            Row(
              children: [
                // Calorías circulares
                SizedBox(
                  height: 80,
                  width: 80,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: (computed.currentCalories / targets.targetCalories).clamp(0.0, 1.0),
                        strokeWidth: 8,
                        backgroundColor: theme.colorScheme.surface,
                        valueColor: AlwaysStoppedAnimation(theme.colorScheme.primary),
                        strokeCap: StrokeCap.round,
                      ),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('${(computed.currentCarbs * 0.15).round()}', style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.onSurface,
                            )),
                            Text('Fiber', style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withOpacity(0.6),
                            )),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                // Macros lineales
                Expanded(
                  child: Column(
                    children: [
                      _buildMacroLinearBar(context, AppStrings.dash.protein(lang), computed.currentProtein, targets.targetProtein, Colors.blue),
                      const SizedBox(height: 8),
                      _buildMacroLinearBar(context, AppStrings.dash.carbs(lang), computed.currentCarbs, targets.targetCarbs, Colors.green),
                      const SizedBox(height: 8),
                      _buildMacroLinearBar(context, AppStrings.dash.fat(lang), computed.currentFat, targets.targetFat, Colors.orange),
                      const SizedBox(height: 8),
                      _buildHydrationBar(context, computed.currentHydrationMl, computed.targetHydrationMl, lang),
                    ],
                  ),
                )
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildHydrationBar(BuildContext context, double currentMl, double targetMl, AppLanguage lang) {
    final theme = Theme.of(context);
    final progress = targetMl > 0 ? (currentMl / targetMl).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppStrings.hydration.title(lang), style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            )),
            Text('${currentMl.round()}/${targetMl.round()} ml', style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            )),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: theme.colorScheme.surface,
            valueColor: const AlwaysStoppedAnimation(Colors.lightBlue),
            minHeight: 6,
          ),
        ),
      ],
    );
  }

  Widget _buildMacroLinearBar(BuildContext context, String label, double current, double target, Color color) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            )),
            Text('${current.round()}/${target.round()}g', style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            )),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (current / target).clamp(0.0, 1.0),
            backgroundColor: theme.colorScheme.surface,
            valueColor: AlwaysStoppedAnimation(color),
            minHeight: 6,
          ),
        ),
      ],
    );
  }


  Widget _buildTodaysLogSection(BuildContext context, List<ConsumedFood> meals,lang) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppStrings.meals.today(lang), style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              )),
              Text('${meals.length} ${AppStrings.meals.items(lang)}', style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              )),
            ],
          ),
          const SizedBox(height: 12),
          if (meals.isEmpty)
            _buildEmptyState(context, AppStrings.meals.empty(lang))
          else
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: meals.length,
                itemBuilder: (context, index) {
                  final entry = meals[index];
                  return Container(
                    width: 130,
                    margin: const EdgeInsets.only(right: 12),
                    child: Card(
                      margin: EdgeInsets.zero,
                      child: Stack(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                child: Image.network(entry.food.imageUrl, height: 50, width: double.infinity, fit: BoxFit.cover,
                                  errorBuilder: (_,__,___) => Container(height: 50, color: theme.colorScheme.surface, child: Icon(Icons.fastfood, color: theme.colorScheme.onSurface.withOpacity(0.3)))),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(6.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
  FoodTranslator.translate(entry.food.name, lang),
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
  style: theme.textTheme.bodySmall?.copyWith(
    fontWeight: FontWeight.bold,
    color: theme.colorScheme.onSurface,
  ),
),
                                    Text(
  '${entry.scaledCarbs.toStringAsFixed(1)}g ${AppStrings.meals.carbs(lang)}',
  style: const TextStyle(
    color: Colors.green,
    fontSize: 10,
    fontWeight: FontWeight.bold,
  ),
),

                                    Text('${entry.quantityLb.toStringAsFixed(2)} lb', style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.5), fontSize: 9)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, String message) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.onSurface.withOpacity(0.05)),
      ),
      child: Text(message, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurface.withOpacity(0.5),
      )),
    );
  }

  Widget _buildProductCard(BuildContext context, int index) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.inventory_2_outlined, color: theme.colorScheme.primary, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(_productNames[index],
                style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
            ),
            Row(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    if (_productQty[index] > 0) setState(() => _productQty[index]--);
                  },
                  child: Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.withOpacity(0.3)),
                    ),
                    child: const Icon(Icons.remove, size: 18),
                  ),
                ),
                SizedBox(
                  width: 48,
                  child: Text(
                    '${_productQty[index]}',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() => _productQty[index]++),
                  child: Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.add, size: 18, color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndFilter(BuildContext context, String currentCategory, AppLanguage lang) {
    final categories = [
      AppStrings.categories.all(lang),
      AppStrings.categories.fruits(lang),
      AppStrings.categories.vegetables(lang),
      AppStrings.categories.proteins(lang),
      AppStrings.categories.grains(lang),
      AppStrings.categories.dairy(lang),
      AppStrings.categories.snacks(lang),
      AppStrings.categories.drinks(lang),
      AppStrings.categories.products(lang),
    ];
    final theme = Theme.of(context);
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.meals.database(lang), style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          )),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText: AppStrings.meals.search(lang),
              hintStyle: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.4)),
              prefixIcon: Icon(Icons.search, size: 20, color: theme.colorScheme.onSurface.withOpacity(0.5)),
              filled: true,
              fillColor: theme.colorScheme.surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: categories.map((cat) {
                final isSel = cat == currentCategory;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(cat, style: TextStyle(
                      color: isSel ? Colors.white : theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600, fontSize: 13,
                    )),
                    selected: isSel,
                    selectedColor: theme.colorScheme.primary,
                    checkmarkColor: Colors.white,
                    backgroundColor: theme.colorScheme.surface,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isSel ? Colors.transparent : theme.colorScheme.onSurface.withOpacity(0.05))),
                    onSelected: (_) => ref.read(selectedCategoryProvider.notifier).state = cat,
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildFoodItemCard(BuildContext context, FoodItem food, AppLanguage lang) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showQuantityDialog(context, food, lang),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  food.imageUrl,
                  width: 64, height: 64, fit: BoxFit.cover,
                  errorBuilder: (_,__,___) => Container(width: 64, height: 64, color: theme.colorScheme.surface, child: Icon(Icons.fastfood, color: theme.colorScheme.onSurface.withOpacity(0.3))),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
  FoodTranslator.translate(food.name, lang),
  style: theme.textTheme.bodyLarge?.copyWith(
    fontWeight: FontWeight.bold,
    color: theme.colorScheme.onSurface,
  ),
),
                    const SizedBox(height: 2),
Text('${food.carbs} g ${AppStrings.meals.carbs(lang)} / ${food.servingSize == 1.0 ? 'serving' : '100g'}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 2),
                    Text(
                      'P: ${food.protein}g • C: ${food.carbs}g • G: ${food.fat}g',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                    )
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.add_rounded, color: theme.colorScheme.primary, size: 24),
              )
            ],
          ),
        ),
      ),
    );
  }
}