import 'package:flutter/material.dart';
import '../../domain/models/meal_plan_models.dart';

class MealCard extends StatelessWidget {
  final CartItemModel item;
  final VoidCallback onRemove;

  const MealCard({
    Key? key,
    required this.item,
    required this.onRemove,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final food = item.food;
    final factor = item.quantity / 100;
    
    final calories = (food.calories * factor).toStringAsFixed(0);
    final protein = (food.protein * factor).toStringAsFixed(1);
    final carbs = (food.carbs * factor).toStringAsFixed(1);
    final fats = (food.fats * factor).toStringAsFixed(1);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                food.imageUrl,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (context, err, stack) => Container(
                  width: 60, height: 60, color: Colors.grey[200],
                  child: const Icon(Icons.fastfood, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(width: 16),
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
                    '${item.quantity.toStringAsFixed(0)} g/ml • $calories kcal',
                    style: TextStyle(color: Colors.blueGrey[600], fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _CompactMacro('P: $protein g', Colors.redAccent),
                      const SizedBox(width: 8),
                      _CompactMacro('C: $carbs g', Colors.blue),
                      const SizedBox(width: 8),
                      _CompactMacro('G: $fats g', Colors.green),
                    ],
                  )
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactMacro extends StatelessWidget {
  final String text;
  final Color color;

  const _CompactMacro(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
