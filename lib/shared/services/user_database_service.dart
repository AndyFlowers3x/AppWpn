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
          .select('id')
          .eq('id', userId)
          .maybeSingle();

      debugPrint('WPN_DEBUG: Profiles query result for $userId: $result');

      // Si el resultado es null, el usuario definitivamente NO tiene perfil -> NUEVO
      if (result == null) {
         debugPrint('WPN_DEBUG: No profile found for $userId. Marking as NEW.');
         return true;
      }
      
      // Si llegamos aquí, el registro EXISTE.
      debugPrint('WPN_DEBUG: Profile record exists for $userId. Marking as EXISTING.');
      return false;
    } catch (e) {
      debugPrint('WPN_DEBUG: EXCEPTION in isNewUser for $userId: $e');
      // En caso de error de red o timeout, NO asumimos nuevo para evitar que un usuario existente 
      // sea forzado al cuestionario accidentalmente. Preferimos que falle el flujo de carga.
      return false; 
    }
  }

  /// Guarda o actualiza el perfil completo del cuestionario en Supabase.
  Future<void> saveUserProfile(UserProfile profile) async {
    try {
      // 1. Upsert en tabla `users` (opcional si existe)
      try {
        await _db.from('users').upsert({
          'id': profile.id,
          'email': profile.email,
          'name': profile.name,
          'avatar_url': profile.photoPath,
          'updated_at': DateTime.now().toIso8601String(),
        });
      } catch (e) {
        debugPrint('WPN_DEBUG: Users table upsert skipped: $e');
      }

      // 2. Upsert en tabla `profiles` (datos del cuestionario)
      try {
        await _db.from('profiles').upsert({
          'id': profile.id,
          'age': profile.age,
          'weight': profile.weight,
          'height': profile.height,
          'avatar_url': profile.photoPath,
          'activity_level': profile.activityLevel,
          'goal': profile.goal,
          'dietary_preferences': profile.dietaryPreferences,
          'gender': '',
          'unit_system': 'imperial',
          'target_calories': calculateTargetCalories(profile),
          'updated_at': DateTime.now().toIso8601String(),
        });
      } catch (e) {
        debugPrint('WPN_DEBUG: Profiles table upsert error: $e');
        // This is the critical one, but we continue anyway if it fails since we have local storage
      }
 
      // 3. Guardar en tabla personalizada de preferencias dietéticas (opcional)
      try {
        await _db.from('settings').upsert({
          'id': profile.id,
          'language': 'es',
          'notifications_enabled': true,
          'updated_at': DateTime.now().toIso8601String(),
        });
      } catch (e) {
        debugPrint('WPN_DEBUG: Settings table upsert error: $e');
      }
    } catch (e) {
      // Falla silenciosa para no bloquear la UI — los datos quedan en local
      rethrow;
    }
  }

  /// Obtiene el perfil del usuario desde Supabase.
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      // Intentar obtener de profiles pero incluyendo datos de la tabla users si es posible
      final profile = await _db
          .from('profiles')
          .select('*, users!inner(name, avatar_url)')
          .eq('id', userId)
          .maybeSingle();
      
      if (profile != null && profile['users'] != null) {
        // Aplanar el resultado para compatibilidad
        final users = profile['users'] as Map<String, dynamic>;
        profile['name'] = users['name'];
        profile['avatar_url'] = users['avatar_url'];
      }
      
      return profile;
    } catch (e) {
      debugPrint('WPN_DEBUG: Error fetching joined profile: $e');
      // Fallback simple si el join falla por alguna razón de esquema
      final fallback = await _db.from('profiles').select('*').eq('id', userId).maybeSingle();
      return fallback;
    }
  }

  int calculateTargetCalories(UserProfile profile) {
    // Mifflin-St Jeor (US Imperial System):
    // RMR = 4.54 * weight(lb) + 15.88 * height(inches) - 4.92 * age + 5
    // profile.height is already stored as total inches
    double bmr = (4.54 * profile.weight) + (15.88 * profile.height) - (4.92 * profile.age) + 5;

    double multiplier = switch (profile.activityLevel) {
      'High' => 1.725,
      'Medium' => 1.55,
      _ => 1.2, // "Low" or default
    };

    double adjustment = switch (profile.goal) {
      'Weight Loss' => -500.0,
      'Muscle Gain' => 300.0,
      _ => 0.0, // Maintenance
    };

    return ((bmr * multiplier) + adjustment).round().clamp(1300, 4500);
  }
  /// Elimina permanentemente la cuenta del usuario y todos sus datos asociados.
  Future<void> deleteAccount(String userId) async {
    try {
      // Eliminar de las tablas en orden para manejar posibles FK si existen
      await _db.from('settings').delete().eq('id', userId);
      await _db.from('profiles').delete().eq('id', userId);
      await _db.from('users').delete().eq('id', userId);
      
      // Intentar cerrar sesión
      await Supabase.instance.client.auth.signOut();
    } catch (e) {
      debugPrint('WPN_DEBUG: Error deleting account: $e');
      rethrow;
    }
  }
}
