import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/models/user_profile.dart';
import '../../../../shared/services/local_storage_service.dart';

class AuthState {
  final bool isAuthenticated;
  final bool hasCompletedQuestionnaire;
  final UserProfile? user;

  AuthState({
    this.isAuthenticated = false,
    this.hasCompletedQuestionnaire = false,
    this.user,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? hasCompletedQuestionnaire,
    UserProfile? user,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      hasCompletedQuestionnaire:
          hasCompletedQuestionnaire ?? this.hasCompletedQuestionnaire,
      user: user ?? this.user,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final Ref ref;

  AuthNotifier(this.ref) : super(AuthState()) {
    _init();
  }

  Future<void> _init() async {
  final storage = ref.read(localStorageProvider);
  final user = await storage.getUserProfile();

  if (user != null) {
    state = state.copyWith(
      isAuthenticated: true,
      hasCompletedQuestionnaire: true, // 🔥 SOLUCIÓN
      user: user,
    );
  }
}

  // 🔥 LOGIN SIMULADO (COMO TENÍAS)
 Future<void> loginWithGoogle() async {
  final storage = ref.read(localStorageProvider);

  final existingUser = await storage.getUserProfile();

  if (existingUser != null) {
    // 🔥 ya hay usuario → entra directo
    state = state.copyWith(
      isAuthenticated: true,
      hasCompletedQuestionnaire: true,
      user: existingUser,
    );
  } else {
    // 🔥 NO hay usuario → solo autenticado, pero sin datos
    state = state.copyWith(
      isAuthenticated: true,
      hasCompletedQuestionnaire: false,
      user: null,
    );
  }
}

  Future<void> completeQuestionnaire(UserProfile updatedProfile) async {
    final storage = ref.read(localStorageProvider);

    await storage.saveUserProfile(updatedProfile);
    await storage.saveUserProfile(updatedProfile);

state = state.copyWith(
  hasCompletedQuestionnaire: true,
  user: updatedProfile,
);

    state = state.copyWith(
      hasCompletedQuestionnaire: true,
      user: updatedProfile,
    );
  }

  Future<void> signOut() async {
    final storage = ref.read(localStorageProvider);
    await storage.clearAll();
    state = AuthState();
  }
}

final authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});