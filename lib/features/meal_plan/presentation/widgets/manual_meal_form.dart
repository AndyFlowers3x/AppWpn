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
  String _searchQuery = '';
  FoodItemModel? _selectedFood;
  final TextEditingController _quantityController = TextEditingController(text: '1');

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  void _addFoodToPlan() {
    if (_selectedFood == null) return;
    final quantity = double.tryParse(_quantityController.text) ?? 100;
    
    ref.read(mealPlanProvider.notifier).addFoodToMeal(
      widget.dayIndex,
      widget.mealIndex,
      _selectedFood!,
      quantity,
    );
    
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final foodDatabase = ref.watch(foodDatabaseProvider);
    final filteredFoods = foodDatabase.where((food) {
      return food.name.toLowerCase().contains(_searchQuery.toLowerCase()) || 
             food.category.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 24,
        left: 24,
        right: 24,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Agregar Alimento',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_selectedFood == null) ...[
            TextField(
              decoration: InputDecoration(
                hintText: 'Buscar (ej. Pollo, Avena, Tacos...)',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
              ),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
            const SizedBox(height: 16),
            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.4,
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: filteredFoods.length,
                  itemBuilder: (context, index) {
                    final food = filteredFoods[index];
                    return ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          food.imageUrl,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (context, err, stack) => const Icon(Icons.fastfood, size: 40),
                        ),
                      ),
                      title: Text(food.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('${food.category} • ${food.calories} kcal/100g'),
                      onTap: () => setState(() => _selectedFood = food),
                    );
                  },
                ),
              ),
            ),
          ] else ...[
            // Muestra detalle del seleccionado y cantidad
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        _selectedFood!.imageUrl,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (context, err, stack) => const Icon(Icons.fastfood, size: 50),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_selectedFood!.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('${_selectedFood!.calories} kcal / 100g', style: TextStyle(color: Colors.grey[600])),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => setState(() => _selectedFood = null),
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Cantidad',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onChanged: (val) => setState((){}), // trigger rebuild to update calculated macros
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text('lb', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildCalculatedMacros(),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _addFoodToPlan,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Guardar Comida', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildCalculatedMacros() {
    final quantity = double.tryParse(_quantityController.text) ?? 0;
    // Database values are per 100g. 1 lb = 453.592g. So portion factor = quantity * 4.53592
    final factor = quantity * 4.53592;
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _macroInfo('Calorías', (_selectedFood!.calories * factor).toStringAsFixed(0), 'kcal', Colors.orange),
        _macroInfo('Proteína', (_selectedFood!.protein * factor).toStringAsFixed(1), 'g', Colors.redAccent),
        _macroInfo('Carbs', (_selectedFood!.carbs * factor).toStringAsFixed(1), 'g', Colors.blue),
        _macroInfo('Grasas', (_selectedFood!.fats * factor).toStringAsFixed(1), 'g', Colors.green),
      ],
    );
  }

  Widget _macroInfo(String label, String value, String unit, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(unit, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }
}
