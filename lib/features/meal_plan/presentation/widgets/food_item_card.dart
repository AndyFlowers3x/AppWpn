import 'package:flutter/material.dart';
import '../../domain/models/meal_plan_models.dart';
import 'quantity_selector_modal.dart';

class FoodItemCard extends StatelessWidget {
  final FoodItemModel food;

  const FoodItemCard({Key? key, required this.food}) : super(key: key);

  void _showQuantitySelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => QuantitySelectorModal(food: food),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          // Imagen circular/semi-circular a la izquierda
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              food.imageUrl,
              height: 90,
              width: 90,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Image.network(
                'https://picsum.photos/200',
                height: 90,
                width: 90,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Información del producto
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  food.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3142),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  food.category,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                // Nutrientes compactos
                Row(
                  children: [
                    _buildNutrientDot(context, '${food.calories.round()} kcal', Colors.orange),
                    const SizedBox(width: 12),
                    _buildNutrientDot(context, 'P: ${food.protein.round()}g', Colors.blue),
                  ],
                ),
              ],
            ),
          ),
          // Botón Agregar
          Material(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
            child: InkWell(
              onTap: () => _showQuantitySelector(context),
              borderRadius: BorderRadius.circular(15),
              child: Container(
                padding: const EdgeInsets.all(12),
                child: Icon(
                  Icons.add_rounded,
                  color: Theme.of(context).primaryColor,
                  size: 28,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutrientDot(BuildContext context, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
