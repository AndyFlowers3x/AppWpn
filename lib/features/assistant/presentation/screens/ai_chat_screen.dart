import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutri_app/core/services/gemini_service.dart';
import 'package:nutri_app/features/meals/presentation/providers/meals_provider.dart';
import 'package:nutri_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:nutri_app/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:nutri_app/shared/models/user_profile.dart';

// ==========================================
// CHAT MESSAGE MODEL
// ==========================================
class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isLoading;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isLoading = false,
  });
}

// ==========================================
// CHAT PROVIDER
// ==========================================
class ChatNotifier extends StateNotifier<List<ChatMessage>> {
  ChatNotifier()
      : super([
          ChatMessage(
            text:
                '¡Hola! Soy **NutriBot** 🥦 Tu asistente nutricional con IA.\n\n'
                'Puedo ayudarte con:\n'
                '• 🍳 Recetas saludables\n'
                '• 📊 Análisis de tu día\n'
                '• 💡 Consejos personalizados\n\n'
                'Escribe tu pregunta o usa los botones rápidos de abajo.',
            isUser: false,
            timestamp: DateTime.now(),
          ),
        ]);

  void addMessage(ChatMessage msg) {
    state = [...state, msg];
  }

  void removeLastLoading() {
    state = state.where((m) => !m.isLoading).toList();
  }
}

final chatProvider =
    StateNotifierProvider<ChatNotifier, List<ChatMessage>>((ref) {
  return ChatNotifier();
});

// ==========================================
// RECIPE MODEL
// ==========================================
class RecipeCard {
  final String emoji;
  final String name;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final int prepTime;
  final int portions;
  final List<String> ingredients;
  final List<String> steps;
  final String tip;
  final String category;

  RecipeCard({
    required this.emoji,
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.prepTime,
    required this.portions,
    required this.ingredients,
    required this.steps,
    required this.tip,
    required this.category,
  });
}

// ==========================================
// TIP MODEL
// ==========================================
class NutritionTip {
  final String emoji;
  final String title;
  final String description;
  final String category;
  final Color color;
  bool isFavorite;

  NutritionTip({
    required this.emoji,
    required this.title,
    required this.description,
    required this.category,
    required this.color,
    this.isFavorite = false,
  });
}

// ==========================================
// RECIPES PROVIDER
// ==========================================
final recipesProvider =
    StateNotifierProvider<RecipesNotifier, List<RecipeCard>>((ref) {
  final user = ref.watch(authProvider).user;
  return RecipesNotifier(user);
});

class RecipesNotifier extends StateNotifier<List<RecipeCard>> {
  final UserProfile? user;
  RecipesNotifier(this.user) : super([]) {
    generate();
  }

  static final List<RecipeCard> _allRecipes = [
    RecipeCard(
      emoji: '🥗',
      name: 'Bowl de Quinoa Mediterráneo',
      calories: 350,
      protein: 15,
      carbs: 42,
      fat: 14,
      prepTime: 20,
      portions: 2,
      category: 'Almuerzo',
      ingredients: [
        '150g quinoa',
        '1 pepino',
        'Tomates cherry',
        '½ aguacate',
        '60g queso feta',
        '2 cdas aceite de oliva',
        'Limón al gusto',
        'Hierbas frescas',
      ],
      steps: [
        'Cocina la quinoa según instrucciones del paquete',
        'Pica el pepino, tomates y aguacate en cubos',
        'Mezcla la quinoa fría con los vegetales',
        'Agrega el queso feta desmoronado',
        'Adereza con aceite de oliva y limón',
        'Sirve frío o a temperatura ambiente',
      ],
      tip: 'La quinoa es uno de los pocos granos con proteína completa.',
    ),
    RecipeCard(
      emoji: '🍗',
      name: 'Pechuga de Pollo a la Plancha',
      calories: 285,
      protein: 38,
      carbs: 12,
      fat: 8,
      prepTime: 25,
      portions: 2,
      category: 'Cena',
      ingredients: [
        '300g pechuga de pollo',
        '1 calabacín',
        '1 pimiento rojo',
        'Brócoli al gusto',
        '1 cda aceite de oliva',
        '2 dientes de ajo',
        'Sal y pimienta',
        'Paprika al gusto',
      ],
      steps: [
        'Sazona el pollo con ajo, sal, pimienta y paprika',
        'Cocina en plancha caliente 5 min por cada lado',
        'Corta los vegetales en trozos medianos',
        'Saltéalos con aceite de oliva 8 minutos',
        'Sirve el pollo rebanado sobre los vegetales',
        'Agrega limón al gusto para servir',
      ],
      tip:
          'La pechuga de pollo es la fuente de proteína más magra con solo 3.6g de grasa por 100g.',
    ),
    RecipeCard(
      emoji: '🥞',
      name: 'Pancakes Proteicos de Avena',
      calories: 290,
      protein: 22,
      carbs: 35,
      fat: 7,
      prepTime: 15,
      portions: 2,
      category: 'Desayuno',
      ingredients: [
        '100g avena molida',
        '2 huevos',
        '1 scoop proteína de vainilla',
        '½ plátano maduro',
        '100ml leche',
        '1 cdta polvo para hornear',
        'Canela al gusto',
        'Fresas para decorar',
      ],
      steps: [
        'Licúa todos los ingredientes juntos',
        'Calienta una sartén antiadherente a fuego medio',
        'Vierte ¼ taza de masa por pancake',
        'Cocina 2-3 min hasta que burbujee',
        'Voltea y cocina 1-2 min más',
        'Sirve con fresas y miel ligera',
      ],
      tip:
          'Añadir proteína en polvo aumenta el contenido proteico sin alterar el sabor.',
    ),
    RecipeCard(
      emoji: '🥑',
      name: 'Tostadas de Aguacate con Huevo Pochado',
      calories: 320,
      protein: 14,
      carbs: 28,
      fat: 18,
      prepTime: 10,
      portions: 2,
      category: 'Desayuno',
      ingredients: [
        '2 rebanadas pan integral',
        '1 aguacate maduro',
        '2 huevos',
        '1 limón',
        'Chile en hojuelas',
        'Sal marina y pimienta',
        'Brotes de cilantro',
        '1 cdta vinagre blanco',
      ],
      steps: [
        'Tuesta el pan integral hasta que esté dorado',
        'Machaca el aguacate con limón, sal y pimienta',
        'Hierve agua con vinagre a fuego medio',
        'Forma un remolino y agrega el huevo',
        'Cocina 3 min para yema líquida',
        'Unta aguacate, coloca el huevo y agrega chile',
      ],
      tip:
          'El aguacate aporta grasas monoinsaturadas que mejoran la absorción de vitaminas.',
    ),
    RecipeCard(
      emoji: '🍲',
      name: 'Sopa de Lentejas con Espinacas',
      calories: 220,
      protein: 16,
      carbs: 32,
      fat: 4,
      prepTime: 35,
      portions: 4,
      category: 'Almuerzo',
      ingredients: [
        '200g lentejas rojas',
        '2 tazas espinacas frescas',
        '2 zanahorias',
        '1 cebolla',
        '3 dientes de ajo',
        '1 cdta cúrcuma',
        '1 cdta comino',
        'Caldo vegetal 1L',
      ],
      steps: [
        'Sofríe cebolla y ajo en una olla grande',
        'Agrega zanahoria picada y cocina 3 min',
        'Incorpora lentejas, cúrcuma y comino',
        'Vierte el caldo y lleva a hervir',
        'Cocina 20 min hasta que las lentejas estén tiernas',
        'Agrega espinacas y cocina 2 min más',
      ],
      tip:
          'Las lentejas rojas tienen más proteína que muchos cortes de carne y son ricas en hierro.',
    ),
    RecipeCard(
      emoji: '🐟',
      name: 'Salmón al Limón con Espárragos',
      calories: 380,
      protein: 35,
      carbs: 8,
      fat: 22,
      prepTime: 20,
      portions: 2,
      category: 'Cena',
      ingredients: [
        '2 filetes de salmón (180g c/u)',
        '300g espárragos verdes',
        '2 cdas aceite de oliva',
        '2 limones',
        '4 dientes de ajo',
        'Eneldo fresco',
        'Sal y pimienta',
        '1 cda mantequilla',
      ],
      steps: [
        'Precalienta el horno a 200°C',
        'Coloca el salmón en papel aluminio',
        'Agrega ajo, limón y eneldo encima',
        'Envuelve y hornea 15 min',
        'Saltea los espárragos con mantequilla y ajo',
        'Sirve el salmón abierto con los espárragos',
      ],
      tip:
          'El salmón es rico en omega-3 que reduce la inflamación y mejora la salud cardiovascular.',
    ),
    RecipeCard(
      emoji: '🌮',
      name: 'Tacos de Pollo Keto en Lechuga',
      calories: 310,
      protein: 32,
      carbs: 9,
      fat: 16,
      prepTime: 20,
      portions: 4,
      category: 'Cena',
      ingredients: [
        '400g pollo desmenuzado cocido',
        '8 hojas grandes de lechuga',
        '1 aguacate',
        '1 tomate',
        '½ cebolla morada',
        '1 limón',
        'Cilantro fresco',
        'Chile jalapeño al gusto',
      ],
      steps: [
        'Sazona el pollo con comino, ajo y paprika',
        'Calienta el pollo en sartén 5 minutos',
        'Prepara el pico de gallo con tomate, cebolla y limón',
        'Lava y seca las hojas de lechuga',
        'Coloca el pollo en la lechuga',
        'Agrega guacamole, pico de gallo y cilantro',
      ],
      tip:
          'La lechuga como "tortilla" reduce los carbohidratos a casi cero manteniendo toda la proteína.',
    ),
    RecipeCard(
      emoji: '🍳',
      name: 'Tortilla Española con Verduras',
      calories: 260,
      protein: 18,
      carbs: 22,
      fat: 12,
      prepTime: 30,
      portions: 4,
      category: 'Almuerzo',
      ingredients: [
        '6 huevos grandes',
        '3 papas medianas',
        '1 pimiento verde',
        '1 cebolla',
        '1 calabacín',
        '3 cdas aceite de oliva',
        'Sal y pimienta',
        'Hierbas de provenza',
      ],
      steps: [
        'Pela y rebana las papas finamente',
        'Fríe papas y cebolla suavemente en aceite',
        'Agrega pimiento y calabacín en cubos',
        'Bate los huevos con sal y pimienta',
        'Vierte los huevos sobre la mezcla de papas',
        'Voltea la tortilla a la mitad de cocción',
      ],
      tip:
          'Los huevos contienen los 9 aminoácidos esenciales en proporciones óptimas.',
    ),
    RecipeCard(
      emoji: '🥤',
      name: 'Smoothie Verde Energizante',
      calories: 180,
      protein: 8,
      carbs: 30,
      fat: 4,
      prepTime: 5,
      portions: 1,
      category: 'Desayuno',
      ingredients: [
        '2 tazas espinacas baby',
        '1 plátano congelado',
        '½ manzana verde',
        '1 cdta jengibre fresco',
        '300ml leche de almendras',
        '1 cda chía',
        '½ limón (jugo)',
        '1 cda proteína verde',
      ],
      steps: [
        'Lava bien las espinacas',
        'Pela y trocea el plátano y la manzana',
        'Agrega todos los ingredientes a la licuadora',
        'Licúa a velocidad alta por 60 segundos',
        'Ajusta la consistencia con más leche si es necesario',
        'Sirve inmediatamente para preservar nutrientes',
      ],
      tip:
          'Las espinacas son casi indetectables en el sabor pero aportan hierro, magnesio y vitaminas.',
    ),
    RecipeCard(
      emoji: '🫙',
      name: 'Overnight Oats con Frutos Rojos',
      calories: 340,
      protein: 18,
      carbs: 48,
      fat: 9,
      prepTime: 5,
      portions: 1,
      category: 'Desayuno',
      ingredients: [
        '80g avena en hojuelas',
        '200ml leche descremada',
        '100g yogurt griego',
        '1 cda miel natural',
        '100g frutos del bosque',
        '1 cda semillas de chía',
        '½ cdta extracto de vainilla',
        'Almendras picadas',
      ],
      steps: [
        'Mezcla la avena con la chía en un frasco',
        'Agrega la leche y el yogurt',
        'Incorpora miel y vainilla y mezcla bien',
        'Refrigera al menos 4 horas o toda la noche',
        'Por la mañana, agrega los frutos rojos',
        'Decora con almendras picadas y sirve',
      ],
      tip:
          'La avena con proteína láctea mantiene la saciedad hasta 5 horas después del desayuno.',
    ),
    RecipeCard(
      emoji: '🥩',
      name: 'Res Magra Salteada con Vegetales',
      calories: 320,
      protein: 34,
      carbs: 12,
      fat: 14,
      prepTime: 20,
      portions: 2,
      category: 'Cena',
      ingredients: [
        '250g sirloin magro',
        '1 taza brócoli',
        '1 pimiento de cada color',
        '1 cebolla morada',
        '3 dientes de ajo',
        '2 cdas salsa de soya baja en sodio',
        '1 cda aceite de ajonjolí',
        'Jengibre fresco rallado',
      ],
      steps: [
        'Corta la carne en tiras finas contra la fibra',
        'Marina con soya, ajo y jengibre 10 min',
        'Calienta el wok a fuego muy alto',
        'Saltea la carne 2-3 min y reserva',
        'Saltea los vegetales 3 min en aceite de ajonjolí',
        'Une la carne con los vegetales y sirve',
      ],
      tip:
          'La carne magra aporta zinc y hierro hem, de mayor biodisponibilidad que el hierro vegetal.',
    ),
    RecipeCard(
      emoji: '🫐',
      name: 'Parfait de Yogurt con Granola',
      calories: 280,
      protein: 20,
      carbs: 38,
      fat: 8,
      prepTime: 5,
      portions: 1,
      category: 'Snack',
      ingredients: [
        '200g yogurt griego 0%',
        '60g granola natural sin azúcar',
        '100g arándanos frescos',
        '1 cda miel de abeja',
        '1 cda mantequilla de almendra',
        '1 cdta extracto de vainilla',
        'Semillas de calabaza',
        'Coco rallado sin azúcar',
      ],
      steps: [
        'Mezcla el yogurt con la vainilla',
        'En un vaso transparente coloca capa de yogurt',
        'Agrega granola como segunda capa',
        'Añade los arándanos frescos',
        'Repite las capas hasta el borde',
        'Termina con miel y semillas de calabaza',
      ],
      tip:
          'El yogurt griego tiene el doble de proteína que el yogurt regular gracias al proceso de colado.',
    ),
    RecipeCard(
      emoji: '🥘',
      name: 'Curry de Garbanzos con Coco',
      calories: 300,
      protein: 14,
      carbs: 38,
      fat: 12,
      prepTime: 30,
      portions: 4,
      category: 'Almuerzo',
      ingredients: [
        '400g garbanzos cocidos',
        '400ml leche de coco ligera',
        '400g tomates triturados',
        '1 cebolla',
        '4 dientes de ajo',
        '2 cdas pasta de curry rojo',
        '1 cdta cúrcuma',
        '1 cda aceite de coco',
      ],
      steps: [
        'Sofríe la cebolla y el ajo en aceite de coco',
        'Agrega la pasta de curry y la cúrcuma',
        'Incorpora los tomates y cocina 5 min',
        'Vierte la leche de coco y mezcla bien',
        'Agrega los garbanzos y cocina 15 min a fuego lento',
        'Sirve con arroz integral o pan naan',
      ],
      tip:
          'La cúrcuma tiene potentes propiedades antiinflamatorias y antioxidantes gracias a la curcumina.',
    ),
    RecipeCard(
      emoji: '🍱',
      name: 'Bowl de Atún con Arroz Integral',
      calories: 410,
      protein: 38,
      carbs: 45,
      fat: 9,
      prepTime: 15,
      portions: 2,
      category: 'Almuerzo',
      ingredients: [
        '2 latas de atún en agua',
        '200g arroz integral cocido',
        '1 pepino japonés',
        '½ aguacate',
        '2 cdas salsa ponzu',
        '1 cda mayonesa light',
        'Semillas de ajonjolí',
        'Algas nori en tiras',
      ],
      steps: [
        'Cocina el arroz integral y deja enfriar',
        'Escurre bien el atún',
        'Rebana el pepino en medias lunas',
        'Corta el aguacate en cubos',
        'Coloca el arroz en la base del bowl',
        'Dispón los ingredientes encima y agrega la salsa',
      ],
      tip:
          'El atún en agua es una de las fuentes de proteína más económicas y completas del mercado.',
    ),
    RecipeCard(
      emoji: '🫚',
      name: 'Ensalada de Pollo Caesar Saludable',
      calories: 330,
      protein: 36,
      carbs: 14,
      fat: 14,
      prepTime: 20,
      portions: 2,
      category: 'Almuerzo',
      ingredients: [
        '300g pechuga de pollo cocida',
        '1 lechuga romana grande',
        '50g queso parmesano',
        '30g croutones integrales',
        '3 cdas aderezo Caesar ligero',
        '1 limón',
        'Ajo en polvo',
        'Anchoas (opcional)',
      ],
      steps: [
        'Corta el pollo en tiras y sazónalo',
        'Cocina el pollo a la plancha hasta dorar',
        'Trocea la lechuga romana en trozos grandes',
        'Mezcla con el aderezo Caesar',
        'Agrega el pollo caliente encima',
        'Termina con parmesano y croutones',
      ],
      tip:
          'La lechuga romana tiene más del doble de vitamina K que la lechuga iceberg.',
    ),
  ];

  void generate() {
    final rand = Random();
    final shuffled = List<RecipeCard>.from(_allRecipes)..shuffle(rand);
    state = shuffled.take(10).toList();
  }
}

// ==========================================
// TIPS PROVIDER
// ==========================================
final tipsProvider =
    StateNotifierProvider<TipsNotifier, List<NutritionTip>>((ref) {
  final user = ref.watch(authProvider).user;
  return TipsNotifier(user);
});

class TipsNotifier extends StateNotifier<List<NutritionTip>> {
  TipsNotifier(UserProfile? user) : super(_buildTips(user));

  static List<NutritionTip> _buildTips(UserProfile? user) {
    final isWeightLoss =
        user?.goal.toLowerCase().contains('perder') == true ||
            user?.goal.toLowerCase().contains('pérdida') == true;
    final isMuscleGain =
        user?.goal.toLowerCase().contains('ganar') == true ||
            user?.goal.toLowerCase().contains('músculo') == true;
    final userWeight = user?.weight ?? 0;

    final tips = [
      // HIDRATACIÓN
      NutritionTip(
        emoji: '💧',
        title: 'Hidratación al despertar',
        description:
            'Bebe un vaso de agua (300ml) inmediatamente al despertar. Tu cuerpo se deshidrata durante el sueño y reactivar el metabolismo con agua puede aumentar tu quema de calorías hasta un 30% en la siguiente hora.',
        category: 'Hidratación',
        color: Colors.lightBlue,
      ),
      NutritionTip(
        emoji: '🫗',
        title: 'Regla del vaso antes de comer',
        description:
            'Bebe un vaso de agua 20-30 minutos antes de cada comida. Estudios demuestran que reduce la ingesta calórica en un 13% y mejora la digestión al preparar el sistema digestivo.',
        category: 'Hidratación',
        color: Colors.blue,
      ),
      // PROTEÍNA
      NutritionTip(
        emoji: '💪',
        title: 'Proteína en el desayuno',
        description:
            'Incluir al menos 25-30g de proteína en el desayuno reduce significativamente el hambre durante el día. Prioriza huevos, yogurt griego o batido de proteína para comenzar el día.',
        category: 'Proteínas',
        color: Colors.deepPurple,
      ),
      NutritionTip(
        emoji: '🥩',
        title: 'Distribuye tu proteína',
        description:
            'Tu cuerpo absorbe mejor la proteína en 4-5 dosis de 25-40g durante el día. ${userWeight > 0 ? "Con tu peso de ${userWeight.toStringAsFixed(0)} lb, busca consumir ${(userWeight * 0.8).round()}g de proteína total diaria." : "Distribuye tu meta proteica entre tus comidas principales."}',
        category: 'Proteínas',
        color: Colors.purple,
      ),
      // COMIDAS
      NutritionTip(
        emoji: '🕐',
        title: 'Horario consistente de comidas',
        description:
            'Comer a horas fijas entrena tu metabolismo y regula las hormonas del hambre (grelina y leptina). Tu cuerpo anticipa la comida y optimiza la digestión cuando hay un patrón establecido.',
        category: 'Hábitos',
        color: Colors.orange,
      ),
      NutritionTip(
        emoji: '🥗',
        title: 'Llena la mitad del plato con vegetales',
        description:
            'La regla del plato saludable indica que ½ debe ser vegetales, ¼ proteína y ¼ carbohidratos complejos. Los vegetales aportan fibra, vitaminas y minerales con muy pocas calorías.',
        category: 'Alimentación',
        color: Colors.green,
      ),
      NutritionTip(
        emoji: '🍽️',
        title: 'Come lento y mastica bien',
        description:
            'La señal de saciedad tarda 20 minutos en llegar al cerebro. Comer despacio y masticar 20-30 veces por bocado mejora la digestión, reduce la ingesta calórica y aumenta la absorción de nutrientes.',
        category: 'Hábitos',
        color: Colors.teal,
      ),
      // ESPECÍFICOS DEL OBJETIVO
      if (isWeightLoss) ...[
        NutritionTip(
          emoji: '🔥',
          title: 'Déficit calórico sostenible',
          description:
              'Un déficit de 300-500 kcal/día produce una pérdida de 0.5-1 lb por semana sin perder masa muscular. Déficits mayores provocan pérdida de músculo y rebote. La paciencia es tu mejor herramienta.',
          category: 'Pérdida de peso',
          color: Colors.red,
        ),
        NutritionTip(
          emoji: '🌙',
          title: 'Cierra la cocina a las 8pm',
          description:
              'Terminar de comer 2-3 horas antes de dormir mejora la calidad del sueño y evita el almacenamiento de grasa nocturno. Si tienes hambre, elige un snack proteico pequeño como 100g de queso cottage.',
          category: 'Pérdida de peso',
          color: Colors.indigo,
        ),
      ],
      if (isMuscleGain) ...[
        NutritionTip(
          emoji: '📈',
          title: 'Superávit calórico controlado',
          description:
              'Para ganar músculo de calidad necesitas un superávit de 250-350 kcal/día. Más que eso genera grasa innecesaria. La clave es la consistencia y el entrenamiento progresivo combinado.',
          category: 'Ganancia muscular',
          color: Colors.teal,
        ),
        NutritionTip(
          emoji: '⚡',
          title: 'Carbohidratos pre-entrenamiento',
          description:
              'Consume 30-60g de carbohidratos complejos (avena, plátano, arroz) 1 hora antes de entrenar. Son el combustible principal del músculo y mejoran el rendimiento hasta en un 20% en sesiones de fuerza.',
          category: 'Ganancia muscular',
          color: Colors.amber,
        ),
      ],
      // SUEÑO Y RECUPERACIÓN
      NutritionTip(
        emoji: '😴',
        title: 'El sueño es nutrición',
        description:
            'Dormir menos de 7 horas aumenta el cortisol (hormona del estrés), dispara la grelina (hambre) y reduce la leptina (saciedad). Priorizar 7-9 horas de sueño puede ser tan importante como tu dieta.',
        category: 'Estilo de vida',
        color: Colors.indigo,
      ),
      NutritionTip(
        emoji: '🧘',
        title: 'Gestión del estrés y alimentación',
        description:
            'El estrés crónico eleva el cortisol que promueve el almacenamiento de grasa abdominal. Técnicas como respiración profunda por 5 minutos antes de comer reducen las comidas emocionales.',
        category: 'Estilo de vida',
        color: Colors.pink,
      ),
      // ALIMENTOS CLAVE
      NutritionTip(
        emoji: '🫐',
        title: 'Poder de los frutos rojos',
        description:
            'Los arándanos, fresas y frambuesas tienen el mayor contenido de antioxidantes de todas las frutas. Combaten el estrés oxidativo, mejoran la memoria y solo aportan 50-60 kcal por 100g.',
        category: 'Superalimentos',
        color: Colors.purple,
      ),
      NutritionTip(
        emoji: '🥑',
        title: 'Grasas saludables del aguacate',
        description:
            'El aguacate contiene ácido oleico (igual que el aceite de oliva), que activa genes que reducen la inflamación. Sus grasas monoinsaturadas mejoran la absorción de vitaminas A, D, E y K.',
        category: 'Superalimentos',
        color: Colors.green,
      ),
      NutritionTip(
        emoji: '🐟',
        title: 'Omega-3: tu aliado diario',
        description:
            'El pescado azul (salmón, sardinas, trucha) 2-3 veces por semana aporta omega-3 EPA y DHA que reducen triglicéridos, mejoran el ánimo y protegen el corazón con potencia anti-inflamatoria.',
        category: 'Grasas saludables',
        color: Colors.cyan,
      ),
      // FIBRA Y DIGESTIÓN
      NutritionTip(
        emoji: '🌱',
        title: 'Meta de 25-38g de fibra diaria',
        description:
            'La fibra alimenta las bacterias beneficiosas del intestino, controla el azúcar en sangre y produce saciedad. Incluye legumbres, avena, vegetales y frutas con cáscara en tu dieta diaria.',
        category: 'Digestión',
        color: Colors.green,
      ),
      NutritionTip(
        emoji: '🦠',
        title: 'Cuida tu microbioma',
        description:
            'El 70% de tu sistema inmune está en el intestino. Consume alimentos fermentados (yogurt, kéfir, chucrut) y prebióticos (ajo, cebolla, plátano verde) regularmente para mantener una flora intestinal diversa.',
        category: 'Digestión',
        color: Colors.teal,
      ),
      // AZÚCAR Y PROCESADOS
      NutritionTip(
        emoji: '🚫',
        title: 'Reduce el azúcar añadido',
        description:
            'La OMS recomienda no superar 25g (6 cdtas) de azúcar añadido al día. Lee etiquetas y busca palabras como "jarabe de maíz", "dextrosa", "maltosa". Los ultraprocesados son su mayor fuente oculta.',
        category: 'Nutrición',
        color: Colors.red,
      ),
      NutritionTip(
        emoji: '📦',
        title: 'La regla de los 5 ingredientes',
        description:
            'Si un producto tiene más de 5 ingredientes o contiene palabras que no puedes pronunciar, probablemente es ultraprocesado. Opta por alimentos con ingredientes simples y reconocibles.',
        category: 'Nutrición',
        color: Colors.orange,
      ),
      // MEAL PREP
      NutritionTip(
        emoji: '📅',
        title: 'Meal prep dominical',
        description:
            'Dedicar 2 horas el domingo a preparar proteínas, granos y vegetales cocidos reduce las probabilidades de elegir alimentos poco saludables en un 80%. La preparación es la clave del éxito nutricional.',
        category: 'Planificación',
        color: Colors.blue,
      ),
      NutritionTip(
        emoji: '🥡',
        title: 'Snacks saludables estratégicos',
        description:
            'Tener snacks pre-portados y listos (frutos secos, yogurt griego, huevos cocidos) evita decisiones impulsivas cuando el hambre ataca. El hambre extrema es el mayor saboteador de la dieta.',
        category: 'Planificación',
        color: Colors.amber,
      ),
      // ADICIONALES
      NutritionTip(
        emoji: '☀️',
        title: 'Vitamina D y metabolismo',
        description:
            'El 40% de la población tiene deficiencia de vitamina D, asociada a mayor acumulación de grasa, menor masa muscular y bajo estado de ánimo. 15-20 min de sol diario o suplementación pueden marcar la diferencia.',
        category: 'Micronutrientes',
        color: Colors.yellow,
      ),
      NutritionTip(
        emoji: '🧂',
        title: 'Control inteligente del sodio',
        description:
            'El exceso de sodio produce retención de líquidos y eleva la presión arterial. La meta es menos de 2,300mg/día. Cocina en casa, usa hierbas en lugar de sal y enjuaga las conservas en lata.',
        category: 'Micronutrientes',
        color: Colors.grey,
      ),
      NutritionTip(
        emoji: '🏃',
        title: 'Caminar 10 min después de comer',
        description:
            'Una caminata ligera de 10 minutos después de las comidas principales reduce el pico de glucosa en sangre hasta en un 30% y mejora la sensibilidad a la insulina de forma inmediata.',
        category: 'Actividad',
        color: Colors.green,
      ),
      NutritionTip(
        emoji: '🎯',
        title: 'Progreso, no perfección',
        description:
            'Un 80% de adherencia a tu plan es suficiente para ver resultados. El 20% de flexibilidad evita la mentalidad "todo o nada" que lleva al abandono. La consistencia a largo plazo siempre supera la perfección temporal.',
        category: 'Mentalidad',
        color: Colors.pink,
      ),
    ];

    return tips;
  }

  void toggleFavorite(int index) {
    final updated = List<NutritionTip>.from(state);
    updated[index] = NutritionTip(
      emoji: state[index].emoji,
      title: state[index].title,
      description: state[index].description,
      category: state[index].category,
      color: state[index].color,
      isFavorite: !state[index].isFavorite,
    );
    state = updated;
  }
}

// ==========================================
// MAIN SCREEN
// ==========================================
class AIChatScreen extends ConsumerStatefulWidget {
  const AIChatScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends ConsumerState<AIChatScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _buildUserContext() {
    final computed = ref.read(computedProvider);
    final targets = ref.read(dailyTargetsProvider);
    final user = ref.read(authProvider).user;
    final meals = ref.read(dailyMealsProvider);

    final buf = StringBuffer();
    buf.writeln(
        'Calorías: ${computed.currentCalories}/${targets.targetCalories} kcal');
    buf.writeln(
        'Proteína: ${computed.currentProtein.round()}/${targets.targetProtein.round()}g');
    buf.writeln(
        'Carbs: ${computed.currentCarbs.round()}/${targets.targetCarbs.round()}g');
    buf.writeln(
        'Grasas: ${computed.currentFat.round()}/${targets.targetFat.round()}g');
    buf.writeln(
        'Hidratación: ${computed.currentHydrationMl.round()}/${computed.targetHydrationMl.round()} ml');
    buf.writeln('Comidas registradas: ${computed.mealCount}');
    buf.writeln(
        'Progreso diario: ${(computed.dailyProgress(targets) * 100).round()}%');

    if (user != null) {
      buf.writeln('Objetivo: ${user.goal}');
      buf.writeln(
          'Peso: ${user.weight} lb, Altura: ${user.heightDisplay}, Edad: ${user.age}');
      buf.writeln(
          'IMC: ${NutritionCalculator.getIMC(user).toStringAsFixed(1)}');
      if (user.dietaryPreferences.isNotEmpty) {
        buf.writeln('Restricciones: ${user.dietaryPreferences.join(", ")}');
      }
    }

    if (meals.isNotEmpty) {
      buf.writeln('\nComidas de hoy:');
      for (var m in meals) {
        buf.writeln(
            '- ${m.food.name} (${m.quantityGrams.round()}g, ${m.scaledCalories} kcal)');
      }
    }

    return buf.toString();
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty || _isSending) return;

    final chatNotifier = ref.read(chatProvider.notifier);
    final gemini = ref.read(geminiServiceProvider);

    chatNotifier.addMessage(
        ChatMessage(text: text, isUser: true, timestamp: DateTime.now()));
    _controller.clear();
    _scrollToBottom();

    chatNotifier.addMessage(ChatMessage(
        text: '...', isUser: false, timestamp: DateTime.now(), isLoading: true));
    _scrollToBottom();

    setState(() => _isSending = true);

    final context = _buildUserContext();
    final response = await gemini.sendMessage(text, userContext: context);

    chatNotifier.removeLastLoading();
    chatNotifier.addMessage(
        ChatMessage(text: response, isUser: false, timestamp: DateTime.now()));

    setState(() => _isSending = false);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // --- HEADER ---
            _buildHeader(context, isDark),

            // --- TABS ---
            Container(
              color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: theme.colorScheme.primary,
                unselectedLabelColor:
                    theme.colorScheme.onSurface.withOpacity(0.4),
                indicatorColor: theme.colorScheme.primary,
                indicatorWeight: 3,
                labelStyle: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.bold),
                tabs: const [
                  Tab(icon: Icon(Icons.chat_bubble_outline, size: 18), text: 'Chat'),
                  Tab(icon: Icon(Icons.restaurant_menu, size: 18), text: 'Recetas'),
                  Tab(icon: Icon(Icons.bar_chart_rounded, size: 18), text: 'Mi Día'),
                  Tab(icon: Icon(Icons.lightbulb_outline, size: 18), text: 'Tips'),
                ],
              ),
            ),

            // --- TAB CONTENT ---
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildChatTab(context, isDark),
                  _buildRecipesTab(context, isDark),
                  _buildDailySummaryTab(context, isDark),
                  _buildTipsTab(context, isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────
  // HEADER
  // ──────────────────────────────────────────
  Widget _buildHeader(BuildContext context, bool isDark) {
    final theme = Theme.of(context);
    final user = ref.watch(authProvider).user;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.primary.withOpacity(0.85),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.psychology_alt_rounded,
                color: Colors.white, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'NutriBot',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                          color: Color(0xFF4ADE80),
                          shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      user != null
                          ? 'Hola, ${user.name.split(' ').first}'
                          : 'Asistente nutricional IA',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded,
                color: Colors.white70, size: 22),
            onPressed: () {
              ref.read(geminiServiceProvider).resetChat();
              ref.read(chatProvider.notifier).addMessage(ChatMessage(
                    text: '🔄 Chat reiniciado. ¿En qué puedo ayudarte?',
                    isUser: false,
                    timestamp: DateTime.now(),
                  ));
            },
            tooltip: 'Reiniciar chat',
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────
  // TAB 1: CHAT
  // ──────────────────────────────────────────
  Widget _buildChatTab(BuildContext context, bool isDark) {
    final messages = ref.watch(chatProvider);
    return Column(
      children: [
        Expanded(
          child: Container(
            color:
                isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF5F5F7),
            child: ListView.builder(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return _buildMessageBubble(context, messages[index], isDark);
              },
            ),
          ),
        ),
        _buildQuickActions(context, isDark),
        _buildInputBar(context, isDark),
      ],
    );
  }

  Widget _buildMessageBubble(
      BuildContext context, ChatMessage message, bool isDark) {
    final theme = Theme.of(context);

    if (message.isLoading) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12, right: 60),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTypingDot(0),
              const SizedBox(width: 4),
              _buildTypingDot(1),
              const SizedBox(width: 4),
              _buildTypingDot(2),
            ],
          ),
        ),
      );
    }

    return Align(
      alignment:
          message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          bottom: 12,
          left: message.isUser ? 60 : 0,
          right: message.isUser ? 0 : 60,
        ),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: message.isUser
              ? theme.colorScheme.primary
              : (isDark ? const Color(0xFF1E1E1E) : Colors.white),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(message.isUser ? 16 : 4),
            topRight: Radius.circular(message.isUser ? 4 : 16),
            bottomLeft: const Radius.circular(16),
            bottomRight: const Radius.circular(16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFormattedText(
              message.text,
              message.isUser
                  ? Colors.white
                  : theme.colorScheme.onSurface,
            ),
            const SizedBox(height: 6),
            Text(
              '${message.timestamp.hour.toString().padLeft(2, '0')}:${message.timestamp.minute.toString().padLeft(2, '0')}',
              style: TextStyle(
                fontSize: 10,
                color: message.isUser
                    ? Colors.white.withOpacity(0.7)
                    : theme.colorScheme.onSurface.withOpacity(0.3),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormattedText(String text, Color baseColor) {
    final spans = <TextSpan>[];
    final regex = RegExp(r'\*\*(.*?)\*\*');
    int lastEnd = 0;

    for (final match in regex.allMatches(text)) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: text.substring(lastEnd, match.start)));
      }
      spans.add(TextSpan(
        text: match.group(1),
        style: const TextStyle(fontWeight: FontWeight.bold),
      ));
      lastEnd = match.end;
    }
    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd)));
    }

    return RichText(
      text: TextSpan(
        style: TextStyle(color: baseColor, fontSize: 14, height: 1.5),
        children: spans,
      ),
    );
  }

  Widget _buildTypingDot(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.3, end: 1.0),
      duration: Duration(milliseconds: 600 + (index * 200)),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color:
                Theme.of(context).colorScheme.primary.withOpacity(value),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }

  Widget _buildQuickActions(BuildContext context, bool isDark) {
    final theme = Theme.of(context);
    final actions = [
      {
        'icon': '📊',
        'label': 'Mi resumen',
        'query': 'Dame un resumen y análisis de mi día nutricional de hoy'
      },
      {
        'icon': '🍳',
        'label': 'Receta rápida',
        'query':
            'Dame una receta alta en proteína adaptada a mi objetivo: ${ref.read(authProvider).user?.goal}'
      },
      {
        'icon': '💡',
        'label': 'Consejo',
        'query':
            '¿Qué consejo nutricional me das basado en mi progreso de hoy?'
      },
      {
        'icon': '🎯',
        'label': 'Mi plan',
        'query':
            'Analiza mi perfil y dime qué debo comer para cumplir mi objetivo de ${ref.read(authProvider).user?.goal}'
      },
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: actions.map((a) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ActionChip(
                avatar: Text(a['icon']!,
                    style: const TextStyle(fontSize: 16)),
                label: Text(a['label']!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    )),
                backgroundColor:
                    isDark ? const Color(0xFF1E1E1E) : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                      color: theme.colorScheme.primary.withOpacity(0.2)),
                ),
                onPressed: () => _sendMessage(a['query']!),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildInputBar(BuildContext context, bool isDark) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.send,
              onSubmitted: _sendMessage,
              decoration: InputDecoration(
                hintText: 'Pregúntame algo personalizado...',
                hintStyle: TextStyle(
                    color: theme.colorScheme.onSurface.withOpacity(0.3)),
                filled: true,
                fillColor: isDark
                    ? const Color(0xFF2A2A2A)
                    : const Color(0xFFF0F0F2),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.primary.withOpacity(0.8)
                ],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: IconButton(
              onPressed:
                  _isSending ? null : () => _sendMessage(_controller.text),
              icon: Icon(
                _isSending ? Icons.hourglass_top : Icons.send_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────
  // TAB 2: RECETAS ALEATORIAS
  // ──────────────────────────────────────────
  Widget _buildRecipesTab(BuildContext context, bool isDark) {
    final theme = Theme.of(context);
    final recipes = ref.watch(recipesProvider);
    final user = ref.watch(authProvider).user;

    return Column(
      children: [
        // Banner del objetivo
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.colorScheme.primary.withOpacity(0.15),
                theme.colorScheme.primary.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: theme.colorScheme.primary.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              Icon(Icons.auto_awesome_rounded,
                  color: theme.colorScheme.primary, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '10 Recetas para ti',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                          fontSize: 14),
                    ),
                    Text(
                      user != null
                          ? 'Adaptadas a tu objetivo: ${user.goal}'
                          : 'Generadas para tu perfil nutricional',
                      style: TextStyle(
                          fontSize: 11,
                          color:
                              theme.colorScheme.onSurface.withOpacity(0.6)),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () =>
                    ref.read(recipesProvider.notifier).generate(),
                icon: const Icon(Icons.shuffle_rounded, size: 16),
                label: const Text('Generar', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: recipes.length,
            itemBuilder: (context, index) {
              return _buildRecipeItem(context, recipes[index], index, isDark);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRecipeItem(BuildContext context, RecipeCard recipe,
      int index, bool isDark) {
    final theme = Theme.of(context);
    final categoryColors = {
      'Desayuno': Colors.orange,
      'Almuerzo': Colors.green,
      'Cena': Colors.indigo,
      'Snack': Colors.pink,
    };
    final color =
        categoryColors[recipe.category] ?? theme.colorScheme.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 3))
        ],
      ),
      child: Theme(
        data: Theme.of(context)
            .copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child:
                  Text(recipe.emoji, style: const TextStyle(fontSize: 24)),
            ),
          ),
          title: Text(
            recipe.name,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          subtitle: Row(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 4, right: 6),
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(recipe.category,
                    style: TextStyle(
                        fontSize: 10,
                        color: color,
                        fontWeight: FontWeight.bold)),
              ),
              Text('${recipe.prepTime} min • ${recipe.portions} porcs.',
                  style: TextStyle(
                      fontSize: 11,
                      color: theme.colorScheme.onSurface.withOpacity(0.5))),
            ],
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Macros row
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _macroChip('🔥', '${recipe.calories}', 'kcal',
                            Colors.red),
                        _macroChip('💪', '${recipe.protein}g', 'Prot',
                            Colors.blue),
                        _macroChip('🌾', '${recipe.carbs}g', 'Carbs',
                            Colors.green),
                        _macroChip('🥑', '${recipe.fat}g', 'Grasas',
                            Colors.orange),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _sectionLabel('📝 Ingredientes'),
                  const SizedBox(height: 6),
                  ...recipe.ingredients.map((ing) => Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Row(
                          children: [
                            Icon(Icons.fiber_manual_record,
                                size: 6,
                                color: theme.colorScheme.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(ing,
                                  style: const TextStyle(fontSize: 13)),
                            ),
                          ],
                        ),
                      )),
                  const SizedBox(height: 12),
                  _sectionLabel('👨‍🍳 Preparación'),
                  const SizedBox(height: 6),
                  ...recipe.steps.asMap().entries.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              margin:
                                  const EdgeInsets.only(right: 8, top: 1),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Center(
                                child: Text(
                                  '${e.key + 1}',
                                  style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: color),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(e.value,
                                  style: const TextStyle(
                                      fontSize: 13, height: 1.4)),
                            ),
                          ],
                        ),
                      )),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: Colors.amber.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Text('💡',
                            style: TextStyle(fontSize: 14)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(recipe.tip,
                              style: const TextStyle(
                                  fontSize: 12, height: 1.4)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _macroChip(
      String emoji, String value, String label, Color color) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 16)),
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.bold, fontSize: 13, color: color)),
        Text(label,
            style: const TextStyle(
                fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  Widget _sectionLabel(String text) {
    return Text(text,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13));
  }

  // ──────────────────────────────────────────
  // TAB 3: RESUMEN DIARIO EN TIEMPO REAL
  // ──────────────────────────────────────────
  Widget _buildDailySummaryTab(BuildContext context, bool isDark) {
    final theme = Theme.of(context);
    final computed = ref.watch(computedProvider);
    final targets = ref.watch(dailyTargetsProvider);
    final user = ref.watch(authProvider).user;
    final meals = ref.watch(dailyMealsProvider);
    final streak = ref.watch(streakProvider);

    final progress = computed.dailyProgress(targets);
    final percent = (progress * 100).round();

    final now = DateTime.now();
    final hour = now.hour;
    String mealPeriod;
    if (hour < 11) {
      mealPeriod = '🌅 Buenos días';
    } else if (hour < 14) {
      mealPeriod = '☀️ Hora del almuerzo';
    } else if (hour < 19) {
      mealPeriod = '🌤️ Tarde';
    } else {
      mealPeriod = '🌙 Noche';
    }

    Color progressColor;
    String progressLabel;
    if (progress >= 0.9) {
      progressColor = Colors.green;
      progressLabel = '¡Excelente! Meta cumplida 🏆';
    } else if (progress >= 0.6) {
      progressColor = theme.colorScheme.primary;
      progressLabel = 'Buen progreso, ¡sigue así!';
    } else if (progress >= 0.3) {
      progressColor = Colors.orange;
      progressLabel = 'Puedes mejorar hoy 💪';
    } else {
      progressColor = Colors.red;
      progressLabel = 'Empieza a registrar comidas';
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Time greeting
          Row(
            children: [
              Text(mealPeriod,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.whatshot_rounded,
                        color: Colors.orange, size: 16),
                    const SizedBox(width: 4),
                    Text('$streak días',
                        style: const TextStyle(
                            color: Colors.orange,
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Progress hero card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  progressColor.withOpacity(0.85),
                  progressColor.withOpacity(0.6),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                    color: progressColor.withOpacity(0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6))
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Progreso del día',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 13)),
                          Text('$percent%',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 48,
                                  fontWeight: FontWeight.w900)),
                          Text(progressLabel,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 8,
                        backgroundColor: Colors.white24,
                        valueColor: const AlwaysStoppedAnimation(Colors.white),
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.white24,
                    valueColor:
                        const AlwaysStoppedAnimation(Colors.white),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Macros grid
          _summarySection('📊 Macronutrientes del día'),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.0,
            children: [
              _macroSummaryCard('🔥 Calorías', computed.currentCalories,
                  targets.targetCalories, 'kcal', Colors.red, isDark),
              _macroSummaryCard('💪 Proteína',
                  computed.currentProtein.round(),
                  targets.targetProtein.round(), 'g', Colors.blue, isDark),
              _macroSummaryCard('🌾 Carbs', computed.currentCarbs.round(),
                  targets.targetCarbs.round(), 'g', Colors.green, isDark),
              _macroSummaryCard('🥑 Grasas', computed.currentFat.round(),
                  targets.targetFat.round(), 'g', Colors.orange, isDark),
            ],
          ),
          const SizedBox(height: 16),

          // Hydration
          _summarySection('💧 Hidratación'),
          const SizedBox(height: 10),
          _hydrationSummaryCard(computed, isDark),
          const SizedBox(height: 16),

          // User profile snapshot
          if (user != null) ...[
            _summarySection('👤 Tu perfil nutricional'),
            const SizedBox(height: 10),
            _profileSnapshotCard(user, isDark),
            const SizedBox(height: 16),
          ],

          // Today's meals
          _summarySection(
              '🍽️ Comidas registradas hoy (${meals.length})'),
          const SizedBox(height: 10),
          if (meals.isEmpty)
            _emptyMealsCard(isDark)
          else
            ...meals.asMap().entries.map((e) =>
                _mealLogItem(context, e.value, e.key, isDark)),

          const SizedBox(height: 16),

          // AI Insight button
          _buildDaySummaryButton(context, isDark),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _summarySection(String title) {
    return Text(title,
        style: const TextStyle(
            fontWeight: FontWeight.bold, fontSize: 15));
  }

  Widget _macroSummaryCard(String label, num current, num target,
      String unit, Color color, bool isDark) {
    final progress =
        target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 11, fontWeight: FontWeight.bold)),
          Text('$current/$target $unit',
              style: TextStyle(
                  fontSize: 11, color: color, fontWeight: FontWeight.bold)),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress as double,
              backgroundColor: color.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _hydrationSummaryCard(ComputedTotals computed, bool isDark) {
    final progress = computed.targetHydrationMl > 0
        ? (computed.currentHydrationMl / computed.targetHydrationMl)
            .clamp(0.0, 1.0)
        : 0.0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.water_drop_rounded,
              color: Colors.lightBlue, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${computed.currentHydrationMl.round()} / ${computed.targetHydrationMl.round()} ml',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.lightBlue.withOpacity(0.1),
                    valueColor:
                        const AlwaysStoppedAnimation(Colors.lightBlue),
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('${(progress * 100).round()}%',
              style: const TextStyle(
                  color: Colors.lightBlue,
                  fontWeight: FontWeight.bold,
                  fontSize: 16)),
        ],
      ),
    );
  }

  Widget _profileSnapshotCard(UserProfile user, bool isDark) {
    final imc = NutritionCalculator.getIMC(user);
    final imcClass = NutritionCalculator.getIMCClassification(imc);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _profileStat(
                  '${user.weight.toStringAsFixed(1)} lb', 'Peso'),
              _profileStat(user.heightDisplay, 'Talla'),
              _profileStat('${user.age} años', 'Edad'),
              _profileStat(imc.toStringAsFixed(1), 'IMC'),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '🎯 Objetivo: ${user.goal} • $imcClass',
              style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileStat(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 14)),
        Text(label,
            style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  Widget _mealLogItem(
      BuildContext context, ConsumedFood meal, int index, bool isDark) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text('${index + 1}',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                      fontSize: 14)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meal.food.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13)),
                Text(
                    '${meal.quantityGrams.round()}g • P: ${meal.scaledProtein.round()}g  C: ${meal.scaledCarbs.round()}g  G: ${meal.scaledFat.round()}g',
                    style: const TextStyle(
                        fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('${meal.scaledCalories} kcal',
                style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _emptyMealsCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        children: [
          Text('🍽️', style: TextStyle(fontSize: 36)),
          SizedBox(height: 8),
          Text('Aún no hay comidas registradas hoy',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 4),
          Text('Ve a "Comidas" para registrar tu primer alimento',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildDaySummaryButton(BuildContext context, bool isDark) {
    final theme = Theme.of(context);
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          _tabController.animateTo(0);
          Future.delayed(const Duration(milliseconds: 300), () {
            _sendMessage(
                'Dame un análisis completo y personalizado de mi día nutricional con recomendaciones para mejorar.');
          });
        },
        icon: const Icon(Icons.auto_awesome_rounded, size: 18),
        label: const Text('Analizar mi día con IA',
            style: TextStyle(fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────
  // TAB 4: TIPS PERSONALIZADOS
  // ──────────────────────────────────────────
  Widget _buildTipsTab(BuildContext context, bool isDark) {
    final theme = Theme.of(context);
    final tips = ref.watch(tipsProvider);
    final user = ref.watch(authProvider).user;

    // Unique categories
    final categories = ['Todos', ...tips.map((t) => t.category).toSet()];

    return DefaultTabController(
      length: 1,
      child: StatefulBuilder(
        builder: (context, setStateLocal) {
          String selectedCat = 'Todos';
          return StatefulBuilder(
            builder: (context, setStateInner) {
              final filtered = selectedCat == 'Todos'
                  ? tips
                  : tips.where((t) => t.category == selectedCat).toList();

              return Column(
                children: [
                  // Header
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.amber.withOpacity(0.15),
                          Colors.orange.withOpacity(0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: Colors.amber.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Text('💡',
                            style: TextStyle(fontSize: 24)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${tips.length} Tips Personalizados',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14),
                              ),
                              Text(
                                user != null
                                    ? 'Para: ${user.goal} • ${user.activityLevel}'
                                    : 'Consejos para mejorar tus hábitos',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: theme.colorScheme.onSurface
                                        .withOpacity(0.6)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Category filter
                  SizedBox(
                    height: 38,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding:
                          const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: categories.length,
                      itemBuilder: (context, i) {
                        final cat = categories[i];
                        final isSelected = selectedCat == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () =>
                                setStateInner(() => selectedCat = cat),
                            child: AnimatedContainer(
                              duration:
                                  const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? theme.colorScheme.primary
                                    : (isDark
                                        ? const Color(0xFF1A1A1A)
                                        : Colors.white),
                                borderRadius:
                                    BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected
                                      ? theme.colorScheme.primary
                                      : Colors.grey.withOpacity(0.2),
                                ),
                              ),
                              child: Text(
                                cat,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : theme.colorScheme.onSurface
                                          .withOpacity(0.7),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Tips list
                  Expanded(
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        // Find the original index for toggling
                        final tipIndex = tips.indexOf(filtered[i]);
                        return _buildTipCard(
                            context, filtered[i], tipIndex, isDark);
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildTipCard(
      BuildContext context, NutritionTip tip, int index, bool isDark) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 3))
        ],
        border: tip.isFavorite
            ? Border.all(
                color: Colors.amber.withOpacity(0.5), width: 1.5)
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Emoji
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: tip.color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(tip.emoji,
                    style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 12),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          tip.title,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => ref
                            .read(tipsProvider.notifier)
                            .toggleFavorite(index),
                        child: Icon(
                          tip.isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: tip.isFavorite
                              ? Colors.red
                              : Colors.grey,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: tip.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      tip.category,
                      style: TextStyle(
                          fontSize: 10,
                          color: tip.color,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tip.description,
                    style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                        height: 1.5),
                  ),
                  const SizedBox(height: 8),
                  // Ask NutriBot button
                  GestureDetector(
                    onTap: () {
                      _tabController.animateTo(0);
                      Future.delayed(const Duration(milliseconds: 300), () {
                        _sendMessage(
                            'Explícame más sobre: "${tip.title}" y cómo aplicarlo a mi objetivo de ${ref.read(authProvider).user?.goal ?? "mi plan"}');
                      });
                    },
                    child: Row(
                      children: [
                        Icon(Icons.chat_bubble_outline_rounded,
                            size: 13,
                            color: theme.colorScheme.primary),
                        const SizedBox(width: 4),
                        Text(
                          'Preguntar a NutriBot',
                          style: TextStyle(
                              fontSize: 11,
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
