import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Gemini API Service
/// Set your API key here or via environment variable
class GeminiService {
  static const String _defaultApiKey = 'YOUR_GEMINI_API_KEY'; // Replace with real key
  
  GenerativeModel? _model;
  ChatSession? _chatSession;

  bool get isConfigured => _defaultApiKey != 'YOUR_GEMINI_API_KEY' && _defaultApiKey.isNotEmpty;

  void initialize({String? apiKey}) {
    final key = apiKey ?? _defaultApiKey;
    if (key == 'YOUR_GEMINI_API_KEY' || key.isEmpty) return;
    
    _model = GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: key,
      generationConfig: GenerationConfig(
        temperature: 0.7,
        maxOutputTokens: 2048,
      ),
      systemInstruction: Content.text('''
Eres un asistente nutricional profesional llamado "NutriBot". 
Responde siempre en español.
Cuando te pidan una receta, responde en este formato exacto:

🍽️ **[Nombre del Platillo]**

⏱️ Tiempo: [X minutos]
🍽️ Porciones: [X]
🔥 Calorías: [X kcal por porción]
💪 Proteínas: [Xg]
🌾 Carbohidratos: [Xg]
🥑 Grasas: [Xg]

📝 **Ingredientes:**
- [ingrediente 1]
- [ingrediente 2]
...

👨‍🍳 **Preparación:**
1. [paso 1]
2. [paso 2]
...

💡 **Tip nutricional:** [consejo breve]

Cuando te pregunten sobre el estado nutricional del usuario, analiza los datos proporcionados y da consejos personalizados como un coach motivador pero profesional. No seas agresivo, sé constructivo.
'''),
    );
  }

  Future<String> sendMessage(String message, {String? userContext}) async {
    if (_model == null) {
      return _generateOfflineResponse(message, userContext);
    }

    try {
      _chatSession ??= _model!.startChat();
      
      final fullMessage = userContext != null 
          ? 'Contexto del usuario: $userContext\n\nPregunta: $message'
          : message;
          
      final response = await _chatSession!.sendMessage(Content.text(fullMessage));
      return response.text ?? 'No pude generar una respuesta. Intenta de nuevo.';
    } catch (e) {
      return _generateOfflineResponse(message, userContext);
    }
  }

  void resetChat() {
    _chatSession = null;
  }

  /// Fallback responses when API is not configured or fails
  String _generateOfflineResponse(String message, String? userContext) {
    final msg = message.toLowerCase();
    
    if (msg.contains('receta') || msg.contains('preparar') || msg.contains('cocinar')) {
      return _getRecipeResponse(msg);
    }
    
    if (msg.contains('resumen') || msg.contains('día') || msg.contains('progreso')) {
      return _getDaySummaryResponse(userContext);
    }
    
    if (msg.contains('proteína') || msg.contains('proteina')) {
      return '💪 **Consejo de Proteína**\n\nPara alcanzar tu meta de proteína, considera estas fuentes:\n\n'
          '• Pechuga de pollo (31g/100g)\n'
          '• Atún en lata (25g/100g)\n'
          '• Huevos (6g por huevo)\n'
          '• Yogurt griego (10g/100g)\n'
          '• Lentejas (9g/100g)\n\n'
          '💡 **Tip:** Distribuye tu proteína en 3-4 comidas para mejor absorción.';
    }
    
    if (msg.contains('perder') || msg.contains('bajar') || msg.contains('peso')) {
      return '🔥 **Consejos para Pérdida de Peso**\n\n'
          '1. Mantén un déficit calórico de 300-500 kcal\n'
          '2. Prioriza proteínas para preservar músculo\n'
          '3. Come verduras en cada comida\n'
          '4. Bebe 2-3 litros de agua al día\n'
          '5. Duerme 7-8 horas\n\n'
          '💡 **Tip:** La pérdida saludable es 0.5-1 kg por semana.';
    }

    if (msg.contains('ganar') || msg.contains('músculo') || msg.contains('musculo')) {
      return '💪 **Consejos para Ganancia Muscular**\n\n'
          '1. Superávit calórico de 300-500 kcal\n'
          '2. Consume 1.8-2.2g de proteína por kg\n'
          '3. Entrena con progresión de carga\n'
          '4. Descansa 48h entre grupos musculares\n'
          '5. Come carbohidratos complejos pre-entrenamiento\n\n'
          '💡 **Tip:** La ganancia muscular limpia es 0.25-0.5 kg por semana.';
    }

    return '¡Hola! Soy NutriBot, tu asistente nutricional 🥦\n\n'
        'Puedo ayudarte con:\n'
        '• 🍳 Recetas saludables\n'
        '• 📊 Análisis de tu día\n'
        '• 💡 Consejos personalizados\n'
        '• 🏋️ Tips de nutrición deportiva\n\n'
        'Prueba preguntándome: "Dame una receta alta en proteína" o "Resumen de mi día".\n\n'
        '⚙️ *Para respuestas de IA avanzada, configura tu API Key de Gemini en Ajustes.*';
  }

  String _getRecipeResponse(String msg) {
    if (msg.contains('aguacate') || msg.contains('tostada')) {
      return '🍽️ **Tostadas de Aguacate con Huevo**\n\n'
          '⏱️ Tiempo: 10 minutos\n'
          '🍽️ Porciones: 2\n'
          '🔥 Calorías: 320 kcal por porción\n'
          '💪 Proteínas: 14g\n'
          '🌾 Carbohidratos: 28g\n'
          '🥑 Grasas: 18g\n\n'
          '📝 **Ingredientes:**\n'
          '- 2 rebanadas de pan integral\n'
          '- 1 aguacate maduro\n'
          '- 2 huevos\n'
          '- Sal y pimienta al gusto\n'
          '- Limón\n'
          '- Chile en hojuelas (opcional)\n\n'
          '👨‍🍳 **Preparación:**\n'
          '1. Tuesta el pan integral hasta que esté dorado\n'
          '2. Machaca el aguacate con limón, sal y pimienta\n'
          '3. Cocina los huevos al gusto (poché recomendado)\n'
          '4. Unta el aguacate sobre las tostadas\n'
          '5. Coloca el huevo encima\n'
          '6. Agrega chile en hojuelas si deseas\n\n'
          '💡 **Tip nutricional:** El aguacate aporta grasas saludables que mejoran la absorción de vitaminas.';
    }

    if (msg.contains('pollo') || msg.contains('proteína') || msg.contains('proteina')) {
      return '🍽️ **Pechuga de Pollo a la Plancha con Vegetales**\n\n'
          '⏱️ Tiempo: 25 minutos\n'
          '🍽️ Porciones: 2\n'
          '🔥 Calorías: 285 kcal por porción\n'
          '💪 Proteínas: 38g\n'
          '🌾 Carbohidratos: 12g\n'
          '🥑 Grasas: 8g\n\n'
          '📝 **Ingredientes:**\n'
          '- 300g de pechuga de pollo\n'
          '- 1 calabacín\n'
          '- 1 pimiento rojo\n'
          '- Brócoli al gusto\n'
          '- Aceite de oliva\n'
          '- Ajo, sal, pimienta\n\n'
          '👨‍🍳 **Preparación:**\n'
          '1. Sazona el pollo con ajo, sal y pimienta\n'
          '2. Cocina en plancha caliente 5 min por lado\n'
          '3. Corta los vegetales en trozos medianos\n'
          '4. Saltea con un poco de aceite de oliva\n'
          '5. Sirve el pollo rebanado sobre los vegetales\n\n'
          '💡 **Tip nutricional:** La pechuga de pollo es la fuente de proteína más magra con solo 3.6g de grasa por 100g.';
    }

    return '🍽️ **Bowl de Quinoa Mediterráneo**\n\n'
        '⏱️ Tiempo: 20 minutos\n'
        '🍽️ Porciones: 2\n'
        '🔥 Calorías: 350 kcal por porción\n'
        '💪 Proteínas: 15g\n'
        '🌾 Carbohidratos: 42g\n'
        '🥑 Grasas: 14g\n\n'
        '📝 **Ingredientes:**\n'
        '- 150g quinoa\n'
        '- 1 pepino\n'
        '- Tomates cherry\n'
        '- Aguacate\n'
        '- Queso feta\n'
        '- Aceite de oliva y limón\n\n'
        '👨‍🍳 **Preparación:**\n'
        '1. Cocina la quinoa según instrucciones\n'
        '2. Pica el pepino, tomates y aguacate\n'
        '3. Mezcla todo en un bowl\n'
        '4. Agrega queso feta desmoronado\n'
        '5. Adereza con aceite de oliva y limón\n\n'
        '💡 **Tip nutricional:** La quinoa es uno de los pocos granos que contiene proteína completa.';
  }

  String _getDaySummaryResponse(String? ctx) {
    if (ctx != null && ctx.isNotEmpty) {
      return '📊 **Resumen de tu Día**\n\n$ctx\n\n'
          '💡 **Recomendación:** Sigue registrando tus comidas para un análisis más preciso. ¡Vas bien!';
    }
    return '📊 **Resumen de tu Día**\n\nAún no has registrado comidas hoy. '
        '¡Ve a la sección de Comidas y empieza a registrar para que pueda analizar tu progreso!\n\n'
        '💡 **Tip:** Registrar tus comidas consistentemente es el primer paso hacia tus objetivos.';
  }
}

final geminiServiceProvider = Provider<GeminiService>((ref) {
  final service = GeminiService();
  service.initialize();
  return service;
});
