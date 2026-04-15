import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/meal_plan_models.dart';
import '../providers/cart_provider.dart';

class CartItemCard extends ConsumerWidget {
  final CartItemModel cartItem;

  const CartItemCard({Key? key, required this.cartItem}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final food = cartItem.food;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Imagen compacta
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.network(
              food.imageUrl,
              width: 70,
              height: 70,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Image.network(
                'https://picsum.photos/200',
                width: 70,
                height: 70,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Info y Controles
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${food.unit == 'unidad' ? cartItem.quantity.toStringAsFixed(0) : cartItem.quantity.toStringAsFixed(1)} ${food.unit == 'unidad' ? food.unit : 'lb'}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
              ],
            ),
          ),
          // Controles de cantidad
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildControlBtn(
                Icons.remove_rounded,
                () => ref.read(cartProvider.notifier).updateQuantity(cartItem.id, cartItem.quantity - (food.unit == 'unidad' ? 1 : 0.5)),
              ),
              Container(
                width: 40,
                alignment: Alignment.center,
                child: Text(
                  food.unit == 'unidad' ? cartItem.quantity.toStringAsFixed(0) : cartItem.quantity.toStringAsFixed(1),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              _buildControlBtn(
                Icons.add_rounded,
                () => ref.read(cartProvider.notifier).updateQuantity(cartItem.id, cartItem.quantity + (food.unit == 'unidad' ? 1 : 0.5)),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                onPressed: () => ref.read(cartProvider.notifier).removeItem(cartItem.id),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildControlBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 20, color: Colors.black87),
      ),
    );
  }
}
