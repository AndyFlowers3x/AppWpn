import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../providers/cart_provider.dart';
import '../providers/meal_plan_provider.dart';
import '../providers/daily_nutrition_provider.dart';

class GeneratePlanModal extends ConsumerStatefulWidget {
  const GeneratePlanModal({Key? key}) : super(key: key);

  @override
  ConsumerState<GeneratePlanModal> createState() => _GeneratePlanModalState();
}

class _GeneratePlanModalState extends ConsumerState<GeneratePlanModal> {
  bool _isManual = false;
  final TextEditingController _calorieController = TextEditingController();
  int _mealsPerDay = 3;
  String _dietType = 'Balanced';

  @override
  void initState() {
    super.initState();
    final targets = ref.read(dailyNutritionTargetsProvider);
    _calorieController.text = targets.targetCalories.round().toString();
  }

  @override
  void dispose() {
    _calorieController.dispose();
    super.dispose();
  }

  void _handleGenerate() {
    final calories = double.tryParse(_calorieController.text) ?? 2000;
    
    if (_isManual) {
      ref.read(mealPlanProvider.notifier).createManualPlanIfNull(
        targetCalories: calories,
        mealsPerDay: _mealsPerDay,
        durationDays: 7,
      );
      Navigator.of(context).pop();
    } else {
      final cartItems = ref.read(cartProvider);
      if (cartItems.isEmpty) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Your cart is empty. Add products to get started.'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'GO TO CART',
              textColor: Colors.white,
              onPressed: () => context.push(AppConstants.routeShopping),
            ),
          ),
        );
        return;
      }

      ref.read(mealPlanProvider.notifier).generateWeeklyPlanAutomatically(
        targetCalories: calories,
        mealsPerDay: _mealsPerDay,
        durationDays: 7,
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Meal Plan Generator',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            
            // --- SECTION 1: INPUT METHOD ---
            const Text(
              'Select Input Method',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _InputMethodCard(
                    title: 'Generate from Shopping List',
                    icon: Icons.shopping_basket_outlined,
                    isSelected: !_isManual,
                    onTap: () => setState(() => _isManual = false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _InputMethodCard(
                    title: 'Manual Entry',
                    icon: Icons.edit_note_outlined,
                    isSelected: _isManual,
                    onTap: () => setState(() => _isManual = true),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // --- SECTION 2: PLAN PREFERENCES ---
            const Text(
              'Plan Preferences',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: _PrefField(
                    label: 'Daily Calorie Goal',
                    child: TextField(
                      controller: _calorieController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        suffixText: 'kcal',
                        hintText: '2000',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PrefField(
                    label: 'Meals per Day',
                    child: DropdownButtonFormField<int>(
                      value: _mealsPerDay,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: [3, 4, 5].map((val) => DropdownMenuItem(
                        value: val,
                        child: Text('$val meals'),
                      )).toList(),
                      onChanged: (val) => setState(() => _mealsPerDay = val!),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            Row(
              children: [
                Expanded(
                  child: _PrefField(
                    label: 'Diet Type',
                    child: DropdownButtonFormField<String>(
                      value: _dietType,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: ['Balanced', 'Keto', 'Vegan', 'High Protein'].map((val) => DropdownMenuItem(
                        value: val,
                        child: Text(val),
                      )).toList(),
                      onChanged: (val) => setState(() => _dietType = val!),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: const SizedBox()), // Empty space to keep alignment
              ],
            ),
            
            const SizedBox(height: 32),
            
            ElevatedButton(
              onPressed: _handleGenerate,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                backgroundColor: theme.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Generate Plan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _InputMethodCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _InputMethodCard({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected 
            ? theme.primaryColor.withOpacity(0.1) 
            : (isDark ? Colors.grey[900] : Colors.grey[50]),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? theme.primaryColor : (isDark ? Colors.grey[800]! : Colors.grey[300]!),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? theme.primaryColor : Colors.grey, size: 32),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? theme.primaryColor : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrefField extends StatelessWidget {
  final String label;
  final Widget child;

  const _PrefField({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}
