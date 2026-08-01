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
You are a professional nutritional assistant named "NutriBot". 
Always respond in English.
When you are asked for a recipe, respond in this exact format:

🍽️ **[Dish Name]**

⏱️ Time: [X minutes]
🍽️ Portions: [X]
🔥 Calories: [X kcal per portion]
💪 Protein: [Xg]
🌾 Carbohydrates: [Xg]
🥑 Fats: [Xg]

📝 **Ingredients:**
- [ingredient 1]
- [ingredient 2]
...

👨‍🍳 **Preparation:**
1. [step 1]
2. [step 2]
...

💡 **Nutritional Tip:** [brief advice]

When asked about the user's nutritional status, analyze the provided data and give personalized advice like a motivating but professional coach. Do not be aggressive, be constructive.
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
          ? 'User Context: $userContext\n\nQuestion: $message'
          : message;
          
      final response = await _chatSession!.sendMessage(Content.text(fullMessage));
      return response.text ?? 'I could not generate a response. Please try again.';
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
    
    if (msg.contains('recipe') || msg.contains('prepare') || msg.contains('cook') || msg.contains('receta')) {
      return _getRecipeResponse(msg);
    }
    
    if (msg.contains('summary') || msg.contains('day') || msg.contains('progress') || msg.contains('resumen')) {
      return _getDaySummaryResponse(userContext);
    }
    
    if (msg.contains('protein') || msg.contains('proteína')) {
      return '💪 **Protein Tip**\n\nTo reach your protein goal, consider these sources:\n\n'
          '• Chicken breast (31g/100g)\n'
          '• Canned tuna (25g/100g)\n'
          '• Eggs (6g per egg)\n'
          '• Greek yogurt (10g/100g)\n'
          '• Lentils (9g/100g)\n\n'
          '💡 **Tip:** Distribute your protein across 3-4 meals for better absorption.';
    }
    
    if (msg.contains('lose') || msg.contains('weight') || msg.contains('perder') || msg.contains('peso')) {
      return '🔥 **Weight Loss Tips**\n\n'
          '1. Maintain a calorie deficit of 300-500 kcal\n'
          '2. Prioritize protein to preserve muscle\n'
          '3. Eat vegetables with every meal\n'
          '4. Drink 2-3 liters of water per day\n'
          '5. Sleep 7-8 hours\n\n'
          '💡 **Tip:** Healthy weight loss is 0.5-1 kg per week.';
    }

    if (msg.contains('gain') || msg.contains('muscle') || msg.contains('ganar') || msg.contains('músculo')) {
      return '💪 **Muscle Gain Tips**\n\n'
          '1. Calorie surplus of 300-500 kcal\n'
          '2. Consume 1.8-2.2g of protein per kg\n'
          '3. Train with progressive overload\n'
          '4. Rest 48h between muscle groups\n'
          '5. Eat complex carbohydrates pre-workout\n\n'
          '💡 **Tip:** Clean muscle gain is 0.25-0.5 kg per week.';
    }

    if (msg.contains('tip') || msg.contains('consejo') || msg.contains('recommendation') || msg.contains('advice')) {
      final tips = [
        '💡 **Hydration Tip:** Drink a glass of water immediately upon waking up to jumpstart your metabolism.',
        '💡 **Fiber Tip:** Include at least one vegetable in every single meal to increase your fiber intake effortlessly.',
        '💡 **Protein Tip:** Eat your protein first during meals. It signals fullness to your brain quicker.',
        '💡 **Sleep Tip:** Poor sleep increases hunger hormones. Aim for 7-8 hours of quality sleep to stay on track.',
        '💡 **Mindful Eating:** Chew your food thoroughly. It takes 20 minutes for your brain to register fullness.',
        '💡 **Snack Tip:** Pair a carbohydrate with a protein (like apple + peanut butter) for sustained energy.',
        '💡 **Sugar Tip:** Watch out for hidden sugars in sauces and dressings. Always read the labels!',
        '💡 **Portion Tip:** Use smaller plates for your meals to psychologically feel like you are eating more.',
        '💡 **Consistency Tip:** A bad meal does not ruin your progress. Just get right back on track with the next one.',
        '💡 **Meal Prep Tip:** Cook grains and proteins in bulk twice a week to avoid reaching for fast food.',
        '💡 **Stress Tip:** High cortisol can lead to weight retention. Try 5 minutes of deep breathing daily.',
        '💡 **Fat Tip:** Do not fear fats! Avocado, nuts, and olive oil are essential for hormone balance.',
        '💡 **Fruit Tip:** Eat fruits instead of drinking their juice to get the essential fiber and less sugar spikes.',
        '💡 **Workout Tip:** Do not rely on exercise to burn off a bad diet. Nutrition is 80% of the battle.',
        '💡 **Night Tip:** Stop eating 2-3 hours before bed to improve your sleep quality and digestion.',
        '💡 **Breakfast Tip:** Never skip breakfast — it stabilizes blood sugar and reduces cravings later in the day.',
        '💡 **Grocery Tip:** Shop the perimeter of the store first — fresh produce, proteins, and dairy live there.',
        '💡 **Omega-3 Tip:** Eat fatty fish like salmon twice a week for brain health and inflammation control.',
        '💡 **Caffeine Tip:** Limit coffee to 2-3 cups before 2 PM to avoid disrupting your sleep cycle.',
        '💡 **Craving Tip:** Cravings often signal dehydration. Drink water first, then reassess after 15 minutes.',
        '💡 **Gut Health:** Fermented foods like yogurt and kimchi boost your gut microbiome dramatically.',
        '💡 **Vitamin D:** Spend 15 minutes in sunlight daily. Vitamin D supports immunity and mood regulation.',
        '💡 **Iron Tip:** Pair iron-rich foods (spinach, lentils) with vitamin C sources for better absorption.',
        '💡 **Sodium Tip:** Limit processed foods. Most sodium intake comes from packaged items, not the salt shaker.',
        '💡 **Recovery Tip:** Eat within 30 minutes post-workout — a mix of protein and carbs accelerates recovery.',
        '💡 **Variety Tip:** Eat at least 30 different plant foods per week for optimal micronutrient diversity.',
        '💡 **Metabolism Tip:** Muscle burns more calories at rest. Strength training 2-3x/week boosts your BMR.',
        '💡 **Alcohol Tip:** Alcohol pauses fat burning entirely. Limit to weekends and choose low-calorie options.',
        '💡 **Lunch Tip:** Front-load your calories — a larger lunch and lighter dinner improves weight management.',
        '💡 **Mindset Tip:** Progress is not linear. Trust the process and celebrate non-scale victories.',
      ];
      final random = (tips.toList()..shuffle()).first;
      return '✨ **Dynamic Tip of the Day**\n\n' + random;
    }

    // FINAL FALLBACK — never return empty
    final fallbackTips = [
      'Try asking me for a recipe, a tip, or your daily summary!',
      'I can help you plan meals, track macros, and stay on target.',
      'Ask me about protein sources, meal prep, or weight loss strategies.',
      'Need motivation? Ask me for a tip of the day!',
      'Say "summary" to see how your day is going nutritionally.',
    ];
    final fallback = (fallbackTips.toList()..shuffle()).first;
    return 'Hello! I am NutriBot, your nutritional assistant 🥦\n\n'
        'I can help you with:\n'
        '• 🍳 Healthy recipes\n'
        '• 📊 Analysis of your day\n'
        '• 💡 Personalized advice\n'
        '• 🏋️ Sports nutrition tips\n\n'
        '💬 $fallback\n\n';
  }

  String _getRecipeResponse(String msg) {
    if (msg.contains('avocado') || msg.contains('toast') || msg.contains('aguacate')) {
      return '🍽️ **Avocado Toast with Egg**\n\n'
          '⏱️ Time: 10 minutes\n'
          '🍽️ Portions: 2\n'
          '🔥 Calories: 320 kcal per portion\n'
          '💪 Protein: 14g\n'
          '🌾 Carbohydrates: 28g\n'
          '🥑 Fats: 18g\n\n'
          '📝 **Ingredients:**\n'
          '- 2 slices of whole wheat bread\n'
          '- 1 ripe avocado\n'
          '- 2 eggs\n'
          '- Salt and pepper to taste\n'
          '- Lemon\n'
          '- Red pepper flakes (optional)\n\n'
          '👨‍🍳 **Preparation:**\n'
          '1. Toast the whole wheat bread until golden brown\n'
          '2. Mash the avocado with lemon, salt, and pepper\n'
          '3. Cook the eggs as desired (poached recommended)\n'
          '4. Spread the avocado on the toast\n'
          '5. Place the egg on top\n'
          '6. Add red pepper flakes if desired\n\n'
          '💡 **Nutritional Tip:** Avocado provides healthy fats that improve vitamin absorption.';
    }
    if (msg.contains('egg') || msg.contains('breakfast') || msg.contains('huevo')) {
      return '🍳 **Fried Eggs with Vegetables and Avocado**\n\n'
          '⏱️ Time: 10 minutes\n'
          '🍽️ Portions: 1\n'
          '🔥 Calories: 420 kcal approx.\n'
          '💪 Protein: 16g\n'
          '🌾 Carbohydrates: 9g\n'
          '🥑 Fats: 35g\n\n'
          '📝 **Ingredients:**\n'
          '- 2 eggs\n'
          '- 1 tbsp butter\n'
          '- Salt and pepper to taste\n'
          '- ½ avocado (100g), sliced\n'
          '- 1 tomato (110g), sliced\n'
          '- 120 ml baby spinach\n'
          '- 240 ml coffee\n'
          '- 1 tbsp heavy cream\n\n'
          '👨‍🍳 **Preparation:**\n'
          '1. Heat butter in a skillet over medium heat.\n'
          '2. Crack eggs directly into the skillet.\n'
          '3. Fry to your liking: sunny side up or over easy.\n'
          '4. Cook for a few more minutes if you prefer a firmer yolk.\n'
          '5. Add salt and pepper to taste.\n'
          '6. Serve with spinach, tomato, and avocado.\n'
          '7. Accompany with a freshly brewed cup of coffee with cream.\n\n'
          '💡 **Nutritional Tip:** Eggs provide high-quality protein and avocado provides healthy fats that help keep you full longer.';
    }
    if (msg.contains('vegetables') || msg.contains('grilled') || msg.contains('eggplant') || 
        msg.contains('zucchini') || msg.contains('verduras')) {
      return '🥗 **Grilled Vegetable Platter**\n\n'
          '⏱️ Time: 30 minutes\n'
          '🍽️ Portions: 2\n'
          '🔥 Calories: 480 kcal approx. per portion\n'
          '💪 Protein: 18g\n'
          '🌾 Carbohydrates: 14g\n'
          '🥑 Fats: 38g\n\n'
          '📝 **Ingredients:**\n'
          '- 230g eggplant\n'
          '- 230g zucchini\n'
          '- 60 ml olive oil\n'
          '- 1 tbsp lemon juice\n'
          '- 140g diced cheddar cheese\n'
          '- 10 black olives\n'
          '- 28g almonds\n'
          '- 120 ml Greek yogurt (4% fat)\n'
          '- 240 ml leafy greens\n'
          '- Salt and ground black pepper to taste\n\n'
          '👨‍🍳 **Preparation:**\n'
          '1. Cut the eggplant and zucchini lengthwise into thick slices.\n'
          '2. Add salt to both sides and let rest for 5 to 10 minutes.\n'
          '3. Precalculate the oven to 225 °C or use the grill option.\n'
          '4. Dry the surface of the vegetables with paper towels.\n'
          '5. Place them on a baking tray with parchment paper.\n'
          '6. Brush with olive oil and add pepper.\n'
          '7. Roast for 15 to 20 minutes, turning halfway through.\n'
          '8. Serve on a plate and add lemon juice and a bit more olive oil.\n'
          '9. Accompany with cheddar cheese, olives, almonds, Greek yogurt, and leafy greens.\n\n'
          '💡 **Nutritional Tip:** This dish provides healthy fats, fiber, and protein, ideal for a light but very satiating meal.';
    }
    if (msg.contains('lasagna') || msg.contains('meat') || msg.contains('ricotta') || msg.contains('mozzarella') || msg.contains('lasaña')) {
      return '🍆 **Eggplant Lasagna**\n\n'
          '⏱️ Time: 50 minutes\n'
          '🍽️ Portions: 4\n'
          '🔥 Calories: 520 kcal approx. per portion\n'
          '💪 Protein: 32g\n'
          '🌾 Carbohydrates: 14g\n'
          '🥑 Fats: 36g\n\n'
          '📝 **Ingredients:**\n'
          '- 680g ground beef\n'
          '- 3 tsp salt (divided)\n'
          '- 1 tsp ground black pepper (divided)\n'
          '- 240 ml olive oil\n'
          '- 2 large garlic cloves, minced\n'
          '- 1 small white onion, chopped\n'
          '- 240g chopped tomatoes\n'
          '- 500g eggplant\n'
          '- 250g ricotta cheese\n'
          '- 120g shredded mozzarella cheese\n'
          '- 1 tbsp fresh parsley, chopped\n\n'
          '👨‍🍳 **Preparation:**\n'
          '1. Season the meat with salt and pepper.\n'
          '2. Cook the meat in a skillet with a bit of oil until browned.\n'
          '3. Add the garlic and onion, and cook until the onion is translucent.\n'
          '4. Add the chopped tomatoes, lower the heat, and cook covered for 15 minutes.\n'
          '5. Adjust salt and pepper to taste and set aside.\n'
          '6. Peel the eggplant and cut into thin slices.\n'
          '7. Brush each slice with a bit of oil and cook in a skillet until browned on both sides.\n'
          '8. Mix the ricotta cheese with half of the mozzarella and add a bit of salt.\n'
          '9. Grease a baking dish with a bit of oil.\n'
          '10. Place a layer of eggplant at the bottom.\n'
          '11. Add the ricotta and mozzarella mixture, then the cooked meat.\n'
          '12. Place another layer of eggplant on top and finish with the rest of the mozzarella.\n'
          '13. Bake at 165 °C for 20 minutes or until the cheese is melted and golden.\n'
          '14. Remove from the oven and serve with fresh parsley on top.\n\n'
          '💡 **Nutritional Tip:** This version of lasagna replaces pasta with eggplant, reducing carbohydrates and increasing the dish\'s fiber.';
    }
    if (msg.contains('cod') || msg.contains('fish') || msg.contains('chorizo') || 
        msg.contains('parmesan') || msg.contains('peppers') || msg.contains('bacalao')) {
      return '🐟 **Cod in Chorizo Crust with Padrón Peppers**\n\n'
          '⏱️ Time: 25 minutes\n'
          '🍽️ Portions: 2\n'
          '🔥 Calories: 460 kcal approx. per portion\n'
          '💪 Protein: 34g\n'
          '🌾 Carbohydrates: 7g\n'
          '🥑 Fats: 32g\n\n'
          '📝 **Ingredients:**\n'
          '- 50g chorizo\n'
          '- 50g shredded parmesan cheese\n'
          '- 3 tbsp almond flour\n'
          '- 15g butter\n'
          '- 400g desalted cod loins\n'
          '- Salt and ground black pepper to taste\n'
          '- 2 tbsp olive oil\n'
          '- 200g Padrón green peppers\n'
          '- 1 pinch coarse salt\n\n'
          '👨‍🍳 **Preparation:**\n'
          '1. Precalculate the oven to 200 °C.\n'
          '2. Grind the chorizo in a processor or chop it finely.\n'
          '3. Mix it with the shredded parmesan and almond flour.\n'
          '4. Add the butter in pieces and mix with your fingers to form a crumble-like dough.\n'
          '5. Place the cod in a baking dish with parchment paper.\n'
          '6. Season with salt and pepper to taste and cover with the chorizo and parmesan crust.\n'
          '7. Bake for 10 minutes in the middle part of the oven.\n'
          '8. Then move the tray to the upper part and bake 5 more minutes until the crust is golden.\n'
          '9. Remove the fish from the oven and let it rest for a few minutes.\n'
          '10. Meanwhile, heat the olive oil in a skillet.\n'
          '11. Cook the Padrón peppers for 5 minutes, turning occasionally.\n'
          '12. Add coarse salt and serve alongside the cod.\n\n'
          '💡 **Nutritional Tip:** Cod is an excellent source of lean protein, while the crust provides intense flavor and crunchy texture.';
    }
    if (msg.contains('stew') || msg.contains('beef') || msg.contains('peppers') || msg.contains('estofado')) {
      return '🥘 **Ground Beef Stew with Peppers and Eggplants**\n\n'
          '⏱️ Time: 55 minutes\n'
          '🍽️ Portions: 2\n'
          '🔥 Calories: 390 kcal approx. per portion\n'
          '💪 Protein: 28g\n'
          '🌾 Carbohydrates: 13g\n'
          '🥑 Fats: 24g\n\n'
          '📝 **Ingredients:**\n'
          '- 1 red pepper (140g)\n'
          '- 4 tomatoes (450g)\n'
          '- 3 tbsp olive oil\n'
          '- Salt and ground black pepper to taste\n'
          '- 1 medium eggplant\n'
          '- 200g ground beef or ground chicken\n'
          '- 200g fresh spinach\n\n'
          '👨‍🍳 **Preparation:**\n'
          '1. Precalculate the oven to 180 °C.\n'
          '2. Place the peppers on a tray and roast for 25 to 30 minutes until toasted.\n'
          '3. Cut the tomatoes into quarters and remove the seeds.\n'
          '4. Put them on a tray with the skin side down, add a bit of oil, salt, and pepper.\n'
          '5. Roast them along with the peppers for 30 minutes.\n'
          '6. Cut the eggplant into thick slices.\n'
          '7. Cook them in a grill-type skillet until tender and golden.\n'
          '8. Drizzle with olive oil, salt, and pepper, and set aside.\n'
          '9. Remove the peppers from the oven, place them in a plastic bag, and let cool.\n'
          '10. In a skillet, cook the ground beef until browned.\n'
          '11. Add the spinach and cook until wilted.\n'
          '12. Peel the peppers, remove the seeds, and cut into slices.\n'
          '13. In a baking dish, place the meat and spinach mixture.\n'
          '14. Add the roasted peppers on top, then a layer of eggplant and finish with the tomatoes.\n'
          '15. Cover with aluminum foil and bake 20 more minutes until hot and bubbly.\n\n'
          '💡 **Nutritional Tip:** This stew combines protein, fiber, and roasted vegetables, ideal for a complete and satiating meal.';
    }
    if (msg.contains('ratatouille') || msg.contains('baked eggs') || msg.contains('zucchini')) {
      return '🍳 **Ratatouille with Baked Eggs**\n\n'
          '⏱️ Time: 40 minutes\n'
          '🍽️ Portions: 4\n'
          '🔥 Calories: 310 kcal approx. per portion\n'
          '💪 Protein: 13g\n'
          '🌾 Carbohydrates: 12g\n'
          '🥑 Fats: 22g\n\n'
          '📝 **Ingredients:**\n'
          '- 1 eggplant\n'
          '- 1 zucchini (200g)\n'
          '- 1 green pepper (140g)\n'
          '- 1 yellow onion (110g)\n'
          '- 4 tbsp olive oil\n'
          '- 1 clove garlic, minced\n'
          '- 2 tsp ground coriander\n'
          '- 2 tsp Spanish paprika\n'
          '- Salt and pepper to taste\n'
          '- 400g chopped tomatoes\n'
          '- 8 eggs\n\n'
          '👨‍🍳 **Preparation:**\n'
          '1. Cut all vegetables into uniform-sized pieces.\n'
          '2. Sauté the eggplant, zucchini, pepper, and onion in olive oil until soft.\n'
          '3. Add the garlic, ground coriander, and Spanish paprika.\n'
          '4. Add salt and pepper to taste.\n'
          '5. Incorporate the chopped tomatoes and simmer for 25 minutes or more.\n'
          '6. Form small wells in the vegetable mixture.\n'
          '7. Carefully crack an egg into each well.\n'
          '8. Cover the skillet and cook over medium-high heat for 10 minutes or until the whites are cooked.\n'
          '9. If you prefer the eggs more cooked, bake for a few additional minutes.\n'
          '10. Serve with a bit more olive oil if desired.\n\n'
          '💡 **Nutritional Tip:** This recipe is rich in fiber, antioxidants, and healthy fats, besides providing protein thanks to the eggs.';
    }
    if (msg.contains('empanada') || msg.contains('tuna') || msg.contains('mozzarella') || msg.contains('atún')) {
      return '🥟 **Tuna Galician Empanada**\n\n'
          '⏱️ Time: 60 minutes\n'
          '🍽️ Portions: 4\n'
          '🔥 Calories: 430 kcal approx. per portion\n'
          '💪 Protein: 24g\n'
          '🌾 Carbohydrates: 10g\n'
          '🥑 Fats: 32g\n\n'
          '📝 **Filling Ingredients:**\n'
          '- 2 eggs\n'
          '- 1 yellow onion, chopped (110g)\n'
          '- 1 green pepper, chopped (140g)\n'
          '- 1 red pepper, chopped (140g)\n'
          '- 300g tomato sauce\n'
          '- 250g tuna in olive oil, drained\n'
          '- Salt and ground black pepper to taste\n\n'
          '📝 **Dough Ingredients:**\n'
          '- 1 egg\n'
          '- 170g shredded mozzarella cheese\n'
          '- 170g almond flour\n'
          '- 40g cream cheese\n'
          '- Salt to taste\n'
          '- 1 egg yolk for browning\n\n'
          '👨‍🍳 **Filling Preparation:**\n'
          '1. Boil the eggs in boiling water for 10 minutes.\n'
          '2. In a skillet, heat olive oil and sauté the onion and peppers with a pinch of salt for 15 minutes.\n'
          '3. Add the tuna and tomato sauce, mix well and cook 5 more minutes.\n'
          '4. Add the chopped hard-boiled eggs, mix and set aside.\n\n'
          '👨‍🍳 **Dough Preparation:**\n'
          '5. In a bowl, mix the egg, almond flour, and salt.\n'
          '6. In another container, heat the mozzarella and cream cheese in the microwave for 2 minutes.\n'
          '7. Mix well and add to the previous preparation.\n'
          '8. Knead with moistened hands until forming a homogeneous dough.\n\n'
          '👨‍🍳 **Empanada Assembly:**\n'
          '9. Divide the dough into two parts, one larger for the base and another for the lid.\n'
          '10. Spread the base between two sheets of parchment paper.\n'
          '11. Place it on a tray and distribute the filling leaving a free edge.\n'
          '12. Spread the other part of dough and place it on top.\n'
          '13. Seal the edges with a fork.\n'
          '14. Brush the top with the egg yolk.\n'
          '15. Bake at 200 °C for 30 minutes until golden.\n\n'
          '💡 **Nutritional Tip:** This version uses almond flour instead of traditional flour, providing more healthy fats and fewer carbohydrates.';
    }
    if (msg.contains('shrimp') || msg.contains('chorizo') || msg.contains('cauliflower') || msg.contains('camarones')) {
      return '🍤 **Brothy Rice with Chorizo and Shrimp**\n\n'
          '⏱️ Time: 25 minutes\n'
          '🍽️ Portions: 3\n'
          '🔥 Calories: 470 kcal approx. per portion\n'
          '💪 Protein: 29g\n'
          '🌾 Carbohydrates: 11g\n'
          '🥑 Fats: 34g\n\n'
          '📝 **Ingredients:**\n'
          '- 435g uncured chorizo sliced\n'
          '- 2 large garlic cloves, minced\n'
          '- ½ small yellow onion, chopped (55g)\n'
          '- 400g chopped tomatoes\n'
          '- 50g pitted black olives\n'
          '- 340g riced cauliflower\n'
          '- 140g raw peeled shrimp\n'
          '- 1 tsp salt\n'
          '- ½ tsp ground black pepper\n'
          '- 1 tbsp fresh parsley, chopped\n'
          '- 1 yellow lemon cut into wedges\n\n'
          '👨‍🍳 **Preparation:**\n'
          '1. Place the chorizo in a large skillet over very low heat.\n'
          '2. Cook covered for about 10 minutes, stirring occasionally, until browned and fat is released.\n'
          '3. Add the garlic and onion, and cook until the onion is translucent.\n'
          '4. Add the chopped tomatoes and cook covered over medium-low heat for about 3 minutes.\n'
          '5. Incorporate the olives, riced cauliflower, and shrimp.\n'
          '6. Cook covered over medium heat until the shrimp turn pink.\n'
          '7. Season with salt and pepper to taste.\n'
          '8. Add the fresh chopped parsley and mix well.\n'
          '9. Serve hot with lemon wedges.\n\n'
          '💡 **Nutritional Tip:** This version uses riced cauliflower instead of traditional rice, reducing carbohydrates and providing more fiber.';
    }
    if (msg.contains('antipasto') || msg.contains('salad') || msg.contains('salami') || msg.contains('parma') || msg.contains('ensalada')) {
      return '🥗 **Antipasto Salad**\n\n'
          '⏱️ Time: 15 minutes\n'
          '🍽️ Portions: 2\n'
          '🔥 Calories: 410 kcal approx. per portion\n'
          '💪 Protein: 19g\n'
          '🌾 Carbohydrates: 8g\n'
          '🥑 Fats: 33g\n\n'
          '📝 **Ingredients:**\n'
          '- 280g romaine lettuce\n'
          '- 2 tbsp fresh parsley, chopped\n'
          '- 140g mozzarella cheese\n'
          '- 85g Parma ham\n'
          '- 85g salami\n'
          '- 140g canned artichokes\n'
          '- 85g piquillo peppers\n'
          '- 28g sun-dried tomatoes in oil\n'
          '- 3 tbsp olives\n'
          '- 4 tbsp olive oil\n'
          '- 80 ml fresh basil\n'
          '- 1 finely chopped red chili\n'
          '- ½ tbsp sea salt\n\n'
          '👨‍🍳 **Preparation:**\n'
          '1. Chop the romaine lettuce into small pieces.\n'
          '2. Place it on individual plates or on a large tray.\n'
          '3. Add the fresh parsley on top.\n'
          '4. Distribute the mozzarella, Parma ham, salami, artichokes, piquillo peppers, sun-dried tomatoes, and olives over the lettuce.\n'
          '5. In a mortar or small bowl, mix the fresh basil, red chili, and sea salt.\n'
          '6. Mash or mix well to integrate flavors.\n'
          '7. Sprinkle this mixture over the salad.\n'
          '8. Drizzle with olive oil before serving.\n\n'
          '💡 **Nutritional Tip:** This salad combines protein, healthy fats, and fresh vegetables, ideal for a light but very satiating meal.';
    }
    if (msg.contains('scrambled') || msg.contains('mexican') || msg.contains('jalapeño') || msg.contains('keto')) {
      return '🌶️ **Keto Mexican Scrambled Eggs**\n\n'
          '⏱️ Time: 10 minutes\n'
          '🍽️ Portions: 2\n'
          '🔥 Calories: 390 kcal approx. per portion\n'
          '💪 Protein: 22g\n'
          '🌾 Carbohydrates: 5g\n'
          '🥑 Fats: 31g\n\n'
          '📝 **Ingredients:**\n'
          '- 2 tbsp butter\n'
          '- 1 chopped scallion (15g)\n'
          '- 2 finely chopped pickled jalapeños\n'
          '- 1 finely chopped tomato (110g)\n'
          '- 6 large eggs\n'
          '- 120 ml Pepper Jack cheese\n'
          '- Salt and ground black pepper to taste\n\n'
          '👨‍🍳 **Preparation:**\n'
          '1. Melt the butter in a large skillet over medium-high heat.\n'
          '2. Add the scallion, jalapeños, and tomato.\n'
          '3. Cook for 3 to 4 minutes until vegetables soften.\n'
          '4. Beat the eggs in a separate bowl.\n'
          '5. Pour the eggs into the skillet and scramble for 2 minutes.\n'
          '6. Add the Pepper Jack cheese.\n'
          '7. Season with salt and pepper and cook until the cheese is melted and the eggs are ready.\n\n'
          '💡 **Nutritional Tip:** This recipe is high in protein and healthy fats, ideal for a keto or low-carb diet.';
    }
    if (msg.contains('chicken') || msg.contains('olives') || msg.contains('mushrooms') || msg.contains('pollo')) {
      return '🍗 **Chicken with Olives and Mushrooms**\n\n'
          '⏱️ Time: 35 minutes\n'
          '🍽️ Portions: 2\n'
          '🔥 Calories: 440 kcal approx. per portion\n'
          '💪 Protein: 34g\n'
          '🌾 Carbohydrates: 6g\n'
          '🥑 Fats: 30g\n\n'
          '📝 **Ingredients:**\n'
          '- 450g bone-in skin-on chicken breasts\n'
          '- Salt and pepper to taste\n'
          '- 1 tbsp olive oil\n'
          '- 28g butter\n'
          '- 400g sliced mushrooms\n'
          '- 150g pitted and chopped olives\n'
          '- 1 sprig fresh rosemary, chopped\n'
          '- 120 ml water\n\n'
          '👨‍🍳 **Preparation:**\n'
          '1. Season the chicken breasts with salt and pepper on both sides.\n'
          '2. In a large skillet with olive oil, brown them over medium-high heat on both sides.\n'
          '3. Bake the chicken at 180 °C for 20 minutes or until completely cooked.\n'
          '4. Let it rest for a few minutes before slicing to keep its juiciness.\n'
          '5. In the same skillet, add the butter.\n'
          '6. Sauté the mushrooms until soft.\n'
          '7. Add the olives, rosemary, salt, and pepper.\n'
          '8. Cook for a few more minutes and add the water.\n'
          '9. Let the mixture heat up and the flavors integrate well.\n'
          '10. Remove the bones from the chicken, slice it and serve with the olives and mushrooms.\n\n'
          '💡 **Nutritional Tip:** This recipe is rich in protein and healthy fats, while the olives and rosemary provide a lot of flavor without the need for heavy sauces.';
    }
    if (msg.contains('sea bass') || msg.contains('cauliflower purée') || msg.contains('asparagus') || msg.contains('lubina')) {
      return '🐟 **Grilled Sea Bass with Lemon and Cauliflower Purée**\n\n'
          '⏱️ Time: 35 minutes\n'
          '🍽️ Portions: 2\n'
          '🔥 Calories: 450 kcal approx. per portion\n'
          '💪 Protein: 36g\n'
          '🌾 Carbohydrates: 10g\n'
          '🥑 Fats: 28g\n\n'
          '📝 **Fish Ingredients:**\n'
          '- 550g sea bass\n'
          '- 2 tbsp olive oil\n'
          '- 4 tbsp butter\n'
          '- 1 tbsp lemon juice\n'
          '- Salt to taste\n\n'
          '📝 **Cauliflower Purée Ingredients:**\n'
          '- 450g cauliflower florets\n'
          '- 55g cream cheese\n'
          '- 2 tbsp shredded parmesan cheese\n'
          '- Salt and ground black pepper to taste\n\n'
          '📝 **Asparagus and Lemon Ingredients:**\n'
          '- 230g green asparagus\n'
          '- 1 tbsp olive oil\n'
          '- 1 tbsp unsalted butter\n'
          '- 2 lemons cut in half\n'
          '- Salt and ground black pepper to taste\n\n'
          '👨‍🍳 **Fish Preparation:**\n'
          '1. Dry the sea bass fillets with paper towels.\n'
          '2. Make shallow cuts in the skin without reaching the meat.\n'
          '3. Heat the olive oil in a large skillet over medium heat.\n'
          '4. Cook the fillets skin-side down until golden and crispy.\n'
          '5. Season with salt and turn over.\n'
          '6. Add the butter and constantly baste the fish while it cooks.\n'
          '7. Cook until it reaches an internal temperature of 63 °C.\n'
          '8. Add the lemon juice and mix well.\n\n'
          '👨‍🍳 **Cauliflower Purée Preparation:**\n'
          '9. Boil the cauliflower for 5 minutes or until tender.\n'
          '10. Drain and let rest for a few minutes.\n'
          '11. Process the cauliflower with the cream cheese and parmesan until obtaining a creamy purée.\n'
          '12. Season with salt and pepper to taste.\n\n'
          '👨‍🍳 **Asparagus Preparation:**\n'
          '13. Heat the butter and olive oil in a skillet.\n'
          '14. Place the asparagus and lemons with the pulp-side down.\n'
          '15. Cook for 10 to 15 minutes, stirring occasionally.\n'
          '16. Serve the asparagus and squeeze the hot lemon over them.\n\n'
          '💡 **Nutritional Tip:** Sea bass provides lean protein and omega-3, while the cauliflower purée is an excellent low-carb alternative to traditional mashed potatoes.';
    }
    if (msg.contains('fajitas') || msg.contains('mexican') || msg.contains('chicken bowl')) {
      return '🌮 **Keto Chicken Fajita Bowl**\n\n'
          '⏱️ Time: 25 minutes\n'
          '🍽️ Portions: 4\n'
          '🔥 Calories: 520 kcal approx. per portion\n'
          '💪 Protein: 32g\n'
          '🌾 Carbohydrates: 9g\n'
          '🥑 Fats: 38g\n\n'
          '📝 **Ingredients:**\n'
          '- 1 yellow onion (110g)\n'
          '- 1 green pepper (140g)\n'
          '- 85g butter\n'
          '- 650g boneless chicken thighs\n'
          '- 2 tbsp Tex-Mex spice mix\n'
          '- 280g romaine lettuce\n'
          '- 140g Mexican cheese\n'
          '- 2 avocados (400g)\n'
          '- 140g cherry tomatoes\n'
          '- 4 tbsp fresh cilantro\n'
          '- Salt and ground black pepper to taste\n'
          '- 240 ml sour cream (optional)\n\n'
          '👨‍🍳 **Preparation:**\n'
          '1. Chop the lettuce, cherry tomatoes, and avocados. Set aside.\n'
          '2. Cut the onion and green pepper into thin strips.\n'
          '3. On another board or surface, cut the chicken into thin strips.\n'
          '4. Melt the butter in a large skillet over medium-high heat.\n'
          '5. Cook the chicken and season with salt and pepper.\n'
          '6. When almost ready, add the onion, pepper, and Tex-Mex spices.\n'
          '7. Cook a couple more minutes until the chicken is well done and vegetables soft.\n'
          '8. Place the lettuce in a large bowl.\n'
          '9. Add the chicken with vegetables on top.\n'
          '10. Add the shredded cheese, avocado, and tomatoes.\n'
          '11. Finish with fresh cilantro and, if desired, a tablespoon of sour cream.\n\n'
          '💡 **Nutritional Tip:** This recipe is rich in protein, healthy fats, and low in carbohydrates, ideal for a very complete keto meal.';
    }
    if (msg.contains('soup') || msg.contains('saffron') || msg.contains('salmon')) {
      return '🍲 **Saffron Fish Soup with Aioli**\n\n'
          '⏱️ Time: 30 minutes\n'
          '🍽️ Portions: 4\n'
          '🔥 Calories: 420 kcal approx. per portion\n'
          '💪 Protein: 28g\n'
          '🌾 Carbohydrates: 8g\n'
          '🥑 Fats: 30g\n\n'
          '📝 **Soup Ingredients:**\n'
          '- 2 tbsp olive oil\n'
          '- 1 finely chopped yellow onion (110g)\n'
          '- 2 finely chopped garlic cloves\n'
          '- 1 fennel bulb\n'
          '- ½ tbsp tomato paste\n'
          '- 8 cherry tomatoes (140g)\n'
          '- 1 pinch saffron\n'
          '- 475 ml water\n'
          '- 2 fish stock cubes\n'
          '- 300 ml sour cream or heavy cream\n'
          '- 2 tbsp lime juice\n'
          '- Salt and pepper to taste\n'
          '- 650g salmon, trout, or white fish in pieces\n'
          '- Fresh parsley or fresh dill, chopped\n\n'
          '📝 **Aioli Ingredients:**\n'
          '- 120 ml mayonnaise\n'
          '- 2 crushed garlic cloves\n'
          '- 1 tbsp fresh parsley, chopped\n\n'
          '👨‍🍳 **Preparation:**\n'
          '1. In a pot, sauté the onion, garlic, fennel, and saffron with olive oil over medium heat.\n'
          '2. When vegetables soften a bit, add the tomato paste.\n'
          '3. Cut the cherry tomatoes in half and add them to the pot.\n'
          '4. Cook for a few more minutes.\n'
          '5. Add the water and the crumbled fish stock cubes.\n'
          '6. Bring to a boil and simmer for 5 to 10 minutes.\n'
          '7. Season with salt and pepper to taste.\n'
          '8. Add the sour cream and lime juice.\n'
          '9. When it heats up again, carefully incorporate the fish.\n'
          '10. Cook over low heat for 5 to 10 minutes or until the fish is done.\n'
          '11. For the aioli, mix the mayonnaise, crushed garlic, and parsley.\n'
          '12. Serve the soup hot accompanied by the aioli.\n\n'
          '💡 **Nutritional Tip:** This soup provides healthy fats, high-quality protein, and an intense flavor thanks to the saffron and homemade aioli.';
    }
    if (msg.contains('coca') || msg.contains('eggplant') || msg.contains('tuna')) {
      return '🍆 **Eggplant Coca de Recapte**\n\n'
          '⏱️ Time: 1 hour 30 minutes\n'
          '🍽️ Portions: 3\n'
          '🔥 Calories: 460 kcal approx. per portion\n'
          '💪 Protein: 31g\n'
          '🌾 Carbohydrates: 9g\n'
          '🥑 Fats: 32g\n\n'
          '📝 **Escalivada Ingredients:**\n'
          '- 1 red pepper (140g)\n'
          '- 1 eggplant\n'
          '- 1 white onion\n'
          '- 4 garlic cloves (optional)\n'
          '- 2 tbsp olive oil\n'
          '- Coarse salt to taste\n\n'
          '📝 **Coca Ingredients:**\n'
          '- 185g drained canned tuna\n'
          '- 100g shredded parmesan cheese\n'
          '- 1 tbsp psyllium husk powder\n'
          '- 2 large eggs\n'
          '- 1 pinch salt\n'
          '- 1 tsp dried oregano (optional)\n'
          '- 1 tsp garlic powder (optional)\n\n'
          '📝 **Topping:**\n'
          '- 50g anchovies in oil, drained\n\n'
          '👨‍🍳 **Escalivada Preparation:**\n'
          '1. Precalculate the oven to 200 °C.\n'
          '2. Clean and dry the pepper and eggplant.\n'
          '3. Peel the outer layer of the onion and garlic.\n'
          '4. Prick the eggplant with a fork.\n'
          '5. Place all vegetables on a tray and drizzle with olive oil.\n'
          '6. Roast at 170 °C for 30 minutes.\n'
          '7. Turn them over and bake 30 more minutes.\n'
          '8. Remove from the oven and let cool for about 10 minutes.\n'
          '9. Peel the pepper, eggplant, and onion, and cut into strips.\n'
          '10. Extract the roasted garlic if you decide to use them.\n'
          '11. Add a pinch of coarse salt and set aside.\n\n'
          '👨‍🍳 **Coca Preparation:**\n'
          '12. Mix in a bowl the tuna, parmesan, psyllium, eggs, salt, and optionals.\n'
          '13. Spread the dough between two sheets of parchment paper until very thin.\n'
          '14. Place it on a tray and bake at 180 °C for 10 minutes.\n'
          '15. Carefully turn it over and bake 10 more minutes.\n'
          '16. Let cool on a rack so it stays crispier.\n\n'
          '👨‍🍳 **Assembly:**\n'
          '17. Place the escalivada over the coca.\n'
          '18. Add the anchovies on top and serve.\n\n'
          '💡 **Nutritional Tip:** This keto version replaces the traditional dough with a base rich in protein and low in carbohydrates.';
    }
    if (msg.contains('ham') || msg.contains('egg cups') || msg.contains('muffins')) {
      return '🥓 **Ham Egg Cups**\n\n'
          '⏱️ Time: 20 minutes\n'
          '🍽️ Portions: 3\n'
          '🔥 Calories: 290 kcal approx. per portion\n'
          '💪 Protein: 21g\n'
          '🌾 Carbohydrates: 2g\n'
          '🥑 Fats: 21g\n\n'
          '📝 **Ingredients:**\n'
          '- 85g coppa or cured ham slices\n'
          '- 180 ml (85g) shredded cheddar cheese\n'
          '- 6 large eggs\n'
          '- Salt and pepper to taste\n'
          '- Finely chopped fresh basil for garnish (optional)\n\n'
          '👨‍🍳 **Preparation:**\n'
          '1. Precalculate the oven to 200 °C.\n'
          '2. Lightly grease a standard-sized muffin tin.\n'
          '3. Place a slice of ham in each tin, forming a kind of cup.\n'
          '4. If desired, add a bit of cheddar cheese inside each cup.\n'
          '5. Crack an egg into each one.\n'
          '6. Add salt and pepper to taste.\n'
          '7. Bake for 12 to 14 minutes, until the whites are set.\n'
          '8. Serve hot and garnish with fresh basil if desired.\n\n'
          '💡 **Nutritional Tip:** This recipe is ideal for keto breakfasts because it combines protein, healthy fat, and very few carbohydrates.';
    }
    if (msg.contains('piquillo') || msg.contains('cod stuffed') || msg.contains('peppers')) {
      return '🌶️ **Piquillo Peppers Stuffed with Cod**\n\n'
          '⏱️ Time: 40 minutes\n'
          '🍽️ Portions: 3\n'
          '🔥 Calories: 360 kcal approx. per portion\n'
          '💪 Protein: 27g\n'
          '🌾 Carbohydrates: 7g\n'
          '🥑 Fats: 24g\n\n'
          '📝 **Stuffed Peppers Ingredients:**\n'
          '- 20 ml olive oil\n'
          '- ½ white onion, chopped\n'
          '- 2 garlic cloves, peeled and crushed\n'
          '- 450g desalted boneless cod\n'
          '- ½ tsp ground nutmeg\n'
          '- 20 ml whipping cream\n'
          '- Salt and black pepper to taste\n'
          '- 7 piquillo peppers\n'
          '- 60 ml fresh parsley\n\n'
          '📝 **Sauce Ingredients:**\n'
          '- 1 tbsp olive oil\n'
          '- ½ white onion, chopped\n'
          '- 50 ml white wine\n'
          '- 100 ml whipping cream\n'
          '- 8 piquillo peppers\n'
          '- Salt and black pepper to taste\n\n'
          '👨‍🍳 **Filling Preparation:**\n'
          '1. Heat half the oil in a skillet over medium-high heat.\n'
          '2. Add the onion and garlic, and sauté for 10 minutes.\n'
          '3. Add the cod and cook 3 minutes per side until it flakes easily.\n'
          '4. Remove from heat and let cool slightly.\n'
          '5. Place the cod, onion, and cooking oil in a processor or blender.\n'
          '6. Season with salt and pepper to taste and blend.\n'
          '7. Gradually add the rest of the oil while still blending to achieve a creamy texture.\n'
          '8. Incorporate the nutmeg, cream, and parsley.\n'
          '9. Blend briefly and set aside in the refrigerator.\n\n'
          '👨‍🍳 **Sauce Preparation:**\n'
          '10. In a saucepan, heat the oil and sauté the onion with a pinch of salt for 10 minutes.\n'
          '11. Add the white wine and cook 2 or 3 minutes until alcohol evaporates.\n'
          '12. Incorporate the cream and piquillo peppers.\n'
          '13. Cook over medium-low heat for 5 minutes.\n'
          '14. Blend until obtaining a creamy and homogeneous sauce.\n\n'
          '👨‍🍳 **Assembly:**\n'
          '15. Stuff the peppers with the cod brandade using a spoon or pastry bag.\n'
          '16. Serve over a bed of sauce and cover with more sauce on top.\n\n'
          '💡 **Nutritional Tip:** This recipe provides high-quality protein and healthy fats, besides a very intense flavor with a creamy and elegant texture.';
    }
    if (msg.contains('pancakes') || msg.contains('blueberries') || msg.contains('keto')) {
      return '🥞 **Blueberry Pancakes**\n\n'
          '⏱️ Time: 20 minutes\n'
          '🍽️ Portions: 4\n'
          '🔥 Calories: 340 kcal approx. per portion\n'
          '💪 Protein: 13g\n'
          '🌾 Carbohydrates: 8g\n'
          '🥑 Fats: 27g\n\n'
          '📝 **Ingredients:**\n'
          '- 6 eggs\n'
          '- 110g cream cheese\n'
          '- 85g melted butter\n'
          '- 160 ml (75g) almond flour\n'
          '- 160 ml (70g) oat fiber\n'
          '- 2 tsp baking powder\n'
          '- Zest of ½ lemon\n'
          '- 1 pinch salt (optional)\n'
          '- 85g (140 ml) fresh blueberries\n\n'
          '👨‍🍳 **Preparation:**\n'
          '1. In a bowl, beat the eggs, cream cheese, and melted butter.\n'
          '2. In another container, mix the almond flour, oat fiber, baking powder, lemon zest, and salt.\n'
          '3. Add the dry ingredients to the egg mixture and combine well until obtaining a smooth dough.\n'
          '4. Let the mixture rest for a few minutes.\n'
          '5. Heat a non-stick skillet over medium heat.\n'
          '6. Pour small portions of dough to form the pancakes.\n'
          '7. Cook for a few minutes and carefully add some blueberries on top.\n'
          '8. Flip and cook for a few more minutes until golden brown.\n'
          '9. Serve with whipped cream or browned butter if desired.\n\n'
          '💡 **Nutritional Tip:** These pancakes are a low-carb option rich in healthy fats, ideal for keto breakfasts or sweet cravings without going off plan.';
    }
    if (msg.contains('pork') || msg.contains('secreto') || msg.contains('iberico') || msg.contains('escalivada')) {
      return '🥩 **Pork Secreto with Escalivada**\n\n'
          '⏱️ Time: 1 hour 20 minutes\n'
          '🍽️ Portions: 4\n'
          '🔥 Calories: 540 kcal approx. per portion\n'
          '💪 Protein: 34g\n'
          '🌾 Carbohydrates: 9g\n'
          '🥑 Fats: 40g\n\n'
          '📝 **Ingredients:**\n'
          '- 1 red pepper (140g)\n'
          '- 1 eggplant\n'
          '- 1 white onion\n'
          '- 2 tbsp olive oil\n'
          '- 2 garlic cloves (optional)\n'
          '- 600g pork secreto, ideally Iberico\n\n'
          '👨‍🍳 **Escalivada Preparation:**\n'
          '1. Precalculate the oven to 200 °C.\n'
          '2. Clean and dry the pepper and eggplant.\n'
          '3. Peel the outer layer of the onion and garlic.\n'
          '4. Prick the eggplant with a fork.\n'
          '5. Place all vegetables on a baking tray and drizzle with olive oil.\n'
          '6. Roast at 170 °C for 30 minutes.\n'
          '7. Turn them over and roast another 30 minutes.\n'
          '8. Remove from the oven and let cool for about 10 minutes.\n'
          '9. Peel the pepper, eggplant, and onion, and cut into strips.\n'
          '10. Extract the roasted garlic if you decide to use them.\n'
          '11. Add a pinch of coarse salt and set aside.\n\n'
          '👨‍🍳 **Pork Secreto Preparation:**\n'
          '12. Well heat a skillet over medium-high heat.\n'
          '13. Cook the pork secreto for 3 or 4 minutes per side.\n'
          '14. It should be golden on the outside and slightly pink on the inside.\n'
          '15. Remove from heat and cut into strips.\n'
          '16. Serve along with a portion of escalivada.\n\n'
          '💡 **Nutritional Tip:** Pork secreto is a juicy and very tasty cut, ideal for a keto meal rich in protein and healthy fats.';
    }

    if (msg.contains('chicken') || msg.contains('protein') || msg.contains('pollo')) {
      return '🍽️ **Grilled Chicken Breast with Vegetables**\n\n'
          '⏱️ Time: 25 minutes\n'
          '🍽️ Portions: 2\n'
          '🔥 Calories: 285 kcal per portion\n'
          '💪 Protein: 38g\n'
          '🌾 Carbohydrates: 12g\n'
          '🥑 Fats: 8g\n\n'
          '📝 **Ingredients:**\n'
          '- 300g chicken breast\n'
          '- 1 zucchini\n'
          '- 1 red pepper\n'
          '- Broccoli to taste\n'
          '- Olive oil\n'
          '- Garlic, salt, pepper\n\n'
          '👨‍🍳 **Preparation:**\n'
          '1. Season the chicken with garlic, salt, and pepper\n'
          '2. Cook in hot skillet 5 min per side\n'
          '3. Cut vegetables into medium pieces\n'
          '4. Sauté with a bit of olive oil\n'
          '5. Serve sliced chicken over vegetables\n\n'
          '💡 **Nutritional Tip:** Chicken breast is the leanest protein source with only 3.6g of fat per 100g.';
    }

    return '🍽️ **Mediterranean Quinoa Bowl**\n\n'
        '⏱️ Time: 20 minutes\n'
        '🍽️ Portions: 2\n'
        '🔥 Calories: 350 kcal per portion\n'
        '💪 Protein: 15g\n'
        '🌾 Carbohydrates: 42g\n'
        '🥑 Fats: 14g\n\n'
        '📝 **Ingredients:**\n'
        '- 150g quinoa\n'
        '- 1 cucumber\n'
        '- Cherry tomatoes\n'
        '- Avocado\n'
        '- Feta cheese\n'
        '- Olive oil and lemon\n\n'
        '👨‍🍳 **Preparation:**\n'
        '1. Cook quinoa according to instructions\n'
        '2. Chop cucumber, tomatoes, and avocado\n'
        '3. Mix everything in a bowl\n'
        '4. Add crumbled feta cheese\n'
        '5. Dress with olive oil and lemon\n\n'
        '💡 **Nutritional Tip:** Quinoa is one of the few grains that contains complete protein.';
  }

  String _getDaySummaryResponse(String? ctx) {
    if (ctx != null && ctx.isNotEmpty) {
      return '📊 **Your Day Summary**\n\n$ctx\n\n'
          '💡 **Recommendation:** Keep logging your meals for a more precise analysis. You are doing great!';
    }
    return '📊 **Your Day Summary**\n\nYou haven\'t logged any meals today yet. '
        'Go to the Meals section and start logging so I can analyze your progress!\n\n'
        '💡 **Tip:** Logging your meals consistently is the first step toward your goals.';
  }
}

final geminiServiceProvider = Provider<GeminiService>((ref) {
  final service = GeminiService();
  service.initialize();
  return service;
});
