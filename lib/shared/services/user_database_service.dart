import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:nutri_app/shared/models/user_profile.dart';
import 'package:flutter/material.dart';

/// Servicio central de Supabase para operaciones de usuario.
/// Detecta nuevos usuarios, guarda perfiles y cuestionarios.
class UserDatabaseService {
  final SupabaseClient _db = Supabase.instance.client;

  /// Comprueba si el usuario YA tiene un perfil guardado en la tabla `profiles`.
  /// Si no existe registro → usuario NUEVO.
  Future<bool> isNewUser(String userId) async {
    try {
      final result = await _db
          .from('profiles')
          .select('id, activity_level')
          .eq('id', userId)
          .maybeSingle();

      debugPrint('WPN_DEBUG: Profiles query result: $result');

      // Si el resultado tiene datos del cuestionario completado
      if (result == null) {
         debugPrint('WPN_DEBUG: No profile found for $userId');
         return true;
      }
      
      final activityLevel = result['activity_level'];
      final isComplete = activityLevel != null && activityLevel.toString().isNotEmpty;
      debugPrint('WPN_DEBUG: Activity level: $activityLevel, isComplete: $isComplete');
      
      return !isComplete;
    } catch (e) {
      debugPrint('WPN_DEBUG: EXCEPTION in isNewUser: $e');
      return true; // Si hay error, asumimos nuevo para no bloquear
    }
  }

  /// Guarda o actualiza el perfil completo del cuestionario en Supabase.
  Future<void> saveUserProfile(UserProfile profile) async {
    try {
      // 1. Upsert en tabla `users` (datos básicos)
      await _db.from('users').upsert({
        'id': profile.id,
        'email': profile.email,
        'name': profile.name,
        'avatar_url': profile.photoPath,
        'updated_at': DateTime.now().toIso8601String(),
      });

      // 2. Upsert en tabla `profiles` (datos del cuestionario)
      // Weight stored in lb, height stored in ft (imperial system)
      await _db.from('profiles').upsert({
        'id': profile.id,
        'age': profile.age,
        'weight': profile.weight,        // lb
        'height': profile.height,        // ft
        'activity_level': profile.activityLevel,
        'goal': profile.goal,
        'dietary_preferences': profile.dietaryPreferences,
        'gender': '',
        'unit_system': 'imperial',       // always lb/ft
        'target_calories': _calculateTargetCalories(profile),
        'updated_at': DateTime.now().toIso8601String(),
      });

      // 3. Guardar en tabla personalizada de preferencias dietéticas (via settings)
      await _db.from('settings').upsert({
        'id': profile.id,
        'language': 'es',
        'notifications_enabled': true,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // Falla silenciosa para no bloquear la UI — los datos quedan en local
      rethrow;
    }
  }

  /// Obtiene el perfil del usuario desde Supabase.
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final profile = await _db
          .from('profiles')
          .select('*')
          .eq('id', userId)
          .maybeSingle();
      return profile;
    } catch (_) {
      return null;
    }
  }

  int _calculateTargetCalories(UserProfile profile) {
    // Mifflin-St Jeor (US Imperial System):
    // RMR = 4.54 * weight(lb) + 15.88 * height(inches) - 4.92 * age + 5
    // profile.height is already stored as total inches
    double bmr = (4.54 * profile.weight) + (15.88 * profile.height) - (4.92 * profile.age) + 5;

    double multiplier = switch (profile.activityLevel) {
      'Alto' => 1.725,
      'Medio' => 1.55,
      _ => 1.2, // "Bajo" o default
    };

    double adjustment = switch (profile.goal) {
      'Pérdida de peso' => -500.0,
      'Aumento muscular' => 300.0,
      _ => 0.0, // Mantenimiento
    };

    return ((bmr * multiplier) + adjustment).round().clamp(1300, 4500);
  }
}
