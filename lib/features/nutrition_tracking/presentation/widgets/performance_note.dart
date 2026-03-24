import 'package:flutter/material.dart';
import '../../domain/models/nutrition_models.dart';

class PerformanceNote extends StatelessWidget {
  final AssistantInsight insight;

  const PerformanceNote({
    Key? key,
    required this.insight,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Color color;
    final IconData icon;

    switch (insight.type) {
      case AssistantInsightType.success:
        color = const Color(0xFF30D158);
        icon = Icons.check_circle_rounded;
        break;
      case AssistantInsightType.warning:
        color = const Color(0xFFFF9F0A);
        icon = Icons.warning_rounded;
        break;
      case AssistantInsightType.info:
        color = const Color(0xFF5E5CE6);
        icon = Icons.info_rounded;
        break;
      case AssistantInsightType.tip:
        color = const Color(0xFFBF5AF2);
        icon = Icons.lightbulb_rounded;
        break;
      case AssistantInsightType.routine:
        color = Colors.grey;
        icon = Icons.calendar_today_rounded;
        break;
    }

    return Card(
      elevation: 0,
      color: color.withOpacity(0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.withOpacity(0.1), width: 1),
      ),
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                insight.message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
