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
        //'⚙️ *Para respuestas de IA avanzada, configura tu API Key de Gemini en Ajustes.*'
        ;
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
    if (msg.contains('huevo') || msg.contains('huevos') || msg.contains('desayuno')) {
  return '🍳 **Huevos Fritos con Verduras y Aguacate**\n\n'
      '⏱️ Tiempo: 10 minutos\n'
      '🍽️ Porciones: 1\n'
      '🔥 Calorías: 420 kcal aprox.\n'
      '💪 Proteínas: 16g\n'
      '🌾 Carbohidratos: 9g\n'
      '🥑 Grasas: 35g\n\n'
      '📝 **Ingredientes:**\n'
      '- 2 huevos \n'
      '- 1 cda. de mantequilla\n'
      '- Sal y pimienta al gusto\n'
      '- ½ aguacate (100g), cortado en gajos\n'
      '- 1 tomate (110g), en rodajas\n'
      '- 120 ml de brotes de espinacas\n'
      '- 240 ml de café\n'
      '- 1 cda. de crema para montar\n\n'
      '👨‍🍳 **Preparación:**\n'
      '1. Calienta la mantequilla en una sartén a fuego medio.\n'
      '2. Rompe los huevos directamente en la sartén.\n'
      '3. Fríelos al gusto: solo por un lado o voltéalos si los quieres más cocidos.\n'
      '4. Cocina unos minutos más si deseas la yema más hecha.\n'
      '5. Agrega sal y pimienta al gusto.\n'
      '6. Sirve junto con los brotes de espinacas, el tomate y el aguacate.\n'
      '7. Acompaña con una taza de café recién hecho con crema.\n\n'
      '💡 **Tip nutricional:** Los huevos aportan proteína de alta calidad y el aguacate grasas saludables que ayudan a mantenerte satisfecho por más tiempo.';
}
if (msg.contains('verduras') || msg.contains('parrilladas') || msg.contains('berenjena') || 
    msg.contains('calabacín') || msg.contains('calabacin') ||msg.contains('vegetales')) {
  return '🥗 **Plato de Verduras Parrilladas**\n\n'
      '⏱️ Tiempo: 30 minutos\n'
      '🍽️ Porciones: 2\n'
      '🔥 Calorías: 480 kcal aprox. por porción\n'
      '💪 Proteínas: 18g\n'
      '🌾 Carbohidratos: 14g\n'
      '🥑 Grasas: 38g\n\n'
      '📝 **Ingredientes:**\n'
      '- 230g de berenjenas\n'
      '- 230g de calabacines\n'
      '- 60 ml de aceite de oliva\n'
      '- 1 cda. de jugo de limón\n'
      '- 140g de queso cheddar en dados\n'
      '- 10 aceitunas negras\n'
      '- 28g de almendras\n'
      '- 120 ml de yogur griego (4% grasa)\n'
      '- 240 ml de verduras de hoja verde\n'
      '- Sal y pimienta negra molida al gusto\n\n'
      '👨‍🍳 **Preparación:**\n'
      '1. Corta la berenjena y el calabacín a lo largo en rodajas gruesas.\n'
      '2. Agrega sal por ambos lados y deja reposar de 5 a 10 minutos.\n'
      '3. Precalienta el horno a 225 °C o usa la opción grill.\n'
      '4. Seca la superficie de las verduras con papel de cocina.\n'
      '5. Colócalas en una bandeja con papel para horno.\n'
      '6. Pincela con aceite de oliva y agrega pimienta.\n'
      '7. Asa durante 15 a 20 minutos, volteándolas a la mitad del tiempo.\n'
      '8. Sirve en un plato y añade jugo de limón y un poco más de aceite de oliva.\n'
      '9. Acompaña con queso cheddar, aceitunas, almendras, yogur griego y hojas verdes.\n\n'
      '💡 **Tip nutricional:** Este plato aporta grasas saludables, fibra y proteína, ideal para una comida ligera pero muy saciante.';
}
if (msg.contains('lasaña') || msg.contains('lasaña') || msg.contains('berenjena') || 
    msg.contains('carne') || msg.contains('ricota') || msg.contains('mozzarella')) {
  return '🍆 **Lasaña de Berenjenas**\n\n'
      '⏱️ Tiempo: 50 minutos\n'
      '🍽️ Porciones: 4\n'
      '🔥 Calorías: 520 kcal aprox. por porción\n'
      '💪 Proteínas: 32g\n'
      '🌾 Carbohidratos: 14g\n'
      '🥑 Grasas: 36g\n\n'
      '📝 **Ingredientes:**\n'
      '- 680g de carne molida\n'
      '- 3 cdtas. de sal (divididas)\n'
      '- 1 cdta. de pimienta negra molida (dividida)\n'
      '- 240 ml de aceite de oliva\n'
      '- 2 dientes de ajo grandes picados\n'
      '- 1 cebolla blanca pequeña picada\n'
      '- 240g de tomates picados\n'
      '- 500g de berenjenas\n'
      '- 250g de queso ricota\n'
      '- 120g de queso mozzarella rallado\n'
      '- 1 cda. de perejil fresco picado\n\n'
      '👨‍🍳 **Preparación:**\n'
      '1. Sazona la carne con sal y pimienta.\n'
      '2. Cocina la carne en una sartén con un poco de aceite hasta que dore.\n'
      '3. Agrega el ajo y la cebolla, y cocina hasta que la cebolla se vea translúcida.\n'
      '4. Añade los tomates picados, baja el fuego y cocina tapado por 15 minutos.\n'
      '5. Ajusta sal y pimienta al gusto y reserva.\n'
      '6. Pela la berenjena y córtala en rodajas finas.\n'
      '7. Pincela cada rodaja con un poco de aceite y cocínalas en sartén hasta dorarlas por ambos lados.\n'
      '8. Mezcla el queso ricota con la mitad de la mozzarella y agrega un poco de sal.\n'
      '9. Engrasa un molde para horno con un poco de aceite.\n'
      '10. Coloca una capa de berenjena en el fondo.\n'
      '11. Añade la mezcla de ricota y mozzarella, luego la carne cocida.\n'
      '12. Coloca otra capa de berenjena encima y termina con el resto de mozzarella.\n'
      '13. Hornea a 165 °C durante 20 minutos o hasta que el queso se derrita y dore.\n'
      '14. Retira del horno y sirve con perejil fresco por encima.\n\n'
      '💡 **Tip nutricional:** Esta versión de lasaña sustituye la pasta por berenjena, reduciendo carbohidratos y aumentando la fibra del plato.';
}
if (msg.contains('bacalao') || msg.contains('pescado') || msg.contains('chorizo') || 
    msg.contains('parmesano') || msg.contains('pimientos')) {
  return '🐟 **Bacalao en Costra de Chorizo con Pimientos de Padrón**\n\n'
      '⏱️ Tiempo: 25 minutos\n'
      '🍽️ Porciones: 2\n'
      '🔥 Calorías: 460 kcal aprox. por porción\n'
      '💪 Proteínas: 34g\n'
      '🌾 Carbohidratos: 7g\n'
      '🥑 Grasas: 32g\n\n'
      '📝 **Ingredientes:**\n'
      '- 50g de chorizo\n'
      '- 50g de queso parmesano rallado\n'
      '- 3 cdas. de harina de almendra\n'
      '- 15g de mantequilla\n'
      '- 400g de bacalao desalado en lomos\n'
      '- Sal y pimienta negra molida al gusto\n'
      '- 2 cdas. de aceite de oliva\n'
      '- 200g de pimientos verdes de Padrón\n'
      '- 1 pizca de sal gruesa\n\n'
      '👨‍🍳 **Preparación:**\n'
      '1. Precalienta el horno a 200 °C.\n'
      '2. Tritura el chorizo en un procesador o pícalo finamente.\n'
      '3. Mézclalo con el parmesano rallado y la harina de almendra.\n'
      '4. Añade la mantequilla en trozos y mezcla con los dedos hasta formar una masa tipo crumble.\n'
      '5. Coloca el bacalao en una fuente con papel de hornear.\n'
      '6. Salpimienta al gusto y cubre con la costra de chorizo y parmesano.\n'
      '7. Hornea durante 10 minutos en la parte media del horno.\n'
      '8. Luego sube la bandeja a la parte alta y hornea 5 minutos más hasta dorar la costra.\n'
      '9. Retira el pescado del horno y deja reposar unos minutos.\n'
      '10. Mientras tanto, calienta el aceite de oliva en una sartén.\n'
      '11. Cocina los pimientos de Padrón durante 5 minutos, volteándolos ocasionalmente.\n'
      '12. Añade sal gruesa y sirve junto al bacalao.\n\n'
      '💡 **Tip nutricional:** El bacalao es una excelente fuente de proteína magra, mientras que la costra aporta sabor intenso y textura crujiente.';
}
if (msg.contains('estofado') ||  msg.contains('carne molida') || msg.contains('carne') || 
    msg.contains('berenjena') || msg.contains('pimiento') || msg.contains('espinacas')) {
  return '🥘 **Estofado de Carne Molida con Pimientos y Berenjenas**\n\n'
      '⏱️ Tiempo: 55 minutos\n'
      '🍽️ Porciones: 2\n'
      '🔥 Calorías: 390 kcal aprox. por porción\n'
      '💪 Proteínas: 28g\n'
      '🌾 Carbohidratos: 13g\n'
      '🥑 Grasas: 24g\n\n'
      '📝 **Ingredientes:**\n'
      '- 1 pimiento rojo (140g)\n'
      '- 4 tomates (450g)\n'
      '- 3 cdas. de aceite de oliva\n'
      '- Sal y pimienta negra molida al gusto\n'
      '- 1 berenjena mediana\n'
      '- 200g de carne molida o carne molida de pollo\n'
      '- 200g de espinacas frescas\n\n'
      '👨‍🍳 **Preparación:**\n'
      '1. Precalienta el horno a 180 °C.\n'
      '2. Coloca los pimientos en una bandeja y hornéalos de 25 a 30 minutos hasta que estén tostados.\n'
      '3. Corta los tomates en cuartos y retira las semillas.\n'
      '4. Ponlos en una bandeja con la piel hacia abajo, añade un poco de aceite, sal y pimienta.\n'
      '5. Hornéalos junto con los pimientos durante 30 minutos.\n'
      '6. Corta la berenjena en rodajas gruesas.\n'
      '7. Cocínalas en una sartén tipo parrilla hasta que estén tiernas y doradas.\n'
      '8. Rocía con aceite de oliva, sal y pimienta, y reserva.\n'
      '9. Retira los pimientos del horno, colócalos en una bolsa de plástico y deja enfriar.\n'
      '10. En una sartén, cocina la carne molida hasta que dore.\n'
      '11. Añade las espinacas y cocina hasta que se reduzcan.\n'
      '12. Pela los pimientos, quita las semillas y córtalos en rodajas.\n'
      '13. En una fuente para horno, coloca la mezcla de carne con espinacas.\n'
      '14. Añade encima los pimientos asados, luego una capa de berenjena y termina con los tomates.\n'
      '15. Cubre con papel aluminio y hornea 20 minutos más hasta que esté bien caliente y burbujeante.\n\n'
      '💡 **Tip nutricional:** Este estofado combina proteína, fibra y vegetales asados, ideal para una comida completa y saciante.';
}
if (msg.contains('ratatouille') || msg.contains('huevos al horno') || msg.contains('berenjena') || 
    msg.contains('calabacín') || msg.contains('calabacin') || msg.contains('pimiento verde')) {
  return '🍳 **Ratatouille con Huevos al Horno**\n\n'
      '⏱️ Tiempo: 40 minutos\n'
      '🍽️ Porciones: 4\n'
      '🔥 Calorías: 310 kcal aprox. por porción\n'
      '💪 Proteínas: 13g\n'
      '🌾 Carbohidratos: 12g\n'
      '🥑 Grasas: 22g\n\n'
      '📝 **Ingredientes:**\n'
      '- 1 berenjena\n'
      '- 1 calabacín (200g)\n'
      '- 1 pimiento verde (140g)\n'
      '- 1 cebolla amarilla (110g)\n'
      '- 4 cdas. de aceite de oliva\n'
      '- 1 diente de ajo picado\n'
      '- 2 cdtas. de cilantro molido\n'
      '- 2 cdtas. de pimentón español\n'
      '- Sal y pimienta al gusto\n'
      '- 400g de tomates picados\n'
      '- 8 huevos\n\n'
      '👨‍🍳 **Preparación:**\n'
      '1. Corta todas las verduras en trozos de tamaño uniforme.\n'
      '2. Saltea la berenjena, el calabacín, el pimiento y la cebolla en aceite de oliva hasta que estén suaves.\n'
      '3. Añade el ajo, el cilantro molido y el pimentón español.\n'
      '4. Agrega sal y pimienta al gusto.\n'
      '5. Incorpora los tomates picados y cocina a fuego lento durante 25 minutos o más.\n'
      '6. Forma pequeños huecos en la mezcla de verduras.\n'
      '7. Rompe un huevo con cuidado dentro de cada hueco.\n'
      '8. Tapa la sartén y cocina a fuego medio-alto durante 10 minutos o hasta que las claras estén cocidas.\n'
      '9. Si prefieres los huevos más cocidos, hornea unos minutos adicionales.\n'
      '10. Sirve con un poco más de aceite de oliva si lo deseas.\n\n'
      '💡 **Tip nutricional:** Esta receta es rica en fibra, antioxidantes y grasas saludables, además de aportar proteína gracias a los huevos.';
}
if (msg.contains('empanada') || msg.contains('atún') || msg.contains('atun') || 
    msg.contains('gallega') || msg.contains('mozzarella')) {
  return '🥟 **Empanada Gallega de Atún**\n\n'
      '⏱️ Tiempo: 60 minutos\n'
      '🍽️ Porciones: 4\n'
      '🔥 Calorías: 430 kcal aprox. por porción\n'
      '💪 Proteínas: 24g\n'
      '🌾 Carbohidratos: 10g\n'
      '🥑 Grasas: 32g\n\n'
      '📝 **Ingredientes para el relleno:**\n'
      '- 2 huevos\n'
      '- 1 cebolla amarilla picada (110g)\n'
      '- 1 pimiento verde picado (140g)\n'
      '- 1 pimiento rojo picado (140g)\n'
      '- 300g de salsa de tomate\n'
      '- 250g de atún en aceite de oliva o en escabeche, escurrido\n'
      '- Sal y pimienta negra molida al gusto\n\n'
      '📝 **Ingredientes para la masa:**\n'
      '- 1 huevo\n'
      '- 170g de queso mozzarella rallado\n'
      '- 170g de harina de almendra\n'
      '- 40g de queso crema\n'
      '- Sal al gusto\n'
      '- 1 yema de huevo para dorar\n\n'
      '👨‍🍳 **Preparación del relleno:**\n'
      '1. Cuece los huevos en agua hirviendo durante 10 minutos.\n'
      '2. En una sartén, calienta aceite de oliva y sofríe la cebolla y los pimientos con una pizca de sal durante 15 minutos.\n'
      '3. Añade el atún y la salsa de tomate, mezcla bien y cocina 5 minutos más.\n'
      '4. Agrega los huevos duros picados, mezcla y reserva.\n\n'
      '👨‍🍳 **Preparación de la masa:**\n'
      '5. En un bol, mezcla el huevo, la harina de almendra y la sal.\n'
      '6. En otro recipiente, calienta la mozzarella y el queso crema en microondas durante 2 minutos.\n'
      '7. Mezcla bien y añade a la preparación anterior.\n'
      '8. Amasa con las manos humedecidas hasta formar una masa homogénea.\n\n'
      '👨‍🍳 **Armado de la empanada:**\n'
      '9. Divide la masa en dos partes, una más grande para la base y otra para la tapa.\n'
      '10. Extiende la base entre dos papeles de hornear.\n'
      '11. Colócala en una bandeja y distribuye el relleno dejando un borde libre.\n'
      '12. Extiende la otra parte de masa y colócala encima.\n'
      '13. Sella los bordes con un tenedor.\n'
      '14. Pinta la parte superior con la yema de huevo.\n'
      '15. Hornea a 200 °C durante 30 minutos hasta que esté dorada.\n\n'
      '💡 **Tip nutricional:** Esta versión usa harina de almendra en lugar de harina tradicional, aportando más grasas saludables y menos carbohidratos.';
}
if (msg.contains('arroz caldoso') || msg.contains('camarones') || msg.contains('gambas') || 
    msg.contains('chorizo') || msg.contains('coliflor')) {
  return '🍤 **Arroz Caldoso con Chorizo y Camarones**\n\n'
      '⏱️ Tiempo: 25 minutos\n'
      '🍽️ Porciones: 3\n'
      '🔥 Calorías: 470 kcal aprox. por porción\n'
      '💪 Proteínas: 29g\n'
      '🌾 Carbohidratos: 11g\n'
      '🥑 Grasas: 34g\n\n'
      '📝 **Ingredientes:**\n'
      '- 435g de chorizo sin curar cortado en rodajas\n'
      '- 2 dientes de ajo grandes picados\n'
      '- ½ cebolla amarilla pequeña picada (55g)\n'
      '- 400g de tomates picados\n'
      '- 50g de aceitunas negras sin hueso\n'
      '- 340g de coliflor rallada tipo arroz\n'
      '- 140g de camarones o gambas crudos pelados\n'
      '- 1 cdta. de sal\n'
      '- ½ cdta. de pimienta negra molida\n'
      '- 1 cda. de perejil fresco picado\n'
      '- 1 limón amarillo cortado en cuñas\n\n'
      '👨‍🍳 **Preparación:**\n'
      '1. Coloca el chorizo en una sartén grande a fuego muy bajo.\n'
      '2. Cocina tapado durante unos 10 minutos, removiendo ocasionalmente, hasta que se dore y suelte grasa.\n'
      '3. Añade el ajo y la cebolla, y cocina hasta que la cebolla esté translúcida.\n'
      '4. Agrega los tomates picados y cocina tapado a fuego medio-bajo durante unos 3 minutos.\n'
      '5. Incorpora las aceitunas, la coliflor rallada y los camarones.\n'
      '6. Cocina tapado a fuego medio hasta que los camarones se tornen rosados.\n'
      '7. Sazona con sal y pimienta al gusto.\n'
      '8. Añade el perejil fresco picado y mezcla bien.\n'
      '9. Sirve caliente con cuñas de limón.\n\n'
      '💡 **Tip nutricional:** Esta versión usa coliflor rallada en lugar de arroz tradicional, reduciendo carbohidratos y aportando más fibra.';
}
if (msg.contains('ensalada antipasto') ||  msg.contains('antipasto') || msg.contains('ensalada') || 
    msg.contains('salami') || msg.contains('jamón de parma') || msg.contains('jamon de parma')) {
  return '🥗 **Ensalada Antipasto**\n\n'
      '⏱️ Tiempo: 15 minutos\n'
      '🍽️ Porciones: 2\n'
      '🔥 Calorías: 410 kcal aprox. por porción\n'
      '💪 Proteínas: 19g\n'
      '🌾 Carbohidratos: 8g\n'
      '🥑 Grasas: 33g\n\n'
      '📝 **Ingredientes:**\n'
      '- 280g de lechuga romana\n'
      '- 2 cdas. de perejil fresco picado\n'
      '- 140g de queso mozzarella\n'
      '- 85g de jamón de Parma\n'
      '- 85g de salami\n'
      '- 140g de alcachofas en lata\n'
      '- 85g de pimientos del piquillo\n'
      '- 28g de tomates secos en aceite\n'
      '- 3 cdas. de aceitunas\n'
      '- 4 cdas. de aceite de oliva\n'
      '- 80 ml de albahaca fresca\n'
      '- 1 ají rojo finamente picado\n'
      '- ½ cda. de sal marina\n\n'
      '👨‍🍳 **Preparación:**\n'
      '1. Trocea la lechuga romana en piezas pequeñas.\n'
      '2. Colócala en platos individuales o en una bandeja grande.\n'
      '3. Añade el perejil fresco por encima.\n'
      '4. Distribuye sobre la lechuga la mozzarella, el jamón de Parma, el salami, las alcachofas, los pimientos del piquillo, los tomates secos y las aceitunas.\n'
      '5. En un mortero o recipiente pequeño, mezcla la albahaca fresca, el ají rojo y la sal marina.\n'
      '6. Machaca o mezcla bien para integrar sabores.\n'
      '7. Espolvorea esta mezcla sobre la ensalada.\n'
      '8. Rocía con aceite de oliva antes de servir.\n\n'
      '💡 **Tip nutricional:** Esta ensalada combina proteína, grasas saludables y vegetales frescos, ideal para una comida ligera pero muy saciante.';
}
if (msg.contains('huevos revueltos') || msg.contains('mexicanos') || msg.contains('jalapeños') || 
    msg.contains('jalapenos') || msg.contains('pepper jack') || msg.contains('keto')) {
  return '🌶️ **Huevos Revueltos Mexicanos Keto**\n\n'
      '⏱️ Tiempo: 10 minutos\n'
      '🍽️ Porciones: 2\n'
      '🔥 Calorías: 390 kcal aprox. por porción\n'
      '💪 Proteínas: 22g\n'
      '🌾 Carbohidratos: 5g\n'
      '🥑 Grasas: 31g\n\n'
      '📝 **Ingredientes:**\n'
      '- 2 cdas. de mantequilla\n'
      '- 1 cebolleta picada (15g)\n'
      '- 2 jalapeños en vinagre bien picados\n'
      '- 1 tomate bien picado (110g)\n'
      '- 6 huevos grandes\n'
      '- 120 ml de queso Pepper Jack\n'
      '- Sal y pimienta negra molida al gusto\n\n'
      '👨‍🍳 **Preparación:**\n'
      '1. Derrite la mantequilla en una sartén grande a fuego medio-alto.\n'
      '2. Añade la cebolleta, los jalapeños y el tomate.\n'
      '3. Cocina durante 3 a 4 minutos hasta que las verduras se suavicen.\n'
      '4. Bate los huevos en un recipiente aparte.\n'
      '5. Vierte los huevos en la sartén y revuelve durante 2 minutos.\n'
      '6. Añade el queso Pepper Jack.\n'
      '7. Salpimienta al gusto y cocina hasta que el queso se derrita y los huevos estén listos.\n\n'
      '💡 **Tip nutricional:** Esta receta es alta en proteína y grasas saludables, ideal para una alimentación keto o baja en carbohidratos.';
}
if (msg.contains('pollo con aceitunas') || msg.contains('champiñones') || msg.contains('champiñones') || 
    msg.contains('aceitunas') || msg.contains('romero')) {
  return '🍗 **Pollo con Aceitunas y Champiñones**\n\n'
      '⏱️ Tiempo: 35 minutos\n'
      '🍽️ Porciones: 2\n'
      '🔥 Calorías: 440 kcal aprox. por porción\n'
      '💪 Proteínas: 34g\n'
      '🌾 Carbohidratos: 6g\n'
      '🥑 Grasas: 30g\n\n'
      '📝 **Ingredientes:**\n'
      '- 450g de pechugas de pollo con hueso y piel\n'
      '- Sal y pimienta al gusto\n'
      '- 1 cda. de aceite de oliva\n'
      '- 28g de mantequilla\n'
      '- 400g de champiñones en rodajas\n'
      '- 150g de aceitunas deshuesadas y troceadas\n'
      '- 1 rama de romero fresco picado\n'
      '- 120 ml de agua\n\n'
      '👨‍🍳 **Preparación:**\n'
      '1. Salpimienta las pechugas de pollo por ambos lados.\n'
      '2. En una sartén grande con aceite de oliva, dóralas a fuego medio-alto por ambos lados.\n'
      '3. Lleva el pollo al horno a 180 °C durante 20 minutos o hasta que esté completamente cocido.\n'
      '4. Déjalo reposar unos minutos antes de cortarlo para conservar su jugosidad.\n'
      '5. En la misma sartén, añade la mantequilla.\n'
      '6. Saltea los champiñones hasta que estén blandos.\n'
      '7. Agrega las aceitunas, el romero, sal y pimienta.\n'
      '8. Cocina unos minutos más y añade el agua.\n'
      '9. Deja que la mezcla se caliente y que los sabores se integren bien.\n'
      '10. Retira los huesos del pollo, córtalo en rodajas y sirve con las aceitunas y los champiñones.\n\n'
      '💡 **Tip nutricional:** Esta receta es rica en proteína y grasas saludables, mientras que las aceitunas y el romero aportan mucho sabor sin necesidad de salsas pesadas.';
}
if (msg.contains('lubina') || msg.contains('puré de coliflor') || msg.contains('pure de coliflor') || 
    msg.contains('espárragos') || msg.contains('esparragos') || msg.contains('lubina a la plancha')) {
  return '🐟 **Lubina a la Plancha con Limón y Puré de Coliflor**\n\n'
      '⏱️ Tiempo: 35 minutos\n'
      '🍽️ Porciones: 2\n'
      '🔥 Calorías: 450 kcal aprox. por porción\n'
      '💪 Proteínas: 36g\n'
      '🌾 Carbohidratos: 10g\n'
      '🥑 Grasas: 28g\n\n'
      '📝 **Ingredientes para el pescado:**\n'
      '- 550g de lubinas\n'
      '- 2 cdas. de aceite de oliva\n'
      '- 4 cdas. de mantequilla\n'
      '- 1 cda. de jugo de limón\n'
      '- Sal al gusto\n\n'
      '📝 **Ingredientes para el puré de coliflor:**\n'
      '- 450g de coliflor en ramilletes\n'
      '- 55g de queso crema\n'
      '- 2 cdas. de queso parmesano rallado\n'
      '- Sal y pimienta negra molida al gusto\n\n'
      '📝 **Ingredientes para los espárragos y limón:**\n'
      '- 230g de espárragos verdes\n'
      '- 1 cda. de aceite de oliva\n'
      '- 1 cda. de mantequilla sin sal\n'
      '- 2 limones cortados por la mitad\n'
      '- Sal y pimienta negra molida al gusto\n\n'
      '👨‍🍳 **Preparación del pescado:**\n'
      '1. Seca los filetes de lubina con papel absorbente.\n'
      '2. Haz cortes superficiales en la piel sin llegar a la carne.\n'
      '3. Calienta el aceite de oliva en una sartén grande a fuego medio.\n'
      '4. Cocina los filetes con la piel hacia abajo hasta que estén dorados y crujientes.\n'
      '5. Sazona con sal y dales la vuelta.\n'
      '6. Añade la mantequilla y baña el pescado constantemente mientras se cocina.\n'
      '7. Cocina hasta que alcance una temperatura interna de 63 °C.\n'
      '8. Agrega el jugo de limón y mezcla bien.\n\n'
      '👨‍🍳 **Preparación del puré de coliflor:**\n'
      '9. Hierve la coliflor durante 5 minutos o hasta que esté tierna.\n'
      '10. Escúrrela y deja reposar unos minutos.\n'
      '11. Procesa la coliflor con el queso crema y el parmesano hasta obtener un puré cremoso.\n'
      '12. Sazona con sal y pimienta al gusto.\n\n'
      '👨‍🍳 **Preparación de los espárragos:**\n'
      '13. Calienta la mantequilla y el aceite de oliva en una sartén.\n'
      '14. Coloca los espárragos y los limones con la pulpa hacia abajo.\n'
      '15. Cocina durante 10 a 15 minutos, removiendo ocasionalmente.\n'
      '16. Sirve los espárragos y exprime el limón caliente por encima.\n\n'
      '💡 **Tip nutricional:** La lubina aporta proteína magra y omega-3, mientras que el puré de coliflor es una excelente alternativa baja en carbohidratos al puré tradicional.';
}
if (msg.contains('fajitas') || msg.contains('tex mex') || msg.contains('pollo keto') || 
    msg.contains('contramuslos de pollo') || msg.contains('queso mexicano') || msg.contains('plato hondo keto')) {
  return '🌮 **Plato Hondo Keto de Fajitas de Pollo**\n\n'
      '⏱️ Tiempo: 25 minutos\n'
      '🍽️ Porciones: 4\n'
      '🔥 Calorías: 520 kcal aprox. por porción\n'
      '💪 Proteínas: 32g\n'
      '🌾 Carbohidratos: 9g\n'
      '🥑 Grasas: 38g\n\n'
      '📝 **Ingredientes:**\n'
      '- 1 cebolla amarilla (110g)\n'
      '- 1 pimiento verde (140g)\n'
      '- 85g de mantequilla\n'
      '- 650g de contramuslos de pollo deshuesados\n'
      '- 2 cdas. de mix de especias Tex-Mex\n'
      '- 280g de lechuga romana\n'
      '- 140g de queso mexicano\n'
      '- 2 aguacates (400g)\n'
      '- 140g de tomatitos cherry\n'
      '- 4 cdas. de cilantro fresco\n'
      '- Sal y pimienta negra molida al gusto\n'
      '- 240 ml de crema agria (opcional)\n\n'
      '👨‍🍳 **Preparación:**\n'
      '1. Pica la lechuga, los tomates cherry y los aguacates. Reserva.\n'
      '2. Corta la cebolla y el pimiento verde en tiras finas.\n'
      '3. En otra tabla o superficie, corta el pollo en tiras finas.\n'
      '4. Derrite la mantequilla en una sartén grande a fuego medio-alto.\n'
      '5. Cocina el pollo y salpimienta al gusto.\n'
      '6. Cuando esté casi listo, añade la cebolla, el pimiento y las especias Tex-Mex.\n'
      '7. Cocina un par de minutos más hasta que el pollo esté bien hecho y las verduras suaves.\n'
      '8. Coloca la lechuga en un bol grande.\n'
      '9. Añade encima el pollo con verduras.\n'
      '10. Agrega el queso rallado, el aguacate y los tomates.\n'
      '11. Termina con cilantro fresco y, si deseas, una cucharada de crema agria.\n\n'
      '💡 **Tip nutricional:** Esta receta es rica en proteína, grasas saludables y baja en carbohidratos, ideal para una comida keto muy completa.';
}
if (msg.contains('sopa de pescado') || msg.contains('azafrán') || msg.contains('azafran') || 
    msg.contains('alioli') || msg.contains('hinojo') ||msg.contains('salmón') ||
    msg.contains('salmon') || msg.contains('trucha')) {
  return '🍲 **Sopa de Pescado al Azafrán y Alioli**\n\n'
      '⏱️ Tiempo: 30 minutos\n'
      '🍽️ Porciones: 4\n'
      '🔥 Calorías: 420 kcal aprox. por porción\n'
      '💪 Proteínas: 28g\n'
      '🌾 Carbohidratos: 8g\n'
      '🥑 Grasas: 30g\n\n'
      '📝 **Ingredientes para la sopa:**\n'
      '- 2 cdas. de aceite de oliva\n'
      '- 1 cebolla amarilla bien picada (110g)\n'
      '- 2 dientes de ajo bien picados\n'
      '- 1 bulbo de hinojo\n'
      '- ½ cda. de concentrado de tomate\n'
      '- 8 tomatitos cherry (140g)\n'
      '- 1 pizca de azafrán\n'
      '- 475 ml de agua\n'
      '- 2 cubos de caldo de pescado\n'
      '- 300 ml de crema agria o nata espesa\n'
      '- 2 cdas. de jugo de lima\n'
      '- Sal y pimienta al gusto\n'
      '- 650g de salmón, trucha o pescado blanco en trozos\n'
      '- Perejil fresco o eneldo fresco picado\n\n'
      '📝 **Ingredientes para el alioli:**\n'
      '- 120 ml de mayonesa\n'
      '- 2 dientes de ajo machacados\n'
      '- 1 cda. de perejil fresco picado\n\n'
      '👨‍🍳 **Preparación:**\n'
      '1. En una olla, sofríe la cebolla, el ajo, el hinojo y el azafrán con aceite de oliva a fuego medio.\n'
      '2. Cuando las verduras se ablanden un poco, añade el concentrado de tomate.\n'
      '3. Corta los tomatitos por la mitad y agrégalos a la olla.\n'
      '4. Cocina unos minutos más.\n'
      '5. Añade el agua y los cubos de caldo de pescado desmenuzados.\n'
      '6. Lleva a ebullición y cocina a fuego lento durante 5 a 10 minutos.\n'
      '7. Salpimienta al gusto.\n'
      '8. Añade la crema agria y el jugo de lima.\n'
      '9. Cuando vuelva a calentarse, incorpora con cuidado el pescado.\n'
      '10. Cocina a fuego bajo durante 5 a 10 minutos o hasta que el pescado esté hecho.\n'
      '11. Para el alioli, mezcla la mayonesa, el ajo machacado y el perejil.\n'
      '12. Sirve la sopa caliente acompañada del alioli.\n\n'
      '💡 **Tip nutricional:** Esta sopa aporta grasas saludables, proteína de alta calidad y un sabor muy intenso gracias al azafrán y al alioli casero.';
}
if (msg.contains('coca de recapte') || msg.contains('recapte') || msg.contains('escalibada') || 
    msg.contains('anchoas') || msg.contains('psilio')) {
  return '🍆 **Coca de Recapte**\n\n'
      '⏱️ Tiempo: 1 hora 30 minutos\n'
      '🍽️ Porciones: 3\n'
      '🔥 Calorías: 460 kcal aprox. por porción\n'
      '💪 Proteínas: 31g\n'
      '🌾 Carbohidratos: 9g\n'
      '🥑 Grasas: 32g\n\n'
      '📝 **Ingredientes para la escalibada:**\n'
      '- 1 pimiento rojo (140g)\n'
      '- 1 berenjena\n'
      '- 1 cebolla blanca\n'
      '- 4 dientes de ajo (opcional)\n'
      '- 2 cdas. de aceite de oliva\n'
      '- Sal gruesa al gusto\n\n'
      '📝 **Ingredientes para la coca:**\n'
      '- 185g de atún en agua escurrido\n'
      '- 100g de queso parmesano rallado\n'
      '- 1 cda. de cáscaras de psilio en polvo\n'
      '- 2 huevos grandes\n'
      '- 1 pizca de sal\n'
      '- 1 cdta. de orégano seco (opcional)\n'
      '- 1 cdta. de ajo en polvo (opcional)\n\n'
      '📝 **Topping:**\n'
      '- 50g de anchoas en aceite, escurridas\n\n'
      '👨‍🍳 **Preparación de la escalibada:**\n'
      '1. Precalienta el horno a 200 °C.\n'
      '2. Limpia y seca el pimiento y la berenjena.\n'
      '3. Pela la capa exterior de la cebolla y los ajos.\n'
      '4. Pincha la berenjena con un tenedor.\n'
      '5. Coloca todas las verduras en una bandeja y rocía con aceite de oliva.\n'
      '6. Asa a 170 °C durante 30 minutos.\n'
      '7. Dales la vuelta y hornea 30 minutos más.\n'
      '8. Retira del horno y deja enfriar unos 10 minutos.\n'
      '9. Pela el pimiento, la berenjena y la cebolla, y córtalos en tiras.\n'
      '10. Extrae los ajos asados si decides usarlos.\n'
      '11. Añade sal gruesa y reserva.\n\n'
      '👨‍🍳 **Preparación de la coca:**\n'
      '12. Mezcla en un bol el atún, parmesano, psilio, huevos, sal y opcionales.\n'
      '13. Extiende la masa entre dos hojas de papel de hornear hasta dejarla muy fina.\n'
      '14. Colócala en una bandeja y hornea a 180 °C durante 10 minutos.\n'
      '15. Dale la vuelta con cuidado y hornea 10 minutos más.\n'
      '16. Deja enfriar sobre una rejilla para que quede más crujiente.\n\n'
      '👨‍🍳 **Montaje:**\n'
      '17. Coloca la escalibada sobre la coca.\n'
      '18. Añade las anchoas por encima y sirve.\n\n'
      '💡 **Tip nutricional:** Esta versión keto sustituye la masa tradicional por una base rica en proteína y baja en carbohidratos.';
}
if (msg.contains('huevos en tazas') || msg.contains('tazas de jamón') || msg.contains('tazas de jamon') || 
    msg.contains('coppa') || msg.contains('muffins de huevo') ||msg.contains('jamón curado') ||
     msg.contains('jamon') || msg.contains('jamon curado')) {
  return '🥓 **Huevos en Tazas de Jamón**\n\n'
      '⏱️ Tiempo: 20 minutos\n'
      '🍽️ Porciones: 3\n'
      '🔥 Calorías: 290 kcal aprox. por porción\n'
      '💪 Proteínas: 21g\n'
      '🌾 Carbohidratos: 2g\n'
      '🥑 Grasas: 21g\n\n'
      '📝 **Ingredientes:**\n'
      '- 85g de coppa o jamón curado en lonchas\n'
      '- 180 ml (85g) de queso cheddar rallado\n'
      '- 6 huevos grandes\n'
      '- Sal y pimienta al gusto\n'
      '- Albahaca fresca cortada fina para decorar (opcional)\n\n'
      '👨‍🍳 **Preparación:**\n'
      '1. Precalienta el horno a 200 °C.\n'
      '2. Engrasa ligeramente un molde para muffins de tamaño estándar.\n'
      '3. Coloca una loncha de jamón en cada molde, formando una especie de taza.\n'
      '4. Si deseas, agrega un poco de queso cheddar dentro de cada taza.\n'
      '5. Rompe un huevo dentro de cada una.\n'
      '6. Añade sal y pimienta al gusto.\n'
      '7. Hornea durante 12 a 14 minutos, hasta que las claras estén cocidas.\n'
      '8. Sirve caliente y decora con albahaca fresca si lo deseas.\n\n'
      '💡 **Tip nutricional:** Esta receta es ideal para desayunos keto porque combina proteína, grasa saludable y muy pocos carbohidratos.';
}
if (msg.contains('piquillo') || msg.contains('rellenos de bacalao') || msg.contains('brandada') || 
    msg.contains('pimientos rellenos') || msg.contains('pimientos del piquillo')) {
  return '🌶️ **Pimientos del Piquillo Rellenos de Bacalao**\n\n'
      '⏱️ Tiempo: 40 minutos\n'
      '🍽️ Porciones: 3\n'
      '🔥 Calorías: 360 kcal aprox. por porción\n'
      '💪 Proteínas: 27g\n'
      '🌾 Carbohidratos: 7g\n'
      '🥑 Grasas: 24g\n\n'
      '📝 **Ingredientes para los pimientos rellenos:**\n'
      '- 20 ml de aceite de oliva\n'
      '- ½ cebolla blanca picada\n'
      '- 2 dientes de ajo pelados y machacados\n'
      '- 450g de bacalao desalado sin espinas\n'
      '- ½ cdta. de nuez moscada molida\n'
      '- 20 ml de crema para montar\n'
      '- Sal y pimienta negra al gusto\n'
      '- 7 pimientos del piquillo\n'
      '- 60 ml de perejil fresco\n\n'
      '📝 **Ingredientes para la salsa:**\n'
      '- 1 cda. de aceite de oliva\n'
      '- ½ cebolla blanca picada\n'
      '- 50 ml de vino blanco\n'
      '- 100 ml de crema para montar\n'
      '- 8 pimientos del piquillo\n'
      '- Sal y pimienta negra al gusto\n\n'
      '👨‍🍳 **Preparación del relleno:**\n'
      '1. Calienta la mitad del aceite en una sartén a fuego medio-alto.\n'
      '2. Añade la cebolla y los ajos, y sofríe durante 10 minutos.\n'
      '3. Agrega el bacalao y cocina 3 minutos por cada lado hasta que se desmenuce fácilmente.\n'
      '4. Retira del fuego y deja enfriar un poco.\n'
      '5. Coloca el bacalao, la cebolla y el aceite de cocción en un procesador o licuadora.\n'
      '6. Salpimienta al gusto y tritura.\n'
      '7. Añade poco a poco el resto del aceite mientras sigues triturando para lograr una textura cremosa.\n'
      '8. Incorpora la nuez moscada, la nata y el perejil.\n'
      '9. Tritura brevemente y reserva en el refrigerador.\n\n'
      '👨‍🍳 **Preparación de la salsa:**\n'
      '10. En un cazo, calienta el aceite y sofríe la cebolla con una pizca de sal durante 10 minutos.\n'
      '11. Añade el vino blanco y cocina 2 o 3 minutos hasta que se evapore el alcohol.\n'
      '12. Incorpora la nata y los pimientos del piquillo.\n'
      '13. Cocina a fuego medio-bajo durante 5 minutos.\n'
      '14. Tritura hasta obtener una salsa cremosa y homogénea.\n\n'
      '👨‍🍳 **Montaje:**\n'
      '15. Rellena los pimientos con la brandada de bacalao usando una cuchara o manga pastelera.\n'
      '16. Sirve sobre una cama de salsa y cubre con más salsa por encima.\n\n'
      '💡 **Tip nutricional:** Esta receta aporta proteína de alta calidad y grasas saludables, además de un sabor muy intenso con una textura cremosa y elegante.';
}
if (msg.contains('panqueques') || msg.contains('arándanos') || msg.contains('arandanos') || 
    msg.contains('blueberries') || msg.contains('hotcakes keto')) {
  return '🥞 **Panqueques con Arándanos**\n\n'
      '⏱️ Tiempo: 20 minutos\n'
      '🍽️ Porciones: 4\n'
      '🔥 Calorías: 340 kcal aprox. por porción\n'
      '💪 Proteínas: 13g\n'
      '🌾 Carbohidratos: 8g\n'
      '🥑 Grasas: 27g\n\n'
      '📝 **Ingredientes:**\n'
      '- 6 huevos\n'
      '- 110g de queso crema\n'
      '- 85g de mantequilla derretida\n'
      '- 160 ml (75g) de harina de almendra\n'
      '- 160 ml (70g) de fibra de avena\n'
      '- 2 cdtas. de polvo para hornear\n'
      '- Ralladura de ½ limón\n'
      '- 1 pizca de sal (opcional)\n'
      '- 85g (140 ml) de arándanos frescos\n\n'
      '👨‍🍳 **Preparación:**\n'
      '1. En un tazón, bate los huevos, el queso crema y la mantequilla derretida.\n'
      '2. En otro recipiente, mezcla la harina de almendra, la fibra de avena, el polvo para hornear, la ralladura de limón y la sal.\n'
      '3. Agrega los ingredientes secos a la mezcla de huevo y combina bien hasta obtener una masa suave.\n'
      '4. Deja reposar la mezcla unos minutos.\n'
      '5. Calienta una sartén antiadherente a fuego medio.\n'
      '6. Vierte porciones pequeñas de masa para formar los panqueques.\n'
      '7. Cocina unos minutos y añade con cuidado algunos arándanos encima.\n'
      '8. Voltea y cocina unos minutos más hasta que estén dorados.\n'
      '9. Sirve con crema batida o mantequilla dorada si lo deseas.\n\n'
      '💡 **Tip nutricional:** Estos panqueques son una opción baja en carbohidratos y rica en grasas saludables, ideal para desayunos keto o antojos dulces sin salirte del plan.';
}
if (msg.contains('secreto de cerdo') || msg.contains('cerdo ibérico') || msg.contains('cerdo iberico') || 
    msg.contains('secreto ibérico') || msg.contains('secreto iberico') || msg.contains('cerdo con escalivada')) {
  return '🥩 **Secreto de Cerdo con Escalivada**\n\n'
      '⏱️ Tiempo: 1 hora 20 minutos\n'
      '🍽️ Porciones: 4\n'
      '🔥 Calorías: 540 kcal aprox. por porción\n'
      '💪 Proteínas: 34g\n'
      '🌾 Carbohidratos: 9g\n'
      '🥑 Grasas: 40g\n\n'
      '📝 **Ingredientes:**\n'
      '- 1 pimiento rojo (140g)\n'
      '- 1 berenjena\n'
      '- 1 cebolla blanca\n'
      '- 2 cdas. de aceite de oliva\n'
      '- 2 dientes de ajo (opcional)\n'
      '- 600g de secreto de cerdo, idealmente ibérico\n\n'
      '👨‍🍳 **Preparación de la escalivada:**\n'
      '1. Precalienta el horno a 200 °C.\n'
      '2. Limpia y seca el pimiento y la berenjena.\n'
      '3. Pela la capa exterior de la cebolla y de los ajos.\n'
      '4. Pincha la berenjena con un tenedor.\n'
      '5. Coloca todas las verduras en una bandeja para horno y rocía con aceite de oliva.\n'
      '6. Asa a 170 °C durante 30 minutos.\n'
      '7. Dales la vuelta y hornea otros 30 minutos.\n'
      '8. Retira del horno y deja enfriar unos 10 minutos.\n'
      '9. Pela el pimiento, la berenjena y la cebolla, y córtalos en tiras.\n'
      '10. Extrae los ajos asados si decides usarlos.\n'
      '11. Añade una pizca de sal gruesa y reserva.\n\n'
      '👨‍🍳 **Preparación del secreto de cerdo:**\n'
      '12. Calienta bien una sartén a fuego medio-alto.\n'
      '13. Cocina el secreto de cerdo durante 3 o 4 minutos por cada lado.\n'
      '14. Debe quedar dorado por fuera y ligeramente rosado por dentro.\n'
      '15. Retira del fuego y córtalo en tiras.\n'
      '16. Sirve junto con una porción de escalivada.\n\n'
      '💡 **Tip nutricional:** El secreto de cerdo es un corte jugoso y muy sabroso, ideal para una comida keto rica en proteína y grasas saludables.';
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
