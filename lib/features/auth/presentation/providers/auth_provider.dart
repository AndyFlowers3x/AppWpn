import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../shared/models/user_profile.dart';
import '../../../../shared/models/nutrition_goals.dart';
import '../../../../shared/providers/auth_service_provider.dart';
import '../../../../shared/services/user_database_service.dart';
import '../../../../shared/services/local_storage_service.dart';
import '../../../../shared/services/nutrition/nutrition_providers.dart';

// ============================================
// STATE
// ============================================
class AuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final bool hasCompletedQuestionnaire; // false → mostrar cuestionario
  final UserProfile? user;

  AuthState({
    this.isAuthenticated = false,
    this.isLoading = false,
    this.hasCompletedQuestionnaire = false,
    this.user,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    bool? hasCompletedQuestionnaire,
    UserProfile? user,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      hasCompletedQuestionnaire:
          hasCompletedQuestionnaire ?? this.hasCompletedQuestionnaire,
      user: user ?? this.user,
    );
  }
}

// ============================================
// NOTIFIER
// ============================================
class AuthNotifier extends StateNotifier<AuthState> {
  final Ref ref;
  final UserDatabaseService _userDb = UserDatabaseService();

  AuthNotifier(this.ref) : super(AuthState()) {
    Future.microtask(() => _init());
  }

  void _init() {
    final authService = ref.read(authServiceProvider);

    // Escuchar cambios de sesión en tiempo real
    authService.authStateChanges.listen((data) async {
      final sbUser = data.session?.user;
      debugPrint('WPN_DEBUG: Auth state changed. User: ${sbUser?.id}');
      if (sbUser != null) {
        await _handleAuthenticatedUser(sbUser);
      } else {
        state = AuthState(); // Logout → reset
      }
    });

    // Carga inicial (sesión persistida)
    final current = authService.currentUser;
    if (current != null) {
      _handleAuthenticatedUser(current);
    }
  }

  /// Lógica central: detecta nuevo vs existente y configura estado
   Future<void> _handleAuthenticatedUser(User sbUser) async {
    state = state.copyWith(isLoading: true);
    // Construir perfil base desde los metadatos de Google
    final baseProfile = UserProfile(
      id: sbUser.id,
      email: sbUser.email ?? '',
      name: sbUser.userMetadata?['full_name'] ??
          sbUser.userMetadata?['name'] ??
          'User',
      photoPath: sbUser.userMetadata?['avatar_url'],
    );

    // 1. Verificar si es usuario nuevo via Supabase DB y Caché Local
    final localProfile = await ref.read(localStorageProvider(sbUser.id)).getUserProfile();
    final isNewDb = await _userDb.isNewUser(sbUser.id);
    final isNew = isNewDb && (localProfile == null);
    
    debugPrint('WPN_DEBUG: isNewUser check for ${sbUser.id}: DB=$isNewDb, Local=${localProfile == null}, Result=$isNew');

    if (!isNew) {
      debugPrint('WPN_DEBUG: Existing user detected. Loading profile...');
      // Usuario existente → intentar cargar desde Supabase primero
      UserProfile? savedProfile;

      try {
        // Authoritative source: Supabase profiles table
        debugPrint('WPN_DEBUG: Fetching dbData...');
        final dbData = await _userDb.getUserProfile(sbUser.id);
        debugPrint('WPN_DEBUG: dbData fetched: \${dbData != null}');
        if (dbData != null) {
          savedProfile = UserProfile(
            id: sbUser.id,
            email: sbUser.email ?? '',
            name: sbUser.userMetadata?['full_name'] ??
                sbUser.userMetadata?['name'] ??
                dbData['name'] as String? ??
                'User',
            photoPath: sbUser.userMetadata?['avatar_url'] ??
                dbData['avatar_url'] as String?,
            age: (dbData['age'] as num?)?.toInt() ?? 0,
            // Weight stored internally as lb, display as lb
            weight: (dbData['weight'] as num?)?.toDouble() ?? 0.0,
            height: (dbData['height'] as num?)?.toDouble() ?? 0.0,
            activityLevel:
                dbData['activity_level'] as String? ?? 'Medium',
            goal: dbData['goal'] as String? ?? 'Maintenance',
            dietaryPreferences: _parsePref(dbData['dietary_preferences']),
          );
          debugPrint('WPN_DEBUG: Syncing to local storage...');
          await ref.read(localStorageProvider(sbUser.id)).saveUserProfile(savedProfile);
          debugPrint('WPN_DEBUG: Local storage sync complete.');
        }
      } catch (e) {
        debugPrint('WPN_DEBUG: Error loading from Supabase: $e');
        // Supabase unavailable → fall back to local cache
        debugPrint('WPN_DEBUG: Falling back to local cache...');
        savedProfile = await ref.read(localStorageProvider(sbUser.id)).getUserProfile();
      }
      debugPrint('WPN_DEBUG: Setting AuthState to authenticated...');

      state = AuthState(
        isAuthenticated: true,
        hasCompletedQuestionnaire: true,
        user: savedProfile ?? baseProfile,
        isLoading: false,
      );
    } else {
      // Usuario nuevo → mostrar cuestionario
      state = AuthState(
        isAuthenticated: true,
        hasCompletedQuestionnaire: false, // 🔥 Fuerza cuestionario
        user: baseProfile,
        isLoading: false,
      );
    }
  }

  /// Parse dietary_preferences desde Supabase (puede venir como List o String)
  static List<String> _parsePref(dynamic raw) {
    if (raw == null) return [];
    if (raw is List) return raw.map((e) => e.toString()).toList();
    if (raw is String && raw.isNotEmpty) return [raw];
    return [];
  }

  Future<void> loginWithGoogle() async {
    state = state.copyWith(isLoading: true);
    try {
      await ref.read(authServiceProvider).signInWithGoogle();
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  /// Llamado al terminar el cuestionario — guarda en Supabase Y local
  Future<void> completeQuestionnaire(UserProfile updatedProfile) async {
    try {
      // 1. Guardar en Supabase
      await _userDb.saveUserProfile(updatedProfile);

      // 2. Guardar en local (caché offline)
      await ref.read(localStorageProvider(updatedProfile.id)).saveUserProfile(updatedProfile);

      // 3. Update Nutrition Goals so it reflects instantly in the app
      final targetCals = _userDb.calculateTargetCalories(updatedProfile);
      final calcService = ref.read(nutritionCalculationServiceProvider);
      final macros = calcService.getMacroDistribution(updatedProfile.goal);
      final grams = calcService.calculateMacrosInGrams(targetCals, macros);
      
      final newGoals = NutritionGoals(
        dailyCalories: targetCals,
        proteinGrams: grams['protein']!,
        carbsGrams: grams['carbs']!,
        fatGrams: grams['fat']!,
        targetMealsPerDay: 4,
        waterGlassesPerDay: 8,
      );
      await ref.read(nutritionGoalsProvider.notifier).setGoals(newGoals);

      // 4. Actualizar estado → ya no mostrar cuestionario
      state = state.copyWith(
        user: updatedProfile,
        hasCompletedQuestionnaire: true,
      );
    } catch (e) {
      debugPrint('WPN_DEBUG: Error saving questionnaire: $e');
      // Si falla Supabase, al menos guardar localmente
      await ref.read(localStorageProvider(updatedProfile.id)).saveUserProfile(updatedProfile);
      state = state.copyWith(
        user: updatedProfile,
        hasCompletedQuestionnaire: true,
      );
    }
  }

  Future<void> signOut() async {
    await ref.read(authServiceProvider).signOut();
    state = AuthState();
  }

  Future<void> deleteAccount() async {
    state = state.copyWith(isLoading: true);
    try {
      final authService = ref.read(authServiceProvider);
      final userId = state.user?.id ?? 'guest';

      // 1. Delete from Supabase (profiles, users, settings tables)
      await _userDb.deleteAccount(userId);

      // 2. Clear Nutrition Repository (Hive boxes: goals, dailyData, history)
      final repo = ref.read(nutritionRepositoryProvider);
      if (repo.isInitialized) {
        await repo.clearAll();
      }

      // 3. Clear SharedPreferences (Profile, Weekly Summary, Streak)
      await ref.read(localStorageProvider(userId)).clearAll();

      // 4. Final Sign out (Google/Supabase)
      await authService.deleteAccount();

      state = AuthState();
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }
}

// ============================================
// PROVIDER
// ============================================
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});