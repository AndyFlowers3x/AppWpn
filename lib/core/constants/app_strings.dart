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
  
}

// =========================
// PROFILE
// =========================
class _ProfileStrings {

  String title(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Perfil';
      case AppLanguage.en: return 'Profile';
      case AppLanguage.fr: return 'Profil';
      case AppLanguage.it: return 'Profilo';
    }
  }

  String weight(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Peso (lb)';
      case AppLanguage.en: return 'Weight (lb)';
      case AppLanguage.fr: return 'Poids (lb)';
      case AppLanguage.it: return 'Peso (lb)';
    }
  }

  String height(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Altura (ft)';
      case AppLanguage.en: return 'Height (ft)';
      case AppLanguage.fr: return 'Taille (ft)';
      case AppLanguage.it: return 'Altezza (ft)';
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
      case AppLanguage.es: return 'Usuario';
      case AppLanguage.en: return 'User';
      case AppLanguage.fr: return 'Utilisateur';
      case AppLanguage.it: return 'Utente';
    }
  }
}

// =========================
// SETTINGS
// =========================
class _SettingsStrings {

String light(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Claro';
    case AppLanguage.en: return 'Light';
    case AppLanguage.fr: return 'Clair';
    case AppLanguage.it: return 'Chiaro';
  }
}
 String premium(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Versión Premium';
    case AppLanguage.en: return 'Premium Version';
    case AppLanguage.fr: return 'Version Premium';
    case AppLanguage.it: return 'Versione Premium';
  }
}

 String unlock(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Desbloquea funciones avanzadas';
    case AppLanguage.en: return 'Unlock advanced features';
    case AppLanguage.fr: return 'Débloquez des fonctionnalités avancées';
    case AppLanguage.it: return 'Sblocca funzionalità avanzate';
  }
}

String dark(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Oscuro';
    case AppLanguage.en: return 'Dark';
    case AppLanguage.fr: return 'Sombre';
    case AppLanguage.it: return 'Scuro';
  }
}

String system(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Sistema';
    case AppLanguage.en: return 'System';
    case AppLanguage.fr: return 'Système';
    case AppLanguage.it: return 'Sistema';
  }
}

  String title(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Ajustes';
      case AppLanguage.en: return 'Settings';
      case AppLanguage.fr: return 'Paramètres';
      case AppLanguage.it: return 'Impostazioni';
    }
  }

  String language(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Idioma';
      case AppLanguage.en: return 'Language';
      case AppLanguage.fr: return 'Langue';
      case AppLanguage.it: return 'Lingua';
    }
  }

  String appearance(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Apariencia';
      case AppLanguage.en: return 'Appearance';
      case AppLanguage.fr: return 'Apparence';
      case AppLanguage.it: return 'Aspetto';
    }
  }

  String notifications(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Notificaciones';
      case AppLanguage.en: return 'Notifications';
      case AppLanguage.fr: return 'Notifications';
      case AppLanguage.it: return 'Notifiche';
    }
  }

  String logout(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Cerrar Sesión';
      case AppLanguage.en: return 'Log Out';
      case AppLanguage.fr: return 'Se Déconnecter';
      case AppLanguage.it: return 'Disconnettersi';
    }
  }

  String preferences(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Preferencias';
    case AppLanguage.en: return 'Preferences';
    case AppLanguage.fr: return 'Préférences';
    case AppLanguage.it: return 'Preferenze';
  }
}


String weightUnit(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Unidades de peso';
    case AppLanguage.en: return 'Weight Units';
    case AppLanguage.fr: return 'Unités de poids';
    case AppLanguage.it: return 'Unità di peso';
  }
}

  String kilograms(AppLanguage lang) {
    return 'lb';
  }

  String pounds(AppLanguage lang) {
    return 'lb';
  }

  String cm(AppLanguage lang) {
    return 'ft';
  }

// =========================
// NOTIFICACIONES
// =========================

String notifica(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Notificaciones';
    case AppLanguage.en: return 'Notifications';
    case AppLanguage.fr: return 'Notifications';
    case AppLanguage.it: return 'Notifiche';
  }
}

String alerts(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Alertas y recordatorios';
    case AppLanguage.en: return 'Alerts and reminders';
    case AppLanguage.fr: return 'Alertes et rappels';
    case AppLanguage.it: return 'Avvisi e promemoria';
  }
}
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
String greeting(AppLanguage lang, String name) {
  switch (lang) {
    case AppLanguage.es:
      return '¡Hola, $name!';
    case AppLanguage.en:
      return 'Hello, $name!';
    case AppLanguage.fr:
      return 'Bonjour, $name!';
    case AppLanguage.it:
      return 'Ciao, $name!';
  }
}

String summary(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Resumen del día';
    case AppLanguage.en: return 'Daily Summary';
    case AppLanguage.fr: return 'Résumé du jour';
    case AppLanguage.it: return 'Riepilogo del giorno';
  }
}

String calories(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Calorías';
    case AppLanguage.en: return 'Calories';
    case AppLanguage.fr: return 'Calories';
    case AppLanguage.it: return 'Calorie';
  }
}

String dailyProgress(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Progreso Diario';
    case AppLanguage.en: return 'Daily Progress';
    case AppLanguage.fr: return 'Progrès quotidien';
    case AppLanguage.it: return 'Progresso giornaliero';
  }
}

String lifeResult(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Resultado de vida';
    case AppLanguage.en: return 'Life result';
    case AppLanguage.fr: return 'Résultat de vie';
    case AppLanguage.it: return 'Risultato di vita';
  }
}

String protein(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Proteína';
    case AppLanguage.en: return 'Protein';
    case AppLanguage.fr: return 'Protéine';
    case AppLanguage.it: return 'Proteine';
  }
}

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

String nutritionalProfile(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Perfil Nutricional';
    case AppLanguage.en: return 'Nutritional Profile';
    case AppLanguage.fr: return 'Profil nutritionnel';
    case AppLanguage.it: return 'Profilo nutrizionale';
  }
}

 String macros(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Distribución de Macros';
    case AppLanguage.en: return 'Macro Distribution';
    case AppLanguage.fr: return 'Répartition des macros';
    case AppLanguage.it: return 'Distribuzione macro';
  }
}

String carbs(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Carbohidratos';
    case AppLanguage.en: return 'Carbs';
    case AppLanguage.fr: return 'Glucides';
    case AppLanguage.it: return 'Carboidrati';
  }
}

 String fats(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Grasas';
    case AppLanguage.en: return 'Fats';
    case AppLanguage.fr: return 'Lipides';
    case AppLanguage.it: return 'Grassi';
  }
}
String register(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Registrar';
    case AppLanguage.en: return 'Log';
    case AppLanguage.fr: return 'Enregistrer';
    case AppLanguage.it: return 'Registrare';
  }
}

String plan(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Plan';
    case AppLanguage.en: return 'Plan';
    case AppLanguage.fr: return 'Plan';
    case AppLanguage.it: return 'Piano';
  }
}

String search(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Buscar';
    case AppLanguage.en: return 'Search';
    case AppLanguage.fr: return 'Rechercher';
    case AppLanguage.it: return 'Cerca';
  }
}

String assistant(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Asistente';
    case AppLanguage.en: return 'Assistant';
    case AppLanguage.fr: return 'Assistant';
    case AppLanguage.it: return 'Assistente';
  }
}
 String carb(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Carbohidratos';
    case AppLanguage.en: return 'Carbohydrates';
    case AppLanguage.fr: return 'Glucides';
    case AppLanguage.it: return 'Carboidrati';
  }
}

String fat(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Grasas';
    case AppLanguage.en: return 'Fats';
    case AppLanguage.fr: return 'Lipides';
    case AppLanguage.it: return 'Grassi';
  }
}
List<String> months(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es:
      return ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
    case AppLanguage.en:
      return ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    case AppLanguage.fr:
      return ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin', 'Juil', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'];
    case AppLanguage.it:
      return ['Gen', 'Feb', 'Mar', 'Apr', 'Mag', 'Giu', 'Lug', 'Ago', 'Set', 'Ott', 'Nov', 'Dic'];
  }
}
}
class _NavStrings {

  String home(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Inicio';
      case AppLanguage.en: return 'Home';
      case AppLanguage.fr: return 'Accueil';
      case AppLanguage.it: return 'Home';
    }
  }

  String meals(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Comidas';
      case AppLanguage.en: return 'Meals';
      case AppLanguage.fr: return 'Repas';
      case AppLanguage.it: return 'Pasti';
    }
  }

  String plan(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Plan';
      case AppLanguage.en: return 'Plan';
      case AppLanguage.fr: return 'Plan';
      case AppLanguage.it: return 'Piano';
    }
  }

  String assistant(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Asistente';
      case AppLanguage.en: return 'Assistant';
      case AppLanguage.fr: return 'Assistant';
      case AppLanguage.it: return 'Assistente';
    }
  }

  String settings(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Ajustes';
      case AppLanguage.en: return 'Settings';
      case AppLanguage.fr: return 'Paramètres';
      case AppLanguage.it: return 'Impostazioni';
    }
  }
}

class _MealsStrings {

  String title(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Registro de Comidas';
      case AppLanguage.en: return 'Meal Log';
      case AppLanguage.fr: return 'Journal des repas';
      case AppLanguage.it: return 'Registro pasti';
    }
  }

  String summary(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Resumen de Hoy';
      case AppLanguage.en: return 'Today Summary';
      case AppLanguage.fr: return 'Résumé du jour';
      case AppLanguage.it: return 'Riepilogo giornaliero';
    }
  }

  String today(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Registros de Hoy';
      case AppLanguage.en: return 'Today Log';
      case AppLanguage.fr: return 'Journal du jour';
      case AppLanguage.it: return 'Registro di oggi';
    }
  }

  String search(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Buscar alimento...';
      case AppLanguage.en: return 'Search food...';
      case AppLanguage.fr: return 'Rechercher un aliment...';
      case AppLanguage.it: return 'Cerca alimento...';
    }
  }

  String database(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Base de Alimentos';
      case AppLanguage.en: return 'Food Database';
      case AppLanguage.fr: return 'Base de données alimentaires';
      case AppLanguage.it: return 'Database alimenti';
    }
  }

  String notFound(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'No se encontraron alimentos';
      case AppLanguage.en: return 'No foods found';
      case AppLanguage.fr: return 'Aucun aliment trouvé';
      case AppLanguage.it: return 'Nessun alimento trovato';
    }
  }

  String empty(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Sin registros hoy';
      case AppLanguage.en: return 'No entries today';
      case AppLanguage.fr: return 'Aucune entrée aujourd’hui';
      case AppLanguage.it: return 'Nessun registro oggi';
    }
  }

  String quantity(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Cantidad (gramos)';
      case AppLanguage.en: return 'Quantity (grams)';
      case AppLanguage.fr: return 'Quantité (grammes)';
      case AppLanguage.it: return 'Quantità (grammi)';
    }
  }

  String preview(AppLanguage lang, int g) {
    switch (lang) {
      case AppLanguage.es: return 'Vista previa para ${g}g';
      case AppLanguage.en: return 'Preview for ${g}g';
      case AppLanguage.fr: return 'Aperçu pour ${g}g';
      case AppLanguage.it: return 'Anteprima per ${g}g';
    }
  }

  String added(AppLanguage lang, String name, int g) {
    switch (lang) {
      case AppLanguage.es: return '✅ $name (${g}g) agregado';
      case AppLanguage.en: return '✅ $name (${g}g) added';
      case AppLanguage.fr: return '✅ $name (${g}g) ajouté';
      case AppLanguage.it: return '✅ $name (${g}g) aggiunto';
    }
  }
}

class _Categories {
  String all(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Todos';
      case AppLanguage.en: return 'All';
      case AppLanguage.fr: return 'Tous';
      case AppLanguage.it: return 'Tutti';
    }
  }

  String fruits(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Frutas';
      case AppLanguage.en: return 'Fruits';
      case AppLanguage.fr: return 'Fruits';
      case AppLanguage.it: return 'Frutta';
    }
  }

  String vegetables(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Verduras';
      case AppLanguage.en: return 'Vegetables';
      case AppLanguage.fr: return 'Légumes';
      case AppLanguage.it: return 'Verdure';
    }
  }

  String proteins(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Proteínas';
      case AppLanguage.en: return 'Proteins';
      case AppLanguage.fr: return 'Protéines';
      case AppLanguage.it: return 'Proteine';
    }
  }

  String grains(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Granos';
      case AppLanguage.en: return 'Grains';
      case AppLanguage.fr: return 'Céréales';
      case AppLanguage.it: return 'Cereali';
    }
  }

  String dairy(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Lácteos';
      case AppLanguage.en: return 'Dairy';
      case AppLanguage.fr: return 'Produits laitiers';
      case AppLanguage.it: return 'Latticini';
    }
  }

  String snacks(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Snacks';
      case AppLanguage.en: return 'Snacks';
      case AppLanguage.fr: return 'Snacks';
      case AppLanguage.it: return 'Snack';
    }
  }

  String drinks(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Bebidas';
      case AppLanguage.en: return 'Drinks';
      case AppLanguage.fr: return 'Boissons';
      case AppLanguage.it: return 'Bevande';
    }
  }
}

class _MealPlanStrings {
  String title(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Plan de Comidas';
      case AppLanguage.en: return 'Meal Plan';
      case AppLanguage.fr: return 'Plan Alimentaire';
      case AppLanguage.it: return 'Piano Alimentare';
    }
  }

  String emptyTitle(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Aún no tienes un plan';
      case AppLanguage.en: return 'You don’t have a plan yet';
      case AppLanguage.fr: return 'Vous n’avez pas encore de plan';
      case AppLanguage.it: return 'Non hai ancora un piano';
    }
  }

  String emptySubtitle(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Genera tu plan semanal personalizado basado en tus objetivos nutricionales.';
      case AppLanguage.en: return 'Generate your personalized weekly plan based on your nutritional goals.';
      case AppLanguage.fr: return 'Générez votre plan hebdomadaire personnalisé basé sur vos objectifs nutritionnels.';
      case AppLanguage.it: return 'Genera il tuo piano settimanale personalizzato basato sui tuoi obiettivi nutrizionali.';
    }
  }

  String generateButton(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Generar Plan Semanal';
      case AppLanguage.en: return 'Generate Weekly Plan';
      case AppLanguage.fr: return 'Générer le plan';
      case AppLanguage.it: return 'Genera piano';
    }
  }

  String shoppingList(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Lista de Compras';
      case AppLanguage.en: return 'Shopping List';
      case AppLanguage.fr: return 'Liste de courses';
      case AppLanguage.it: return 'Lista della spesa';
    }
  }

  String summary(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Resumen del Día';
      case AppLanguage.en: return 'Daily Summary';
      case AppLanguage.fr: return 'Résumé du jour';
      case AppLanguage.it: return 'Riepilogo giornaliero';
    }
  }

  String day(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Día';
      case AppLanguage.en: return 'Day';
      case AppLanguage.fr: return 'Jour';
      case AppLanguage.it: return 'Giorno';
    }
  }

  String calories(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Calorías';
      case AppLanguage.en: return 'Calories';
      case AppLanguage.fr: return 'Calories';
      case AppLanguage.it: return 'Calorie';
    }
  }

  String protein(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Proteína';
      case AppLanguage.en: return 'Protein';
      case AppLanguage.fr: return 'Protéine';
      case AppLanguage.it: return 'Proteina';
    }
  }
}


class _CartStrings {
  String title(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Lista de Compras';
      case AppLanguage.en: return 'Shopping List';
      case AppLanguage.fr: return 'Liste de courses';
      case AppLanguage.it: return 'Lista della spesa';
    }
  }

  String catalog(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Catálogo';
      case AppLanguage.en: return 'Catalog';
      case AppLanguage.fr: return 'Catalogue';
      case AppLanguage.it: return 'Catalogo';
    }
  }

  String cart(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Mi Carrito';
      case AppLanguage.en: return 'My Cart';
      case AppLanguage.fr: return 'Mon panier';
      case AppLanguage.it: return 'Il mio carrello';
    }
  }

  String search(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Buscar alimento...';
      case AppLanguage.en: return 'Search food...';
      case AppLanguage.fr: return 'Rechercher un aliment...';
      case AppLanguage.it: return 'Cerca alimento...';
    }
  }

  String noResults(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'No se encontraron alimentos';
      case AppLanguage.en: return 'No foods found';
      case AppLanguage.fr: return 'Aucun aliment trouvé';
      case AppLanguage.it: return 'Nessun alimento trovato';
    }
  }

  String emptyCart(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Tu lista está vacía';
      case AppLanguage.en: return 'Your list is empty';
      case AppLanguage.fr: return 'Votre liste est vide';
      case AppLanguage.it: return 'La tua lista è vuota';
    }
  }

  String explore(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Explorar Catálogo';
      case AppLanguage.en: return 'Explore Catalog';
      case AppLanguage.fr: return 'Explorer le catalogue';
      case AppLanguage.it: return 'Esplora catalogo';
    }
  }

  String protein(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Proteína Acum.';
      case AppLanguage.en: return 'Total Protein';
      case AppLanguage.fr: return 'Protéine totale';
      case AppLanguage.it: return 'Proteina totale';
    }
  }

  String calories(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Calorías Totales';
      case AppLanguage.en: return 'Total Calories';
      case AppLanguage.fr: return 'Calories totales';
      case AppLanguage.it: return 'Calorie totali';
    }
  }
}

class _HydrationStrings {
  String title(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Hidratación';
      case AppLanguage.en: return 'Hydration';
      case AppLanguage.fr: return 'Hydratation';
      case AppLanguage.it: return 'Idratazione';
    }
  }

  String water(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Agua';
      case AppLanguage.en: return 'Water';
      case AppLanguage.fr: return 'Eau';
      case AppLanguage.it: return 'Acqua';
    }
  }

  String other(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Otros';
      case AppLanguage.en: return 'Other';
      case AppLanguage.fr: return 'Autres';
      case AppLanguage.it: return 'Altri';
    }
  }

  String add(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Agregar';
      case AppLanguage.en: return 'Add';
      case AppLanguage.fr: return 'Ajouter';
      case AppLanguage.it: return 'Aggiungi';
    }
  }

  String goal(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Meta';
      case AppLanguage.en: return 'Goal';
      case AppLanguage.fr: return 'But';
      case AppLanguage.it: return 'Obiettivo';
    }
  }
}

  