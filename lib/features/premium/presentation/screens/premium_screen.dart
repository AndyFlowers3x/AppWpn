import 'package:flutter/material.dart';

class PremiumScreen extends StatelessWidget {
  const PremiumScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // --- HERO HEADER ---
          SliverToBoxAdapter(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF1B5E20),
                    theme.colorScheme.primary,
                    const Color(0xFF66BB6A),
                  ],
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text('PRO', style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1.5,
                            )),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const Icon(Icons.workspace_premium_rounded, color: Colors.amber, size: 64),
                      const SizedBox(height: 16),
                      const Text(
                        'NutriApp Premium',
                        style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Desbloquea todo el potencial de tu nutrición',
                        style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 15),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // --- BENEFITS ---
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 8),
                _buildBenefitCard(context, Icons.psychology, 'IA Avanzada Ilimitada',
                    'Acceso sin límites al asistente nutricional inteligente con Gemini AI', const Color(0xFF5E5CE6)),
                _buildBenefitCard(context, Icons.calendar_month, 'Planes Personalizados',
                    'Generación automática de planes de comida basados en tus objetivos', const Color(0xFF30D158)),
                _buildBenefitCard(context, Icons.restaurant_menu, 'Recetas Inteligentes',
                    'Miles de recetas adaptadas a tus restricciones y preferencias', const Color(0xFFFF9F0A)),
                _buildBenefitCard(context, Icons.block, 'Sin Anuncios',
                    'Experiencia limpia y sin interrupciones', const Color(0xFFFF375F)),
                _buildBenefitCard(context, Icons.analytics, 'Análisis Avanzado',
                    'Gráficos detallados, tendencias semanales y reportes exportables', const Color(0xFF00BCD4)),

                const SizedBox(height: 24),

                // --- CTA BUTTON ---
                Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF4CAF50).withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('🚀 Próximamente disponible'),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        );
                      },
                      child: const Center(
                        child: Text(
                          '⭐ Actualizar a Premium',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // --- WILDFLOW PRODUCTS ---
                Text('Productos WildFlow', style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                )),
                const SizedBox(height: 4),
                Text('Suplementos nutricionales diseñados para ti', style: TextStyle(
                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                )),
                const SizedBox(height: 16),
              ]),
            ),
          ),

          // --- PRODUCTS GRID ---
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid.builder(
              itemCount: 10,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.75,
              ),
              itemBuilder: (context, index) {
                return _buildProductCard(context, index, isDark);
              },
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  Widget _buildBenefitCard(BuildContext context, IconData icon, String title, String desc, Color color) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  )),
                  const SizedBox(height: 4),
                  Text(desc, style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                    height: 1.3,
                  )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, int index, bool isDark) {
    final theme = Theme.of(context);
    final productNames = [
      'WildFlow X1 - Proteína', 'WildFlow X2 - Creatina', 'WildFlow X3 - Pre-Workout',
      'WildFlow X4 - BCAA', 'WildFlow X5 - Omega-3', 'WildFlow X6 - Multivitamínico',
      'WildFlow X7 - Colágeno', 'WildFlow X8 - Glutamina', 'WildFlow X9 - ZMA',
      'WildFlow X10 - Fibra',
    ];
    final descriptions = [
      'Proteína Whey premium aislada', 'Monohidrato de creatina pura', 'Energía explosiva natural',
      'Aminoácidos ramificados 2:1:1', 'Ácidos grasos esenciales EPA/DHA', 'Vitaminas A-Z completas',
      'Hidrolizado tipo I y III', 'Recuperación muscular avanzada', 'Zinc + Magnesio + B6',
      'Fibra soluble e insoluble',
    ];
    final colors = [
      const Color(0xFF4CAF50), const Color(0xFF2196F3), const Color(0xFFFF5722),
      const Color(0xFF9C27B0), const Color(0xFF00BCD4), const Color(0xFFFFC107),
      const Color(0xFFE91E63), const Color(0xFF3F51B5), const Color(0xFF607D8B),
      const Color(0xFF795548),
    ];

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product placeholder image
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colors[index].withOpacity(0.15),
                    colors[index].withOpacity(0.05),
                  ],
                ),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.local_pharmacy_rounded, color: colors[index], size: 36),
                    const SizedBox(height: 4),
                    Text('X${index + 1}', style: TextStyle(
                      color: colors[index], fontWeight: FontWeight.w900, fontSize: 18,
                    )),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  productNames[index],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  descriptions[index],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10, color: theme.colorScheme.onSurface.withOpacity(0.5)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
