import '../../features/settings/domain/models/settings_model.dart';

class AppStrings {

  // =========================
  // PROFILE
  // =========================
  static final profile = _ProfileStrings();

  // =========================
  // SETTINGS
  // =========================
  static final settings = _SettingsStrings();

  // =========================
  // GOALS
  // =========================
  static final goals = _GoalStrings();

  // =========================
  // GENERAL
  // =========================
  static final general = _GeneralStrings();

  static final dash= _DashbStrings ();

  static final nav= _NavStrings();

  static final meals = _MealsStrings();

static final categories = _Categories();

static final mealPlan = _MealPlanStrings();

static final cart = _CartStrings();

static final hydration = _HydrationStrings();
  
static final assistant = _AssistantStrings();
  
}

// =========================
// PROFILE
// =========================
class _ProfileStrings {

  String title(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: 
      case AppLanguage.en: 
      case AppLanguage.fr: 
      case AppLanguage.it: return 'Profile';
    }
  }

  String weight(AppLanguage lang) {
    switch (lang) {
      default: return 'Weight (lb)';
    }
  }

  String height(AppLanguage lang) {
    switch (lang) {
      default: return 'Height (ft)';
    }
  }

  String edit(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Editar Perfil';
      case AppLanguage.en: return 'Edit Profile';
      case AppLanguage.fr: return 'Modifier le profil';
      case AppLanguage.it: return 'Modifica profilo';
    }
  }

  String user(AppLanguage lang) {
    switch (lang) {
      default: return 'User';
    }
  }
}

// =========================
// SETTINGS
// =========================
class _SettingsStrings {

  String light(AppLanguage lang) => 'Light';
  String dark(AppLanguage lang) => 'Dark';
  String system(AppLanguage lang) => 'System';

  String selectLanguage(AppLanguage lang) => 'Select Language';
  String cancel(AppLanguage lang) => 'Cancel';
  String save(AppLanguage lang) => 'Save';
  String editProfile(AppLanguage lang) => 'Edit Profile';
  String selectGoal(AppLanguage lang) => 'Select Goal';
  String updateHeight(AppLanguage lang) => 'Update Height';
  String feet(AppLanguage lang) => 'Feet';
  String inches(AppLanguage lang) => 'Inches';
  String preferences(AppLanguage lang) => 'Preferences';
  String alerts(AppLanguage lang) => 'Alerts & Notifications';
  String themeSystem(AppLanguage lang) => 'Follow System';
  String themeLight(AppLanguage lang) => 'Light Mode';
  String themeDark(AppLanguage lang) => 'Dark Mode';
  String title(AppLanguage lang) => 'Settings';
  String language(AppLanguage lang) => 'Language';
  String appearance(AppLanguage lang) => 'Appearance';
  String notifications(AppLanguage lang) => 'Notifications';
  String logout(AppLanguage lang) => 'Log Out';
  String deleteAccount(AppLanguage lang) => 'Delete Account';
  String delete(AppLanguage lang) => 'Delete';
  String deleteAccountConfirm(AppLanguage lang) => 'Are you sure you want to delete your account? This action is permanent and cannot be undone.';
}

// =========================
// GOALS
// =========================
class _GoalStrings {

  String title(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Objetivos';
      case AppLanguage.en: return 'Goals';
      case AppLanguage.fr: return 'Objectifs';
      case AppLanguage.it: return 'Obiettivi';
    }
  }

  String currentGoal(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Objetivo Actual';
      case AppLanguage.en: return 'Current Goal';
      case AppLanguage.fr: return 'Objectif Actuel';
      case AppLanguage.it: return 'Obiettivo Attuale';
    }
  }

  String updateWeight(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Actualizar Peso';
      case AppLanguage.en: return 'Update Weight';
      case AppLanguage.fr: return 'Mettre à jour le poids';
      case AppLanguage.it: return 'Aggiorna peso';
    }
  }

  String selectGoal(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Seleccionar Objetivo';
      case AppLanguage.en: return 'Select Goal';
      case AppLanguage.fr: return 'Sélectionner un objectif';
      case AppLanguage.it: return 'Seleziona obiettivo';
    }
  }
}

// =========================
// GENERAL
// =========================
class _GeneralStrings {

  String cancel(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Cancelar';
      case AppLanguage.en: return 'Cancel';
      case AppLanguage.fr: return 'Annuler';
      case AppLanguage.it: return 'Annulla';
    }
  }

  String save(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Guardar';
      case AppLanguage.en: return 'Save';
      case AppLanguage.fr: return 'Enregistrer';
      case AppLanguage.it: return 'Salva';
    }
  }

  String notDefined(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'No definido';
      case AppLanguage.en: return 'Not defined';
      case AppLanguage.fr: return 'Non défini';
      case AppLanguage.it: return 'Non definito';
    }
  }

  String logoutConfirm(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return '¿Estás seguro de que deseas cerrar sesión?';
      case AppLanguage.en: return 'Are you sure you want to log out?';
      case AppLanguage.fr: return 'Êtes-vous sûr de vouloir vous déconnecter ?';
      case AppLanguage.it: return 'Sei sicuro di voler uscire?';
    }
  }
}
  // DASHBOARD
class _DashbStrings {
  String greeting(AppLanguage lang, String name) => 'Hello, $name!';
  String goalAchievement(AppLanguage lang) => 'Goal Achievement';
  String glasses(AppLanguage lang, int count) => '$count glasses';
  String summary(AppLanguage lang) => 'Daily Summary';

  String calories(AppLanguage lang) => 'Calories';
  String dailyProgress(AppLanguage lang) => 'Daily Progress';
  String lifeResult(AppLanguage lang) => 'Life result';
  String protein(AppLanguage lang) => 'Protein';

 String streak(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Racha Actual';
    case AppLanguage.en: return 'Current Streak';
    case AppLanguage.fr: return 'Série actuelle';
    case AppLanguage.it: return 'Serie attuale';
  }
}

String day(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'día';
    case AppLanguage.en: return 'day';
    case AppLanguage.fr: return 'jour';
    case AppLanguage.it: return 'giorno';
  }
}

 String days(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'días';
    case AppLanguage.en: return 'days';
    case AppLanguage.fr: return 'jours';
    case AppLanguage.it: return 'giorni';
  }
}

 String meals(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Registradas';
    case AppLanguage.en: return 'Meals';
    case AppLanguage.fr: return 'Repas';
    case AppLanguage.it: return 'Pasti';
  }
}

String nextBreakfast(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Sig: Desayuno';
    case AppLanguage.en: return 'Next: Breakfast';
    case AppLanguage.fr: return 'Suiv: Petit-déjeuner';
    case AppLanguage.it: return 'Pross: Colazione';
  }
}

String nextLunch(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Sig: Almuerzo';
    case AppLanguage.en: return 'Next: Lunch';
    case AppLanguage.fr: return 'Suiv: Déjeuner';
    case AppLanguage.it: return 'Pross: Pranzo';
  }
}

 String nextDinner(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Sig: Cena';
    case AppLanguage.en: return 'Next: Dinner';
    case AppLanguage.fr: return 'Suiv: Dîner';
    case AppLanguage.it: return 'Pross: Cena';
  }
}

 String completed(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return '¡Completado!';
    case AppLanguage.en: return 'Completed!';
    case AppLanguage.fr: return 'Terminé!';
    case AppLanguage.it: return 'Completato!';
  }
}

 String quickActions(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Acciones Rápidas';
    case AppLanguage.en: return 'Quick Actions';
    case AppLanguage.fr: return 'Actions rapides';
    case AppLanguage.it: return 'Azioni rapide';
  }
}

  String nutritionalProfile(AppLanguage lang) => 'Nutritional Profile';
  String macros(AppLanguage lang) => 'Macro Distribution';
  String carbs(AppLanguage lang) => 'Carbs';
  String fats(AppLanguage lang) => 'Fats';
  String register(AppLanguage lang) => 'Log';
  String plan(AppLanguage lang) => 'Plan';
  String search(AppLanguage lang) => 'Search';
  String assistant(AppLanguage lang) => 'Assistant';
  String carb(AppLanguage lang) => 'Carbohydrates';
  String fat(AppLanguage lang) => 'Fats';
  List<String> months(AppLanguage lang) => ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
}
class _NavStrings {

  String home(AppLanguage lang) => 'Home';
  String meals(AppLanguage lang) => 'Meals';
  String plan(AppLanguage lang) => 'Plan';
  String assistant(AppLanguage lang) => 'Assistant';
  String settings(AppLanguage lang) => 'Settings';
}

class _MealsStrings {

  String title(AppLanguage lang) => 'Meal Log';
  String summary(AppLanguage lang) => 'Today Summary';
  String goalAchievement(AppLanguage lang) => 'GOAL';
  String glasses(AppLanguage lang) => 'glasses';
  String today(AppLanguage lang) => 'Today Log';
  String search(AppLanguage lang) => 'Search food...';
  String database(AppLanguage lang) => 'Food Database';
  String notFound(AppLanguage lang) => 'No foods found';
  String empty(AppLanguage lang) => 'No entries today';
  String quantity(AppLanguage lang) => 'Quantity (grams)';
  String preview(AppLanguage lang, int g) => 'Preview for ${g}g';
  String added(AppLanguage lang, String name, int g) => '✅ $name (${g}g) added';
  String items(AppLanguage lang) => 'items';

  String carbs(AppLanguage lang) => 'carbs';
}

class _Categories {
  String all(AppLanguage lang) => 'All';
  String fruits(AppLanguage lang) => 'Fruits';
  String vegetables(AppLanguage lang) => 'Vegetables';
  String proteins(AppLanguage lang) => 'Proteins';
  String grains(AppLanguage lang) => 'Grains';
  String dairy(AppLanguage lang) => 'Dairy';
  String snacks(AppLanguage lang) => 'Snacks';
  String drinks(AppLanguage lang) => 'Drinks';
  String products(AppLanguage lang) => 'Products';
}

class _MealPlanStrings {
  String title(AppLanguage lang) => 'Meal Plan';
  String emptyTitle(AppLanguage lang) => 'Don\'t have a plan?';
  String emptySubtitle(AppLanguage lang) => 'Generate a personalized weekly plan based on your goals and preferences.';
  String generateButton(AppLanguage lang) => 'Generate Plan Now';
  String shoppingList(AppLanguage lang) => 'Shopping List';
  String dayLabel(AppLanguage lang) => 'Day';
  String dayCompletedTitle(AppLanguage lang) => 'Day Successfully Completed!';
  String dayCompletedBody(AppLanguage lang) => 'You have completed all your logging for today. Keep it up, you are getting closer to your goal.';
  String markAsCompleted(AppLanguage lang) => 'Mark day as completed';
  String noMeals(AppLanguage lang) => 'No meals logged';
  String addToMeal(AppLanguage lang, String mealName) => 'Add to ${_translateMealName(mealName, lang)}';
  String planClosed(AppLanguage lang) => 'Plan Closed 🔒';
  String mealName(String name, AppLanguage lang) => _translateMealName(name, lang);
  String _translateMealName(String name, AppLanguage lang) {
    final n = name.toLowerCase();
    if (n.contains('desayuno')) return 'Breakfast';
    if (n.contains('almuerzo')) return 'Lunch';
    if (n.contains('cena')) return 'Dinner';
    return name;
  }
  String summary(AppLanguage lang) => 'Daily Summary';
  String day(AppLanguage lang) => 'Day';
  String calories(AppLanguage lang) => 'Calories';
  String protein(AppLanguage lang) => 'Protein';
  String dayLocked(AppLanguage lang) => 'Day Locked';
  String dayLockedMsg(AppLanguage lang) => 'Complete the previous day first to unlock this one.';
  String waitingPeriod(AppLanguage lang) => 'Waiting Period';
  String waitingMsg(AppLanguage lang) => 'You can preview this day but cannot interact until the timer ends.';
  String previewLabel(AppLanguage lang) => 'Preview';
  String completedLabel(AppLanguage lang) => 'Completed';
  String streakDays(AppLanguage lang, int count) => '$count Day Streak!';
  String streakKeep(AppLanguage lang) => 'Stay consistent to keep your streak!';
  String streakAmazing(AppLanguage lang) => 'Amazing consistency! Keep going!';
}

class _CartStrings {
  String title(AppLanguage lang) => 'Shopping List';
  String catalog(AppLanguage lang) => 'Catalog';
  String cart(AppLanguage lang) => 'My Cart';
  String search(AppLanguage lang) => 'Search food...';
  String noResults(AppLanguage lang) => 'No foods found';
  String emptyCart(AppLanguage lang) => 'Your list is empty';
  String explore(AppLanguage lang) => 'Explore Catalog';
  String protein(AppLanguage lang) => 'Total Protein';
  String calories(AppLanguage lang) => 'Total Calories';
}

class _HydrationStrings {
  String title(AppLanguage lang) => 'Hydration';
  String water(AppLanguage lang) => 'Water';
  String other(AppLanguage lang) => 'Other';
  String add(AppLanguage lang) => 'Add';
  String goal(AppLanguage lang) => 'Goal';
}

class _AssistantStrings {
  String morning(AppLanguage lang) => '🌅 Good morning';
  String lunch(AppLanguage lang) => '☀️ Lunch time';
  String afternoon(AppLanguage lang) => '🌤️ Afternoon';
  String night(AppLanguage lang) => '🌙 Night';
  String statusExcellent(AppLanguage lang) => 'Excellent! Goal met 🏆';
  String statusGood(AppLanguage lang) => 'Good progress, keep it up!';
  String statusImprove(AppLanguage lang) => 'You can improve today 💪';
  String statusStart(AppLanguage lang) => 'Start logging meals';
  String chatTab(AppLanguage lang) => 'Chat';
  String recipesTab(AppLanguage lang) => 'Recipes';
  String myDayTab(AppLanguage lang) => 'My Day';
  String tipsTab(AppLanguage lang) => 'Tips';
  String assistantSubtitle(AppLanguage lang) => 'AI nutrition assistant';
  String resetChat(AppLanguage lang) => 'Reset chat';
  String chatResetMsg(AppLanguage lang) => '🔄 Chat reset. How can I help you?';
  String tipsTitle(AppLanguage lang, int count) => 'We suggest $count tips for today';
  String askNutriBot(AppLanguage lang) => 'Ask NutriBot';
  String explainTipPrompt(AppLanguage lang, String title, String goal) => 'Explain more about: "$title" and how to apply it to my goal of $goal';
  String ingredients(AppLanguage lang) => 'Ingredients:';
  String instructions(AppLanguage lang) => 'Instructions:';
  String objective(AppLanguage lang) => 'Objective';
  String remaining(AppLanguage lang) => 'Remaining';
  String preparation(AppLanguage lang) => '👨‍🍳 Preparation';
  String dailyProgress(AppLanguage lang) => 'Daily Progress';
}

  