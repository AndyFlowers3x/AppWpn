import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../providers/cart_provider.dart';
import '../providers/meal_plan_provider.dart';

class GeneratePlanModal extends ConsumerWidget {
  const GeneratePlanModal({Key? key}) : super(key: key);

  void _generateAutomatic(BuildContext context, WidgetRef ref) {
    final cartItems = ref.read(cartProvider);
    if (cartItems.isEmpty) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Tu carrito está vacío. Agrega productos para generar un plan.'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'IR AL CARRITO',
            textColor: Colors.white,
            onPressed: () => context.push(AppConstants.routeShopping),
          ),
        ),
      );
      return;
    }

    ref.read(mealPlanProvider.notifier).generateWeeklyPlanAutomatically();
    Navigator.of(context).pop();
  }

  void _generateManual(BuildContext context, WidgetRef ref) {
    ref.read(mealPlanProvider.notifier).createManualPlanIfNull();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            '¿Cómo deseas generar tu plan?',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 32),
          
          ElevatedButton.icon(
            onPressed: () => _generateAutomatic(context, ref),
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Generación Inteligente (Auto)'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 8.0, bottom: 16.0),
            child: Text(
              'Utiliza los alimentos de tu carrito de compras para diseñar un plan balanceado.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),

          OutlinedButton.icon(
            onPressed: () => _generateManual(context, ref),
            icon: const Icon(Icons.edit_note),
            label: const Text('Generación Manual'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              side: BorderSide(color: Theme.of(context).primaryColor, width: 2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 8.0, bottom: 24.0),
            child: Text(
              'Crea un plan vacío y agrega cada comida paso a paso.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
