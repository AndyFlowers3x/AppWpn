import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutri_app/core/services/gemini_service.dart';
import 'package:nutri_app/features/meals/presentation/providers/meals_provider.dart';
import 'package:nutri_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:nutri_app/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:nutri_app/shared/models/user_profile.dart';
import 'package:nutri_app/core/constants/app_strings.dart';
import 'package:nutri_app/features/settings/presentation/providers/settings_provider.dart';
import 'package:nutri_app/features/settings/domain/models/settings_model.dart';
import 'package:nutri_app/features/meal_plan/presentation/providers/meal_plan_provider.dart';
import 'package:nutri_app/shared/widgets/animations/fade_in_widget.dart';
import 'package:nutri_app/core/utils/nutrition_logic.dart';
import 'package:nutri_app/features/meal_plan/presentation/widgets/day_plan_widget.dart';
import 'package:nutri_app/shared/models/food_item.dart';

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
            text: 'Hello! I am **NutriBot** 🥦 Your AI nutrition assistant.\n\n'
                  'I can help you with:\n'
                  '• 🍳 Healthy recipes\n'
                  '• 📊 Analysis of your day\n'
                  '• 💡 Dynamic insights\n\n'
                  'Type your question or use the quick buttons below.',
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
  // Rebuild on user change to avoid data leakage
  ref.watch(authProvider);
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
      name: 'Mediterranean Quinoa Bowl',
      calories: 350,
      protein: 15,
      carbs: 42,
      fat: 14,
      prepTime: 20,
      portions: 2,
      category: 'Lunch',
      ingredients: [
        '150g quinoa',
        '1 cucumber',
        'Cherry tomatoes',
        '½ avocado',
        '60g feta cheese',
        '2 tbsp olive oil',
        'Lemon to taste',
        'Fresh herbs',
      ],
      steps: [
        'Cook quinoa according to package instructions',
        'Dice cucumber, tomatoes, and avocado',
        'Mix cold quinoa with vegetables',
        'Add crumbled feta cheese',
        'Dress with olive oil and lemon',
        'Serve cold or at room temperature',
      ],
      tip: 'Quinoa is one of the few grains with complete protein.',
    ),
    RecipeCard(
      emoji: '🍗',
      name: 'Grilled Chicken Breast',
      calories: 285,
      protein: 38,
      carbs: 12,
      fat: 8,
      prepTime: 25,
      portions: 2,
      category: 'Dinner',
      ingredients: [
        '300g chicken breast',
        '1 zucchini',
        '1 red bell pepper',
        'Broccoli to taste',
        '1 tbsp olive oil',
        '2 cloves garlic',
        'Salt and pepper',
        'Paprika to taste',
      ],
      steps: [
        'Season chicken with garlic, salt, pepper, and paprika',
        'Cook in hot pan 5 min per side',
        'Cut vegetables into medium pieces',
        'Sauté with olive oil for 8 minutes',
        'Serve sliced chicken over vegetables',
        'Add lemon to taste to serve',
      ],
      tip:
          'Chicken breast is the leanest protein source with only 3.6g of fat per 100g.',
    ),
    RecipeCard(
      emoji: '🥞',
      name: 'Oatmeal Protein Pancakes',
      calories: 290,
      protein: 22,
      carbs: 35,
      fat: 7,
      prepTime: 15,
      portions: 2,
      category: 'Breakfast',
      ingredients: [
        '100g rolled oats',
        '2 eggs',
        '1 scoop vanilla protein',
        '½ ripe banana',
        '100ml milk',
        '1 tsp baking powder',
        'Cinnamon to taste',
        'Strawberries to decorate',
      ],
      steps: [
        'Blend all ingredients together',
        'Heat a non-stick pan over medium heat',
        'Pour ¼ cup of batter per pancake',
        'Cook 2-3 min until bubbling',
        'Flip and cook 1-2 min more',
        'Serve with strawberries and light honey',
      ],
      tip:
          'Adding protein powder increases protein content without altering taste.',
    ),
    RecipeCard(
      emoji: '🥑',
      name: 'Avocado Toast with Poached Egg',
      calories: 320,
      protein: 14,
      carbs: 28,
      fat: 18,
      prepTime: 10,
      portions: 2,
      category: 'Breakfast',
      ingredients: [
        '2 slices whole wheat bread',
        '1 ripe avocado',
        '2 eggs',
        '1 lemon',
        'Red pepper flakes',
        'Sea salt and pepper',
        'Cilantro sprouts',
        '1 tsp white vinegar',
      ],
      steps: [
        'Toast the whole wheat bread until golden brown',
        'Mash the avocado with lemon, salt, and pepper',
        'Boil water with vinegar over medium heat',
        'Form a whirlpool and add the egg',
        'Cook for 3 min for a runny yolk',
        'Spread avocado, place the egg, and add pepper flakes',
      ],
      tip:
          'Avocado provides monounsaturated fats that improve vitamin absorption.',
    ),
    RecipeCard(
      emoji: '🍲',
      name: 'Lentil Soup with Spinach',
      calories: 220,
      protein: 16,
      carbs: 32,
      fat: 4,
      prepTime: 35,
      portions: 4,
      category: 'Lunch',
      ingredients: [
        '200g red lentils',
        '2 cups fresh spinach',
        '2 carrots',
        '1 onion',
        '3 cloves garlic',
        '1 tsp turmeric',
        '1 tsp cumin',
        '1L vegetable broth',
      ],
      steps: [
        'Sauté onion and garlic in a large pot',
        'Add chopped carrot and cook for 3 min',
        'Incorporate lentils, turmeric, and cumin',
        'Pour in the broth and bring to a boil',
        'Cook for 20 min until lentils are tender',
        'Add spinach and cook for 2 more min',
      ],
      tip:
          'Red lentils have more protein than many cuts of meat and are rich in iron.',
    ),
    RecipeCard(
      emoji: '🐟',
      name: 'Lemon Salmon with Asparagus',
      calories: 380,
      protein: 35,
      carbs: 8,
      fat: 22,
      prepTime: 20,
      portions: 2,
      category: 'Dinner',
      ingredients: [
        '2 salmon fillets (180g each)',
        '300g green asparagus',
        '2 tbsp olive oil',
        '2 lemons',
        '4 cloves garlic',
        'Fresh dill',
        'Salt and pepper',
        '1 tbsp butter',
      ],
      steps: [
        'Preheat oven to 200°C',
        'Place salmon in aluminum foil',
        'Add garlic, lemon, and dill on top',
        'Wrap and bake for 15 min',
        'Sauté asparagus with butter and garlic',
        'Serve salmon with asparagus',
      ],
      tip:
          'Salmon is rich in omega-3 which reduces inflammation and improves cardiovascular health.',
    ),
    RecipeCard(
      emoji: '🌮',
      name: 'Keto Chicken Lettuce Tacos',
      calories: 310,
      protein: 32,
      carbs: 9,
      fat: 16,
      prepTime: 20,
      portions: 4,
      category: 'Dinner',
      ingredients: [
        '400g cooked shredded chicken',
        '8 large lettuce leaves',
        '1 avocado',
        '1 tomato',
        '½ red onion',
        '1 lemon',
        'Fresh cilantro',
        'Jalapeño pepper to taste',
      ],
      steps: [
        'Season chicken with cumin, garlic, and paprika',
        'Heat chicken in a pan for 5 minutes',
        'Prepare pico de gallo with tomato, onion, and lemon',
        'Wash and dry lettuce leaves',
        'Place chicken in the lettuce',
        'Add guacamole, pico de gallo, and cilantro',
      ],
      tip:
          'Using lettuce as a "tortilla" reduces carbs to nearly zero while keeping all the protein.',
    ),
    RecipeCard(
      emoji: '🍳',
      name: 'Spanish Omelette with Vegetables',
      calories: 260,
      protein: 18,
      carbs: 22,
      fat: 12,
      prepTime: 30,
      portions: 4,
      category: 'Lunch',
      ingredients: [
        '6 large eggs',
        '3 medium potatoes',
        '1 green bell pepper',
        '1 onion',
        '1 zucchini',
        '3 tbsp olive oil',
        'Salt and pepper',
        'Herbs de Provence',
      ],
      steps: [
        'Peel and slice potatoes thinly',
        'Fry potatoes and onion gently in oil',
        'Add diced bell pepper and zucchini',
        'Beat eggs with salt and pepper',
        'Pour eggs over the potato mixture',
        'Flip the omelette halfway through cooking',
      ],
      tip:
          'Eggs contain all 9 essential amino acids in optimal proportions.',
    ),
    RecipeCard(
      emoji: '🥤',
      name: 'Energizing Green Smoothie',
      calories: 180,
      protein: 8,
      carbs: 30,
      fat: 4,
      prepTime: 5,
      portions: 1,
      category: 'Breakfast',
      ingredients: [
        '2 cups baby spinach',
        '1 frozen banana',
        '½ green apple',
        '1 tsp fresh ginger',
        '300ml almond milk',
        '1 tbsp chia seeds',
        '½ lemon (juice)',
        '1 tbsp green protein powder',
      ],
      steps: [
        'Wash spinach well',
        'Peel and chop banana and apple',
        'Add all ingredients to blender',
        'Blend at high speed for 60 seconds',
        'Adjust consistency with more milk if needed',
        'Serve immediately to preserve nutrients',
      ],
      tip:
          'Spinach is nearly undetectable in taste but provides iron, magnesium, and vitamins.',
    ),
    RecipeCard(
      emoji: '🫙',
      name: 'Overnight Oats with Berries',
      calories: 340,
      protein: 18,
      carbs: 48,
      fat: 9,
      prepTime: 5,
      portions: 1,
      category: 'Breakfast',
      ingredients: [
        '80g rolled oats',
        '200ml skim milk',
        '100g Greek yogurt',
        '1 tbsp natural honey',
        '100g mixed berries',
        '1 tbsp chia seeds',
        '½ tsp vanilla extract',
        'Chopped almonds',
      ],
      steps: [
        'Mix oats with chia in a jar',
        'Add milk and yogurt',
        'Incorporate honey and vanilla and mix well',
        'Refrigerate at least 4 hours or overnight',
        'In the morning, add the berries',
        'Garnish with chopped almonds and serve',
      ],
      tip:
          'Oats with dairy protein keep you full for up to 5 hours after breakfast.',
    ),
    RecipeCard(
      emoji: '🥩',
      name: 'Lean Beef Stir-fry with Vegetables',
      calories: 320,
      protein: 34,
      carbs: 12,
      fat: 14,
      prepTime: 20,
      portions: 2,
      category: 'Dinner',
      ingredients: [
        '250g lean sirloin',
        '1 cup broccoli',
        '1 bell pepper of each color',
        '1 red onion',
        '3 cloves garlic',
        '2 tbsp low-sodium soy sauce',
        '1 tbsp sesame oil',
        'Grated fresh ginger',
      ],
      steps: [
        'Cut meat into thin strips against the grain',
        'Marinate with soy, garlic, and ginger for 10 min',
        'Heat wok over very high heat',
        'Stir-fry meat for 2-3 min and reserve',
        'Stir-fry vegetables for 3 min in sesame oil',
        'Combine meat with vegetables and serve',
      ],
      tip:
          'Lean meat provides zinc and heme iron, with greater bioavailability than vegetable iron.',
    ),
    RecipeCard(
      emoji: '🫐',
      name: 'Yogurt Parfait with Granola',
      calories: 280,
      protein: 20,
      carbs: 38,
      fat: 8,
      prepTime: 5,
      portions: 1,
      category: 'Snack',
      ingredients: [
        '200g 0% Greek yogurt',
        '60g natural sugar-free granola',
        '100g fresh blueberries',
        '1 tbsp honey',
        '1 tbsp almond butter',
        '1 tsp vanilla extract',
        'Pumpkin seeds',
        'Unsweetened shredded coconut',
      ],
      steps: [
        'Mix yogurt with vanilla',
        'In a transparent glass, place a layer of yogurt',
        'Add granola as the second layer',
        'Add fresh blueberries',
        'Repeat layers to the top',
        'Finish with honey and pumpkin seeds',
      ],
      tip:
          'Greek yogurt has double the protein of regular yogurt thanks to the straining process.',
    ),
    RecipeCard(
      emoji: '🥘',
      name: 'Chickpea Coconut Curry',
      calories: 300,
      protein: 14,
      carbs: 38,
      fat: 12,
      prepTime: 30,
      portions: 4,
      category: 'Lunch',
      ingredients: [
        '400g cooked chickpeas',
        '400ml light coconut milk',
        '400g crushed tomatoes',
        '1 onion',
        '4 cloves garlic',
        '2 tbsp red curry paste',
        '1 tsp turmeric',
        '1 tbsp coconut oil',
      ],
      steps: [
        'Sauté onion and garlic in coconut oil',
        'Add curry paste and turmeric',
        'Incorporate tomatoes and cook for 5 min',
        'Pour in coconut milk and mix well',
        'Add chickpeas and simmer for 15 min',
        'Serve with brown rice or naan bread',
      ],
      tip:
          'Turmeric has potent anti-inflammatory and antioxidant properties thanks to curcumin.',
    ),
    RecipeCard(
      emoji: '🍱',
      name: 'Tuna Bowl with Brown Rice',
      calories: 410,
      protein: 38,
      carbs: 45,
      fat: 9,
      prepTime: 15,
      portions: 2,
      category: 'Lunch',
      ingredients: [
        '2 cans tuna in water',
        '200g cooked brown rice',
        '1 Japanese cucumber',
        '½ avocado',
        '2 tbsp ponzu sauce',
        '1 tbsp light mayo',
        'Sesame seeds',
        'Nori seaweed strips',
      ],
      steps: [
        'Cook brown rice and let cool',
        'Drain tuna well',
        'Slice cucumber into half moons',
        'Dice avocado',
        'Place rice at the bottom of the bowl',
        'Arrange ingredients on top and add sauce',
      ],
      tip:
          'Tuna in water is one of the most economical and complete protein sources on the market.',
    ),
    RecipeCard(
      emoji: '🫚',
      name: 'Healthy Chicken Caesar Salad',
      calories: 330,
      protein: 36,
      carbs: 14,
      fat: 14,
      prepTime: 20,
      portions: 2,
      category: 'Lunch',
      ingredients: [
        '300g cooked chicken breast',
        '1 large Romaine lettuce',
        '50g parmesan cheese',
        '30g whole wheat croutons',
        '3 tbsp light Caesar dressing',
        '1 lemon',
        'Garlic powder',
        'Anchovies (optional)',
      ],
      steps: [
        'Cut chicken into strips and season',
        'Grill chicken until golden',
        'Chop Romaine lettuce into large pieces',
        'Mix with Caesar dressing',
        'Add hot chicken on top',
        'Finish with parmesan and croutons',
      ],
      tip:
          'Romaine lettuce has more than double the vitamin K of iceberg lettuce.',
    ),

    RecipeCard(
      emoji: '🥗',
      name: 'Quinoa Salad with Roasted Veggies',
      calories: 320,
      protein: 12,
      carbs: 45,
      fat: 10,
      prepTime: 25,
      portions: 2,
      category: 'Lunch',
      ingredients: [
        '100g quinoa',
        '1 zucchini',
        '1 bell pepper',
        'Olive oil',
        'Lemon juice',
      ],
      steps: [
        'Cook quinoa',
        'Roast vegetables in the oven',
        'Mix together and dress with lemon juice'
      ],
      tip: 'Quinoa is a great gluten-free carb source.',
    ),
    RecipeCard(
      emoji: '🥣',
      name: 'Greek Yogurt Parfait',
      calories: 250,
      protein: 15,
      carbs: 30,
      fat: 5,
      prepTime: 5,
      portions: 1,
      category: 'Breakfast',
      ingredients: [
        '200g Greek yogurt',
        'Handful of mixed berries',
        '1 tbsp honey',
        '2 tbsp granola',
      ],
      steps: [
        'Layer yogurt in a glass',
        'Add berries and granola',
        'Drizzle with honey'
      ],
      tip: 'Greek yogurt is rich in probiotics for gut health.',
    ),
    RecipeCard(
      emoji: '🥑',
      name: 'Avocado and Egg Toast',
      calories: 300,
      protein: 14,
      carbs: 25,
      fat: 15,
      prepTime: 10,
      portions: 1,
      category: 'Breakfast',
      ingredients: [
        '1 slice whole grain bread',
        '1/2 avocado',
        '1 egg',
        'Salt and pepper',
      ],
      steps: [
        'Toast the bread',
        'Mash the avocado and spread it',
        'Fry or poach the egg and place on top'
      ],
      tip: 'Avocados are packed with healthy monounsaturated fats.',
    ),
    RecipeCard(
      emoji: '🍲',
      name: 'Lentil and Vegetable Stew',
      calories: 350,
      protein: 18,
      carbs: 50,
      fat: 8,
      prepTime: 40,
      portions: 4,
      category: 'Dinner',
      ingredients: [
        '200g lentils',
        '2 carrots',
        '1 onion',
        'Vegetable broth',
        'Spices',
      ],
      steps: [
        'Sauté onions and carrots',
        'Add lentils and broth',
        'Simmer until lentils are tender'
      ],
      tip: 'Lentils are an excellent source of plant-based iron.',
    ),
    RecipeCard(
      emoji: '🐟',
      name: 'Baked Salmon with Asparagus',
      calories: 400,
      protein: 35,
      carbs: 10,
      fat: 20,
      prepTime: 20,
      portions: 2,
      category: 'Dinner',
      ingredients: [
        '2 salmon fillets',
        'Bunch of asparagus',
        'Olive oil',
        'Lemon',
        'Salt and pepper',
      ],
      steps: [
        'Place salmon and asparagus on a baking sheet',
        'Drizzle with oil and season',
        'Bake at 400°F for 15 minutes'
      ],
      tip: 'Salmon provides essential omega-3 fatty acids.',
    ),
    RecipeCard(
      emoji: '🍗',
      name: 'Chicken and Broccoli Stir-Fry',
      calories: 350,
      protein: 40,
      carbs: 15,
      fat: 12,
      prepTime: 20,
      portions: 2,
      category: 'Lunch',
      ingredients: [
        '300g chicken breast',
        '2 cups broccoli florets',
        'Soy sauce',
        'Ginger',
        'Garlic',
      ],
      steps: [
        'Cook chicken in a wok',
        'Add broccoli and seasonings',
        'Stir-fry until tender-crisp'
      ],
      tip: 'Broccoli is high in vitamin C and fiber.',
    ),
    RecipeCard(
      emoji: '🌯',
      name: 'Black Bean and Corn Burrito',
      calories: 420,
      protein: 15,
      carbs: 60,
      fat: 10,
      prepTime: 15,
      portions: 2,
      category: 'Lunch',
      ingredients: [
        '1 can black beans',
        '1 cup corn',
        'Whole wheat tortillas',
        'Salsa',
      ],
      steps: [
        'Mix beans, corn, and salsa',
        'Warm tortillas',
        'Fill and roll'
      ],
      tip: 'Black beans provide a great mix of protein and complex carbs.',
    ),
    RecipeCard(
      emoji: '🍝',
      name: 'Zucchini Noodles with Pesto',
      calories: 280,
      protein: 8,
      carbs: 12,
      fat: 22,
      prepTime: 15,
      portions: 2,
      category: 'Dinner',
      ingredients: [
        '2 large zucchinis',
        '1/2 cup basil pesto',
        'Cherry tomatoes',
        'Parmesan cheese',
      ],
      steps: [
        'Spiralize zucchinis',
        'Toss with pesto',
        'Top with tomatoes and cheese'
      ],
      tip: 'Zucchini noodles are a great low-carb alternative to pasta.',
    ),
    RecipeCard(
      emoji: '🥪',
      name: 'Turkey and Hummus Wrap',
      calories: 320,
      protein: 25,
      carbs: 30,
      fat: 12,
      prepTime: 10,
      portions: 1,
      category: 'Lunch',
      ingredients: [
        'Whole wheat wrap',
        'Sliced turkey breast',
        'Hummus',
        'Spinach',
      ],
      steps: [
        'Spread hummus on wrap',
        'Add turkey and spinach',
        'Roll tightly and cut in half'
      ],
      tip: 'Hummus adds flavor and healthy fats to your wrap.',
    ),
    RecipeCard(
      emoji: '🥚',
      name: 'Veggie Omelet',
      calories: 250,
      protein: 20,
      carbs: 5,
      fat: 15,
      prepTime: 10,
      portions: 1,
      category: 'Breakfast',
      ingredients: [
        '2 eggs',
        'Spinach',
        'Mushrooms',
        'Bell peppers',
        'Salt and pepper',
      ],
      steps: [
        'Whisk eggs',
        'Cook veggies in a pan',
        'Pour eggs over veggies and fold when set'
      ],
      tip: 'Omelets are a great way to sneak in extra vegetables early in the day.',
    ),
    RecipeCard(
      emoji: '🥤',
      name: 'Berry Protein Smoothie',
      calories: 280,
      protein: 25,
      carbs: 35,
      fat: 4,
      prepTime: 5,
      portions: 1,
      category: 'Snack',
      ingredients: [
        '1 scoop protein powder',
        '1 cup mixed berries',
        '1 cup almond milk',
        'Handful of spinach',
      ],
      steps: [
        'Add all ingredients to blender',
        'Blend until smooth',
      ],
      tip: 'Smoothies are perfect for post-workout recovery.',
    ),
    RecipeCard(
      emoji: '🥗',
      name: 'Chickpea Salad',
      calories: 300,
      protein: 12,
      carbs: 40,
      fat: 10,
      prepTime: 10,
      portions: 2,
      category: 'Lunch',
      ingredients: [
        '1 can chickpeas',
        'Cucumber',
        'Red onion',
        'Feta cheese',
        'Vinaigrette',
      ],
      steps: [
        'Chop veggies',
        'Mix with rinsed chickpeas',
        'Toss with dressing and cheese'
      ],
      tip: 'Chickpeas are a filling source of fiber and protein.',
    ),
    RecipeCard(
      emoji: '🥘',
      name: 'Sweet Potato and Black Bean Chili',
      calories: 380,
      protein: 15,
      carbs: 65,
      fat: 5,
      prepTime: 45,
      portions: 4,
      category: 'Dinner',
      ingredients: [
        '2 sweet potatoes',
        '1 can black beans',
        '1 can diced tomatoes',
        'Chili powder',
        'Cumin',
      ],
      steps: [
        'Chop sweet potatoes',
        'Simmer all ingredients together until potatoes are tender',
      ],
      tip: 'Sweet potatoes are packed with beta-carotene.',
    ),
    RecipeCard(
      emoji: '🥪',
      name: 'Tuna Salad Sandwich',
      calories: 350,
      protein: 30,
      carbs: 30,
      fat: 10,
      prepTime: 10,
      portions: 1,
      category: 'Lunch',
      ingredients: [
        '1 can tuna',
        'Greek yogurt (instead of mayo)',
        'Celery',
        'Whole wheat bread',
      ],
      steps: [
        'Mix tuna, yogurt, and chopped celery',
        'Serve on toasted bread',
      ],
      tip: 'Using Greek yogurt instead of mayo boosts protein and lowers fat.',
    ),
    RecipeCard(
      emoji: '🥣',
      name: 'Oatmeal with Almonds and Apples',
      calories: 300,
      protein: 10,
      carbs: 45,
      fat: 10,
      prepTime: 10,
      portions: 1,
      category: 'Breakfast',
      ingredients: [
        '1/2 cup oats',
        '1 apple, chopped',
        '2 tbsp almonds',
        'Cinnamon',
      ],
      steps: [
        'Cook oats',
        'Top with apples, almonds, and cinnamon',
      ],
      tip: 'Apples add natural sweetness and fiber.',
    ),
    RecipeCard(
      emoji: '🍗',
      name: 'Baked Lemon Herb Chicken',
      calories: 300,
      protein: 45,
      carbs: 2,
      fat: 10,
      prepTime: 35,
      portions: 4,
      category: 'Dinner',
      ingredients: [
        '4 chicken breasts',
        'Lemon juice',
        'Olive oil',
        'Mixed herbs',
      ],
      steps: [
        'Marinate chicken',
        'Bake at 375°F for 25-30 minutes',
      ],
      tip: 'Marinating chicken keeps it juicy and flavorful without adding many calories.',
    ),
    RecipeCard(
      emoji: '🥗',
      name: 'Caprese Salad',
      calories: 250,
      protein: 15,
      carbs: 5,
      fat: 18,
      prepTime: 10,
      portions: 2,
      category: 'Snack',
      ingredients: [
        'Tomatoes',
        'Fresh mozzarella',
        'Basil leaves',
        'Balsamic glaze',
      ],
      steps: [
        'Slice tomatoes and cheese',
        'Layer with basil',
        'Drizzle with balsamic',
      ],
      tip: 'A simple, classic salad that is rich in calcium.',
    ),
    RecipeCard(
      emoji: '🍲',
      name: 'Minestrone Soup',
      calories: 200,
      protein: 8,
      carbs: 35,
      fat: 3,
      prepTime: 40,
      portions: 6,
      category: 'Dinner',
      ingredients: [
        'Mixed vegetables (carrots, celery, zucchini)',
        'Kidney beans',
        'Pasta',
        'Vegetable broth',
      ],
      steps: [
        'Chop veggies and simmer in broth',
        'Add beans and pasta near the end',
      ],
      tip: 'Soups are a great way to feel full on fewer calories.',
    ),
    RecipeCard(
      emoji: '🥪',
      name: 'Egg Salad Lettuce Wraps',
      calories: 220,
      protein: 15,
      carbs: 5,
      fat: 15,
      prepTime: 15,
      portions: 2,
      category: 'Lunch',
      ingredients: [
        '4 hard-boiled eggs',
        'Greek yogurt',
        'Mustard',
        'Lettuce leaves',
      ],
      steps: [
        'Chop eggs and mix with yogurt and mustard',
        'Serve in lettuce leaves',
      ],
      tip: 'Lettuce wraps are a great low-carb alternative to bread.',
    ),
    RecipeCard(
      emoji: '🍎',
      name: 'Apple and Peanut Butter',
      calories: 200,
      protein: 5,
      carbs: 20,
      fat: 10,
      prepTime: 2,
      portions: 1,
      category: 'Snack',
      ingredients: [
        '1 apple',
        '2 tbsp peanut butter',
      ],
      steps: [
        'Slice apple',
        'Dip in peanut butter',
      ],
      tip: 'A perfect balance of carbs, fat, and protein for a quick snack.',
    ),
    RecipeCard(
      emoji: '🍤',
      name: 'Shrimp and Quinoa Salad',
      calories: 350,
      protein: 30,
      carbs: 40,
      fat: 8,
      prepTime: 20,
      portions: 2,
      category: 'Dinner',
      ingredients: [
        '300g shrimp',
        '1 cup cooked quinoa',
        'Cherry tomatoes',
        'Lemon vinaigrette',
      ],
      steps: [
        'Cook shrimp',
        'Toss with quinoa and tomatoes',
        'Dress with vinaigrette',
      ],
      tip: 'Shrimp is a low-calorie, high-protein seafood option.',
    ),
    RecipeCard(
      emoji: '🥣',
      name: 'Chia Seed Pudding',
      calories: 250,
      protein: 8,
      carbs: 20,
      fat: 15,
      prepTime: 120,
      portions: 1,
      category: 'Breakfast',
      ingredients: [
        '3 tbsp chia seeds',
        '1 cup almond milk',
        '1 tbsp maple syrup',
        'Vanilla extract',
      ],
      steps: [
        'Mix all ingredients in a jar',
        'Refrigerate for at least 2 hours',
      ],
      tip: 'Chia seeds absorb liquid to create a pudding-like texture and are high in fiber.',
    ),
    RecipeCard(
      emoji: '🌮',
      name: 'Turkey Tacos',
      calories: 350,
      protein: 25,
      carbs: 30,
      fat: 12,
      prepTime: 20,
      portions: 3,
      category: 'Dinner',
      ingredients: [
        '1 lb ground turkey',
        'Taco seasoning',
        'Corn tortillas',
        'Lettuce and tomato',
      ],
      steps: [
        'Brown turkey with seasoning',
        'Serve in tortillas with toppings',
      ],
      tip: 'Ground turkey is a leaner alternative to ground beef.',
    ),
    RecipeCard(
      emoji: '🥗',
      name: 'Spinach and Strawberry Salad',
      calories: 280,
      protein: 10,
      carbs: 20,
      fat: 18,
      prepTime: 10,
      portions: 2,
      category: 'Lunch',
      ingredients: [
        'Fresh spinach',
        'Sliced strawberries',
        'Walnuts',
        'Balsamic vinaigrette',
      ],
      steps: [
        'Toss spinach, strawberries, and walnuts',
        'Drizzle with dressing',
      ],
      tip: 'The vitamin C in strawberries helps your body absorb the iron from the spinach.',
    ),
    RecipeCard(
      emoji: '🍗',
      name: 'Chicken Salad with Grapes',
      calories: 320,
      protein: 25,
      carbs: 20,
      fat: 15,
      prepTime: 15,
      portions: 2,
      category: 'Lunch',
      ingredients: [
        'Cooked chicken, diced',
        'Halved grapes',
        'Celery',
        'Greek yogurt',
      ],
      steps: [
        'Mix chicken, grapes, and celery',
        'Bind with Greek yogurt',
      ],
      tip: 'Grapes add a refreshing sweetness to savory chicken salad.',
    ),
  ];

  void generate() {
    final rand = Random();
    final shuffled = List<RecipeCard>.from(_allRecipes)..shuffle(rand);
    state = shuffled.take(20).toList();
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
    _tabController = TabController(length: 3, vsync: this);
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

    final buf = StringBuffer();
    if (user != null) {
      buf.writeln('Basic Profile: Goal [${user.goal}], Weight [${user.weight} lb]');
    }
    
    buf.writeln('Current Daily Summary:');
    buf.writeln('- Calories consumed: ${computed.currentCalories} of ${targets.targetCalories} kcal');
    buf.writeln('- Macros: Protein ${computed.currentProtein.round()}g | Carbs ${computed.currentCarbs.round()}g | Fats ${computed.currentFat.round()}g');
    buf.writeln('- General progress: ${(computed.dailyProgress(targets) * 100).round()}%');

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
    final lang = ref.watch(settingsProvider).language;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // --- HEADER ---
            _buildHeader(context, isDark, lang),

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
                tabs: [
                  Tab(icon: const Icon(Icons.chat_bubble_outline, size: 18), text: 'Chat'),
                  Tab(icon: const Icon(Icons.restaurant_menu, size: 18), text: 'Recipes'),
                  Tab(icon: const Icon(Icons.bar_chart_rounded, size: 18), text: 'My Summary'),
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
  Widget _buildHeader(BuildContext context, bool isDark, AppLanguage lang) {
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
                          ? 'Hello, ${user.name.split(' ').first}'
                          : AppStrings.assistant.assistantSubtitle(lang),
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
                    text: AppStrings.assistant.chatResetMsg(lang),
                    isUser: false,
                    timestamp: DateTime.now(),
                  ));
            },
            tooltip: AppStrings.assistant.resetChat(lang),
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
    final lang = ref.watch(settingsProvider).language;
    final actions = [
      {
        'icon': '📊',
        'label': 'My Summary',
        'query': 'Give me a summary and analysis of my nutritional day today'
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
    final lang = ref.watch(settingsProvider).language;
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
                hintText: lang == AppLanguage.es ? 'Pregúntame algo personalizado...' :
                          lang == AppLanguage.fr ? 'Demandez-moi quelque chose de personnalisé...' :
                          lang == AppLanguage.it ? 'Chiedimi qualcosa di personalizzato...' :
                          'Ask me something personalized...',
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
    final lang = ref.watch(settingsProvider).language;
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
                      '10 Recipes for you',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                          fontSize: 14),
                    ),
                    Text(
                      user != null
                          ? 'Adapted to your goal: ${user.goal}'
                          : 'Generated for your nutritional profile',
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
                label: const Text('Refresh', style: TextStyle(fontSize: 12)),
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
    final lang = ref.watch(settingsProvider).language;
    final categoryColors = {
      'Breakfast': Colors.orange,
      'Lunch': Colors.green,
      'Dinner': Colors.indigo,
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
              Text('${recipe.prepTime} min • ${recipe.portions} portions',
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
                        _macroChip('💪', '${recipe.protein}g', AppStrings.dash.protein(lang),
                            Colors.blue),
                        _macroChip('🌾', '${recipe.carbs}g', AppStrings.dash.carbs(lang),
                            Colors.green),
                        _macroChip('🥑', '${recipe.fat}g', AppStrings.dash.fat(lang),
                            Colors.orange),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _sectionLabel(AppStrings.assistant.ingredients(lang)),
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
                  _sectionLabel(AppStrings.assistant.preparation(lang)),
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
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        final recipeFood = FoodItem(
                          id: 'recipe_${recipe.name.hashCode}',
                          name: recipe.name,
                          calories: recipe.calories,
                          protein: recipe.protein.toDouble(),
                          carbs: recipe.carbs.toDouble(),
                          fat: recipe.fat.toDouble(),
                          category: 'Recipe',
                          imageUrl: '',
                          servingSize: 100, // We use 100g so that passing 100.0 adds exactly these macros
                        );
                        ref.read(dailyMealsProvider.notifier).addFoodWithQuantity(recipeFood, 100.0);
                        
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('✅ ${recipe.name} added to your Meal Log!'),
                            backgroundColor: Colors.green,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add_circle_outline, size: 20),
                      label: Text(lang == AppLanguage.es ? 'Añadir a mi Registro Diario' : 'Add to Daily Log', style: const TextStyle(fontWeight: FontWeight.bold)),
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
    final lang = ref.watch(settingsProvider).language;

    final progress = computed.dailyProgress(targets);
    final percent = (progress * 100).round();

    final now = DateTime.now();
    final hour = now.hour;
    String mealPeriod;
    if (hour < 11) {
      mealPeriod = AppStrings.assistant.morning(lang);
    } else if (hour < 14) {
      mealPeriod = AppStrings.assistant.lunch(lang);
    } else if (hour < 19) {
      mealPeriod = AppStrings.assistant.afternoon(lang);
    } else {
      mealPeriod = AppStrings.assistant.night(lang);
    }

    Color progressColor;
    String progressLabel;
    if (progress >= 0.9) {
      progressColor = Colors.green;
      progressLabel = AppStrings.assistant.statusExcellent(lang);
    } else if (progress >= 0.6) {
      progressColor = theme.colorScheme.primary;
      progressLabel = AppStrings.assistant.statusGood(lang);
    } else if (progress >= 0.3) {
      progressColor = Colors.orange;
      progressLabel = AppStrings.assistant.statusImprove(lang);
    } else {
      progressColor = Colors.red;
      progressLabel = AppStrings.assistant.statusStart(lang);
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
                    Text('$streak ${AppStrings.dash.days(lang)}',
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
                          Text(AppStrings.assistant.dailyProgress(lang),
                              style: const TextStyle(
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
          _summarySection('📊 Daily Macronutrients'),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.0,
            children: [
              _macroSummaryCard('🔥 Calories', computed.currentCalories,
                  targets.targetCalories, 'kcal', Colors.red, isDark),
              _macroSummaryCard('💪 Protein',
                  computed.currentProtein.round(),
                  targets.targetProtein.round(), 'g', Colors.blue, isDark),
              _macroSummaryCard('🌾 Carbs', computed.currentCarbs.round(),
                  targets.targetCarbs.round(), 'g', Colors.green, isDark),
              _macroSummaryCard('🥑 Fats', computed.currentFat.round(),
                  targets.targetFat.round(), 'g', Colors.orange, isDark),
            ],
          ),
          const SizedBox(height: 16),

          // Hydration
          _summarySection('💧 Hydration'),
          const SizedBox(height: 10),
          _hydrationSummaryCard(computed, isDark),
          const SizedBox(height: 16),

          // User profile snapshot
          if (user != null) ...[
            _summarySection('👤 Your Nutritional Profile'),
            const SizedBox(height: 10),
            _profileSnapshotCard(user, isDark),
            const SizedBox(height: 16),
          ],

          // Today's meals
          _summarySection('🍽️ Meals Registered Today (${meals.length})'),
          const SizedBox(height: 10),
          if (meals.isEmpty)
            Center(
              child: Text(lang == AppLanguage.es ? 'No tienes comidas registradas' : 'No meals registered today',
                  style: TextStyle(
                      color: theme.colorScheme.onSurface.withOpacity(0.5),
                      fontStyle: FontStyle.italic)),
            )
          else
            ...meals.map((m) {
              final isDarkCard = isDark;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDarkCard ? const Color(0xFF1E1E1E) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 4,
                        offset: const Offset(0, 2))
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.restaurant,
                          color: theme.colorScheme.primary, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m.food.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14)),
                          Text(
                              '${m.quantityGrams.round()}g • ${m.scaledCalories} kcal',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: theme.colorScheme.onSurface
                                      .withOpacity(0.5))),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),

          const SizedBox(height: 24),
          _summarySection('📅 Your Daily Meal Plan'),
          const SizedBox(height: 10),
          Consumer(builder: (context, ref, child) {
            final weeklyPlan = ref.watch(mealPlanProvider);
            final activeDay = ref.watch(activeDayIndexProvider);
            if (weeklyPlan == null) {
              return Center(
                child: Text('No active meal plan. Generate one in the Plan tab!', 
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.5))),
              );
            }
            return DayPlanWidget(
              dayIndex: activeDay,
              dayPlan: weeklyPlan.dailyPlans[activeDay],
              isCompleted: ref.watch(completedDaysProvider).contains(activeDay),
              onAddFood: (mealIndex) {},
              onRemoveFood: (mealIndex, itemId) {},
            );
          }),
          const SizedBox(height: 24),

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
    final imc = NutritionLogic.getIMC(user);
    final imcClass = NutritionLogic.getIMCClassification(imc);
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
                  '${user.weight.toStringAsFixed(1)} lb', 'Weight'),
              _profileStat(user.heightDisplay, 'Height'),
              _profileStat('${user.age} yrs', 'Age'),
              _profileStat(imc.toStringAsFixed(1), 'BMI'),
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
              '🎯 Goal: ${user.goal} • $imcClass',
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
          Text('No meals registered today',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 4),
          Text('Go to "Meals" to log your first food',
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
                'Give me a complete and personalized analysis of my nutritional day with recommendations for improvement.');
          });
        },
        icon: const Icon(Icons.auto_awesome_rounded, size: 18),
        label: const Text('Analyze my day with AI',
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
}
