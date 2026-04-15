import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/meal_plan_models.dart';
import '../providers/cart_provider.dart';

class QuantitySelectorModal extends StatefulWidget {
  final FoodItemModel food;

  const QuantitySelectorModal({Key? key, required this.food}) : super(key: key);

  @override
  _QuantitySelectorModalState createState() => _QuantitySelectorModalState();
}

class _QuantitySelectorModalState extends State<QuantitySelectorModal> {
  late double _quantity;

  @override
  void initState() {
    super.initState();
    _quantity = widget.food.unit == 'unidad' ? 1 : 0.5;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Agregar ${widget.food.name}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildAdjustBtn(Icons.remove, () {
                    setState(() {
                      if (widget.food.unit == 'unidad') {
                        if (_quantity > 1) _quantity--;
                      } else {
                        if (_quantity > 0.5) _quantity -= 0.5;
                      }
                    });
                  }),
                  const SizedBox(width: 32),
                  Column(
                    children: [
                      Text(
                        widget.food.unit == 'unidad' ? _quantity.toStringAsFixed(0) : _quantity.toStringAsFixed(1),
                        style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        widget.food.unit == 'unidad' ? widget.food.unit : 'lb',
                        style: const TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(width: 32),
                  _buildAdjustBtn(Icons.add, () {
                    setState(() {
                      if (widget.food.unit == 'unidad') {
                        _quantity++;
                      } else {
                        _quantity += 0.5;
                      }
                    });
                  }),
                ],
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: () {
                  ref.read(cartProvider.notifier).addItem(widget.food, _quantity);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('✅ ${widget.food.name} agregado a la lista'),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Confirmar y Agregar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAdjustBtn(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.grey[200],
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Icon(icon, size: 32),
        ),
      ),
    );
  }
}
