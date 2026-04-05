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
      case AppLanguage.es: return 'Peso';
      case AppLanguage.en: return 'Weight';
      case AppLanguage.fr: return 'Poids';
      case AppLanguage.it: return 'Peso';
    }
  }

  String height(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Altura';
      case AppLanguage.en: return 'Height';
      case AppLanguage.fr: return 'Taille';
      case AppLanguage.it: return 'Altezza';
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
  switch (lang) {
    case AppLanguage.es: return 'Kilogramos (kg)';
    case AppLanguage.en: return 'Kilograms (kg)';
    case AppLanguage.fr: return 'Kilogrammes (kg)';
    case AppLanguage.it: return 'Chilogrammi (kg)';
  }
}

String pounds(AppLanguage lang) {
  switch (lang) {
    case AppLanguage.es: return 'Libras (lb)';
    case AppLanguage.en: return 'Pounds (lb)';
    case AppLanguage.fr: return 'Livres (lb)';
    case AppLanguage.it: return 'Libbre (lb)';
  }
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
  