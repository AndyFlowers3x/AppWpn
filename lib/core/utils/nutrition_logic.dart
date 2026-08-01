import '../../shared/models/user_profile.dart';
import '../../features/settings/domain/models/settings_model.dart';

/// Centralized nutrition logic for the entire app.
/// UI uses imperial (lb, ft/in). Internally converts to metric for accuracy.
class NutritionLogic {
  // ── Conversion helpers ──
  static double lbToKg(double lb) => lb * 0.453592;
  static double inchesToCm(double inches) => inches * 2.54;
  static double kgToLb(double kg) => kg / 0.453592;

  // ── Input validation ──
  static bool isValidWeight(double weightLb) => weightLb >= 60 && weightLb <= 600;
  static bool isValidHeight(double heightInches) => heightInches >= 48 && heightInches <= 96;
  static bool isValidAge(int age) => age >= 13 && age <= 100;

  /// BMR using Mifflin-St Jeor (metric internally)
  /// Weight stored as lb, height stored as total inches
  static double getBMR(UserProfile profile) {
    final weightKg = lbToKg(profile.weight);
    final heightCm = inchesToCm(profile.height);
    // Mifflin-St Jeor: 10 * weight(kg) + 6.25 * height(cm) - 5 * age + 5
    return (10 * weightKg) + (6.25 * heightCm) - (5 * profile.age) + 5;
  }

  static double getTDEE(UserProfile profile) {
    final bmr = getBMR(profile);
    final act = profile.activityLevel.toLowerCase();
    
    double multiplier = 1.2; // sedentary
    if (act.contains('bajo') || act.contains('light') || act.contains('low')) multiplier = 1.375;
    if (act.contains('medio') || act.contains('moderado') || act.contains('moderate')) multiplier = 1.55;
    if (act.contains('alto') || act.contains('activo') || act.contains('high') || act.contains('active')) multiplier = 1.725;
    if (act.contains('very') || act.contains('intense') || act.contains('intenso')) multiplier = 1.9;
    return bmr * multiplier;
  }

  static int getDailyCalories(UserProfile profile) {
    double tdee = getTDEE(profile);
    final goal = profile.goal.toLowerCase();
    
    double adjustment = 0;
    if (goal.contains('perder') || goal.contains('pérdida') || goal.contains('loss') || goal.contains('lose')) adjustment = -500;
    if (goal.contains('ganar') || goal.contains('aumento') || goal.contains('gain') || goal.contains('muscle')) adjustment = 350;
    
    return (tdee + adjustment).round().clamp(1200, 4500);
  }

  static double getProteinGrams(UserProfile profile) {
    final weightKg = lbToKg(profile.weight);
    final goal = profile.goal.toLowerCase();
    // Higher protein for muscle gain and weight loss
    if (goal.contains('gain') || goal.contains('ganar') || goal.contains('muscle')) return weightKg * 2.0;
    if (goal.contains('loss') || goal.contains('perder')) return weightKg * 1.8;
    return weightKg * 1.4; // maintenance
  }

  static double getFatGrams(UserProfile profile) => (getDailyCalories(profile) * 0.25) / 9.0;
  
  static double getCarbsGrams(UserProfile profile) {
    final cals = getDailyCalories(profile);
    final p = getProteinGrams(profile) * 4;
    final f = getFatGrams(profile) * 9;
    return (cals - p - f) / 4.0;
  }

  static double getIMC(UserProfile profile) {
    if (profile.height == 0) return 0;
    // User requested US formula: 703 * (weight in lbs) / (height in inches)^2
    return (703 * profile.weight) / (profile.height * profile.height);
  }

  static String getIMCClassification(double imc, [AppLanguage lang = AppLanguage.es]) {
    if (imc < 18.5) {
      return lang == AppLanguage.es ? 'Bajo peso' : 'Underweight';
    }
    if (imc < 25) {
      return lang == AppLanguage.es ? 'Normal' : 'Normal';
    }
    if (imc < 30) {
      return lang == AppLanguage.es ? 'Sobrepeso' : 'Overweight';
    }
    return lang == AppLanguage.es ? 'Obesidad' : 'Obesity';
  }

  /// Fiber estimation (15% of carbs as rough approximation)
  static double getFiberGrams(UserProfile profile) => getCarbsGrams(profile) * 0.15;

  /// Daily hydration target in ml
  static double getHydrationMl(UserProfile profile) => lbToKg(profile.weight) * 35;
}
