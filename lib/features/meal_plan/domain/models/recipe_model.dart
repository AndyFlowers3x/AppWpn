/// A structured recipe that can be matched against the user's shopping cart.
///
/// Each recipe declares:
///  - The [mealType] it belongs to (breakfast / lunch / dinner)
///  - A list of [ingredientSlots] that describe *what kinds* of cart items
///    satisfy the recipe (by food-database category + optional id hints).
///  - Human-readable [steps] for preparation.
///
/// The engine picks recipes whose slots can be fully filled by the user's cart.
class RecipeTemplate {
  final String id;
  final String name;
  final String mealType; // 'breakfast', 'lunch', 'dinner'
  final String goalAffinity; // 'loss', 'gain', 'any'
  final List<IngredientSlot> ingredientSlots;
  final List<String> steps;
  final String? imageUrl;

  const RecipeTemplate({
    required this.id,
    required this.name,
    required this.mealType,
    this.goalAffinity = 'any',
    required this.ingredientSlots,
    required this.steps,
    this.imageUrl,
  });
}

/// Describes one ingredient position inside a recipe.
///
/// [acceptedCategories] is the list of food-database categories that can fill
/// this slot (e.g. `['Proteins']`).  The engine will pick the best-matching
/// cart item for each slot.
///
/// [quantityLb] is the portion size in pounds that will appear in the plan.
/// [label] is a human-readable description shown in the UI (e.g. "Grilled protein").
class IngredientSlot {
  final String label;
  final List<String> acceptedCategories;
  final List<String>? preferredFoodIds; // optional hints for better matching
  final double quantityLb;

  const IngredientSlot({
    required this.label,
    required this.acceptedCategories,
    this.preferredFoodIds,
    this.quantityLb = 0.25,
  });
}
