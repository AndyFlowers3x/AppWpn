import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/meal_plan_models.dart';
import '../providers/food_database_provider.dart';
import '../providers/meal_plan_provider.dart';

class ManualMealForm extends ConsumerStatefulWidget {
  final int dayIndex;
  final int mealIndex;

  const ManualMealForm({
    Key? key,
    required this.dayIndex,
    required this.mealIndex,
  }) : super(key: key);

  @override
  ConsumerState<ManualMealForm> createState() => _ManualMealFormState();
}

class _ManualMealFormState extends ConsumerState<ManualMealForm> {
  late TextEditingController _nameController;
  final TextEditingController _searchController = TextEditingController();
  
  List<CartItemModel> _currentItems = [];
  String _searchQuery = '';
  
  @override
  void initState() {
    super.initState();
    final mealPlan = ref.read(mealPlanProvider);
    if (mealPlan != null) {
      final meal = mealPlan.dailyPlans[widget.dayIndex].meals[widget.mealIndex];
      _nameController = TextEditingController(text: meal.name);
      _currentItems = List.from(meal.items);
    } else {
      _nameController = TextEditingController(text: 'New Meal');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _addFood(FoodItemModel food) {
    setState(() {
      _currentItems.add(CartItemModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        food: food,
        quantity: 0.22, // roughly 100g in lbs
      ));
      _searchQuery = '';
      _searchController.clear();
      FocusScope.of(context).unfocus();
    });
  }

  void _updateQuantity(int index, double newQuantity) {
    setState(() {
      _currentItems[index] = CartItemModel(
        id: _currentItems[index].id,
        food: _currentItems[index].food,
        quantity: newQuantity,
      );
    });
  }

  void _removeFood(int index) {
    setState(() {
      _currentItems.removeAt(index);
    });
  }

  void _saveMeal() {
    ref.read(mealPlanProvider.notifier).updateMeal(
      widget.dayIndex,
      widget.mealIndex,
      _nameController.text.isEmpty ? 'Meal' : _nameController.text,
      _currentItems,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final foodDatabase = ref.watch(foodDatabaseProvider);
    final filteredFoods = _searchQuery.isEmpty 
      ? <FoodItemModel>[] 
      : foodDatabase.where((food) => 
          food.name.toLowerCase().contains(_searchQuery.toLowerCase()) || 
          food.category.toLowerCase().contains(_searchQuery.toLowerCase())
        ).take(5).toList();

    double totalCal = 0;
    double totalPro = 0;
    double totalCarb = 0;
    double totalFat = 0;
    double totalFib = 0;
    
    for (var item in _currentItems) {
      double factor = item.quantity * 4.53592;
      totalCal += item.food.calories * factor;
      totalPro += item.food.protein * factor;
      totalCarb += item.food.carbs * factor;
      totalFat += item.food.fats * factor;
      totalFib += item.food.fiber * factor;
    }

    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF121212) : const Color(0xFFF8F9FA),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Stack(
        children: [
          Column(
            children: [
              // Header
              Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))
              ],
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const Expanded(
                  child: Text(
                    'Manual Entry',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 48), // balance back button
              ],
            ),
          ),
          
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 20, right: 20, top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 100,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Meal Information', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  const Text('Meal Name', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: theme.colorScheme.surface,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  const Text('Add Foods', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  
                  // Search Bar
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search foods...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: theme.colorScheme.surface,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    onChanged: (val) => setState(() => _searchQuery = val),
                  ),
                  
                  // Search Results
                  if (filteredFoods.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                      ),
                      child: Column(
                        children: filteredFoods.map((food) => ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(food.imageUrl, width: 40, height: 40, fit: BoxFit.cover,
                                errorBuilder: (_,__,___) => const Icon(Icons.fastfood, size: 30)),
                          ),
                          title: Text(food.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                          subtitle: Text('${food.calories.toInt()} kcal / 100g', style: const TextStyle(fontSize: 12)),
                          trailing: const Icon(Icons.add_circle, color: Colors.green),
                          onTap: () => _addFood(food),
                        )).toList(),
                      ),
                    ),

                  const SizedBox(height: 16),
                  
                  // Added Items
                  if (_currentItems.isNotEmpty)
                    Column(
                      children: _currentItems.asMap().entries.map((entry) {
                        int idx = entry.key;
                        CartItemModel item = entry.value;
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(item.food.imageUrl, width: 48, height: 48, fit: BoxFit.cover,
                                      errorBuilder: (_,__,___) => const Icon(Icons.fastfood, size: 36)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.food.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                      const SizedBox(height: 4),
                                      Text('${(item.food.calories * item.quantity * 4.53592).toInt()} kcal', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 80,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey.withOpacity(0.3)),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: TextFormField(
                                          initialValue: item.quantity.toStringAsFixed(2),
                                          keyboardType: TextInputType.number,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                          decoration: const InputDecoration(border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero),
                                          onChanged: (val) {
                                            final parsed = double.tryParse(val);
                                            if (parsed != null) _updateQuantity(idx, parsed);
                                          },
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.only(right: 8),
                                        child: const Text('lb', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                                  onPressed: () => _removeFood(idx),
                                )
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  
                  const SizedBox(height: 24),
                  const Text('Nutritional Summary', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        _SummaryRow('Calories', '${totalCal.toInt()} kcal', isBold: true),
                        const Divider(height: 24),
                        _SummaryRow('Protein', '${totalPro.toInt()} g'),
                        const SizedBox(height: 12),
                        _SummaryRow('Carbs', '${totalCarb.toInt()} g'),
                        const SizedBox(height: 12),
                        _SummaryRow('Fat', '${totalFat.toInt()} g'),
                        const SizedBox(height: 12),
                        _SummaryRow('Fiber', '${totalFib.toInt()} g'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          ],
          ), // Closes Column
          
          // Fixed Bottom Button
          Positioned(
            bottom: MediaQuery.of(context).viewInsets.bottom > 0 ? MediaQuery.of(context).viewInsets.bottom + 16 : 32,
            left: 20,
            right: 20,
            child: ElevatedButton(
              onPressed: _saveMeal,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                backgroundColor: theme.primaryColor,
                foregroundColor: Colors.white,
                elevation: 4,
              ),
              child: const Text('Add to Meal Plan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const _SummaryRow(this.label, this.value, {this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: isBold ? 16 : 14, fontWeight: isBold ? FontWeight.bold : FontWeight.w500, color: isBold ? null : Colors.grey[700])),
        Text(value, style: TextStyle(fontSize: isBold ? 16 : 14, fontWeight: isBold ? FontWeight.bold : FontWeight.w600)),
      ],
    );
  }
}
