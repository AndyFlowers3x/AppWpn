import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutri_app/features/meals/presentation/providers/meals_provider.dart';
import 'package:nutri_app/shared/widgets/animations/fade_in_widget.dart';

// ==========================================
// ASSISTANT INSIGHT MODEL (local to this screen)
// ==========================================
enum InsightType { tip, warning, success, info, routine }

class Insight {
  final String message;
  final InsightType type;
  final IconData icon;

  Insight({required this.message, required this.type, required this.icon});
}

// ==========================================
// INSIGHTS ENGINE - Connected to real data
// ==========================================
List<Insight> generateInsights(ComputedTotals computed, DailyTargets targets) {
  final List<Insight> insights = [];

  if (computed.mealCount == 0) {
    insights.add(Insight(
      message: "Aún no has registrado comidas hoy. ¡Mantener el registro es clave para el éxito!",
      type: InsightType.routine,
      icon: Icons.info_outline,
    ));
    return insights;
  }

  // Calorie analysis
  final calRatio = computed.currentCalories / targets.targetCalories;
  if (calRatio > 1.1) {
    insights.add(Insight(
      message: "Hoy superaste tu meta de energía (${computed.currentCalories}/${targets.targetCalories}). Intenta priorizar alimentos más equilibrados mañana.",
      type: InsightType.warning,
      icon: Icons.warning_amber_rounded,
    ));
  } else if (calRatio >= 0.85 && calRatio <= 1.1) {
    insights.add(Insight(
      message: "¡Buen progreso en tu balance general! Llevas ${computed.currentCalories} de ${targets.targetCalories}. ¡Sigue así!",
      type: InsightType.success,
      icon: Icons.check_circle_outline,
    ));
  } else if (calRatio < 0.5 && computed.mealCount > 0) {
    insights.add(Insight(
      message: "Estás bajo en tu meta de energía hoy (${computed.currentCalories}/${targets.targetCalories}). Considera aumentar tu ingesta para mantener tu energía.",
      type: InsightType.tip,
      icon: Icons.lightbulb_outline,
    ));
  }

  // Protein analysis
  final protRatio = computed.currentProtein / targets.targetProtein;
  if (protRatio >= 1.0) {
    insights.add(Insight(
      message: "¡Excelente! Hoy superaste tu meta de proteína (${computed.currentProtein.round()}g/${targets.targetProtein.round()}g). Esto ayudará a tu recuperación muscular.",
      type: InsightType.success,
      icon: Icons.fitness_center,
    ));
  } else if (protRatio < 0.5 && computed.mealCount >= 2) {
    insights.add(Insight(
      message: "Tu consumo de proteína es bajo (${computed.currentProtein.round()}g de ${targets.targetProtein.round()}g). Intenta incluir una fuente de proteína en tu próxima comida.",
      type: InsightType.info,
      icon: Icons.restaurant,
    ));
  }

  // Carbs analysis
  final carbRatio = computed.currentCarbs / targets.targetCarbs;
  if (carbRatio > 1.2) {
    insights.add(Insight(
      message: "Consumo alto de carbohidratos hoy (${computed.currentCarbs.round()}g). Considera reducir porciones de granos.",
      type: InsightType.warning,
      icon: Icons.grain,
    ));
  }

  // Fat analysis
  final fatRatio = computed.currentFat / targets.targetFat;
  if (fatRatio > 1.2) {
    insights.add(Insight(
      message: "Las grasas están un poco altas hoy (${computed.currentFat.round()}g/${targets.targetFat.round()}g). Opta por fuentes más magras.",
      type: InsightType.tip,
      icon: Icons.water_drop,
    ));
  }

  // Default positive message
  if (insights.isEmpty) {
    insights.add(Insight(
      message: "Vas por muy buen camino. ¡Sigue así con tus registros!",
      type: InsightType.success,
      icon: Icons.star_rounded,
    ));
  }

  return insights;
}


class NutritionDashboardScreen extends ConsumerWidget {
  const NutritionDashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final computed = ref.watch(computedProvider);
    final targets = ref.watch(dailyTargetsProvider);
    final meals = ref.watch(dailyMealsProvider);
    final insights = generateInsights(computed, targets);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            _buildHeader(context),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  FadeInWidget(
                    child: _buildTopMetrics(context, computed, targets),
                  ),
                  const SizedBox(height: 24),
                  
                  // AI Assistant Card
                  FadeInWidget(
                    delay: const Duration(milliseconds: 100),
                    child: _buildAssistantCard(context, insights, computed),
                  ),
                  const SizedBox(height: 24),

                  // Performance Notes
                  if (insights.length > 1) ...[
                    FadeInWidget(
                      delay: const Duration(milliseconds: 150),
                      child: Text(
                        'Notas de Rendimiento',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...insights.asMap().entries.skip(1).map((entry) {
                      return FadeInWidget(
                        delay: Duration(milliseconds: 200 + (entry.key * 50)),
                        child: _buildInsightCard(context, entry.value),
                      );
                    }),
                    const SizedBox(height: 24),
                  ],

                  // Recent Meals (History from today)
                  FadeInWidget(
                    delay: const Duration(milliseconds: 300),
                    child: Text('Comidas Registradas Hoy', style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    )),
                  ),
                  const SizedBox(height: 12),
                  if (meals.isEmpty)
                    FadeInWidget(
                      delay: const Duration(milliseconds: 350),
                      child: _buildEmptyState(context),
                    )
                  else
                    ...meals.asMap().entries.map((entry) {
                      return FadeInWidget(
                        delay: Duration(milliseconds: 350 + (entry.key * 50)),
                        child: _buildMealHistoryItem(context, entry.value),
                      );
                    }),
                  const SizedBox(height: 40),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    return SliverAppBar(
      expandedHeight: 80.0,
      floating: true,
      pinned: false,
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        centerTitle: false,
        title: Text(
          'Asistente',
          style: theme.textTheme.titleLarge?.copyWith(fontSize: 24),
        ),
      ),
    );
  }

  Widget _buildTopMetrics(BuildContext context, ComputedTotals computed, DailyTargets targets) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _statusCard(
                context,
                title: 'Proteína',
                value: '${computed.currentProtein.round()}g',
                target: '${targets.targetProtein.round()}g',
                progress: targets.targetProtein > 0 ? (computed.currentProtein / targets.targetProtein).clamp(0.0, 1.0) : 0.0,
                color: const Color(0xFFFF9F0A),
                icon: Icons.fitness_center_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _statusCard(
                context,
                title: 'Carbs',
                value: '${computed.currentCarbs.round()}g',
                target: '${targets.targetCarbs.round()}g',
                progress: targets.targetCarbs > 0 ? (computed.currentCarbs / targets.targetCarbs).clamp(0.0, 1.0) : 0.0,
                color: const Color(0xFF30D158),
                icon: Icons.grain_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _statusCard(
                context,
                title: 'Grasas',
                value: '${computed.currentFat.round()}g',
                target: '${targets.targetFat.round()}g',
                progress: targets.targetFat > 0 ? (computed.currentFat / targets.targetFat).clamp(0.0, 1.0) : 0.0,
                color: const Color(0xFFFF375F),
                icon: Icons.water_drop_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _statusCard(
                context,
                title: 'Hidratación',
                value: '${computed.currentHydrationMl.round()} ml',
                target: '${computed.targetHydrationMl.round()} ml',
                progress: computed.targetHydrationMl > 0 ? (computed.currentHydrationMl / computed.targetHydrationMl).clamp(0.0, 1.0) : 0.0,
                color: const Color(0xFF64D2FF),
                icon: Icons.local_drink_rounded,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _statusCard(BuildContext context, {
    required String title,
    required String value,
    required String target,
    required double progress,
    required Color color,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(title, style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                  fontWeight: FontWeight.w600,
                )),
              ],
            ),
            const SizedBox(height: 8),
            Text(value, style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.bold,
            )),
            Text('de $target', style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            )),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: color.withOpacity(0.1),
                valueColor: AlwaysStoppedAnimation(color),
                minHeight: 6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssistantCard(BuildContext context, List<Insight> insights, ComputedTotals computed) {
    final theme = Theme.of(context);
    final mainInsight = insights.isNotEmpty ? insights.first : null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark 
          ? const Color(0xFF1E1E1E) 
          : const Color(0xFF2D2D3A),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.primary.withOpacity(0.2),
                  border: Border.all(color: theme.colorScheme.primary.withOpacity(0.4), width: 1.5),
                ),
                child: Icon(Icons.psychology, color: theme.colorScheme.primary, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ASISTENTE IA',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: theme.colorScheme.primary,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      computed.mealCount > 0 ? 'Resumen del Día' : 'Esperando datos...',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            mainInsight?.message ?? "Analizando tus datos...",
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.85),
              height: 1.5,
              fontWeight: FontWeight.w400,
            ),
          ),
          if (insights.length > 1) ...[
            const SizedBox(height: 12),
            Text(
              '+ ${insights.length - 1} notas adicionales',
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withOpacity(0.4),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInsightCard(BuildContext context, Insight insight) {
    final theme = Theme.of(context);
    Color bgColor;
    Color textColor;
    
    switch (insight.type) {
      case InsightType.success:
        bgColor = const Color(0xFF30D158).withOpacity(0.1);
        textColor = const Color(0xFF30D158);
        break;
      case InsightType.warning:
        bgColor = const Color(0xFFFF9F0A).withOpacity(0.1);
        textColor = const Color(0xFFFF9F0A);
        break;
      case InsightType.tip:
        bgColor = const Color(0xFF5E5CE6).withOpacity(0.1);
        textColor = const Color(0xFF5E5CE6);
        break;
      case InsightType.info:
        bgColor = Colors.blue.withOpacity(0.1);
        textColor = Colors.blue;
        break;
      case InsightType.routine:
        bgColor = Colors.grey.withOpacity(0.1);
        textColor = Colors.grey;
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: bgColor,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(insight.icon, color: textColor, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                insight.message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(Icons.no_food_rounded, size: 48, color: theme.colorScheme.onSurface.withOpacity(0.15)),
            const SizedBox(height: 16),
            Text(
              'No hay registros todavía',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Registra comidas para ver el análisis',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMealHistoryItem(BuildContext context, ConsumedFood entry) {
    final theme = Theme.of(context);
    final timeStr = '${entry.timestamp.hour.toString().padLeft(2, '0')}:${entry.timestamp.minute.toString().padLeft(2, '0')}';
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                entry.food.imageUrl,
                width: 44, height: 44, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.fastfood, color: theme.colorScheme.onSurface.withOpacity(0.3), size: 20),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.food.name,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    '${entry.quantityGrams.round()}g',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              timeStr,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
