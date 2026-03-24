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
      hasCompletedQuestionnaire: hasCompletedQuestionnaire ?? this.hasCompletedQuestionnaire,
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
        hasCompletedQuestionnaire: !storage.isFirstTime(),
        user: user,
      );
    }
  }

  Future<void> loginWithGoogle() async {
    // Mock Google Sign In
    await Future.delayed(const Duration(seconds: 1));
    
    final mockUser = UserProfile(
      id: '12345',
      name: 'Test User',
      email: 'test@example.com',
    );
    
    final storage = ref.read(localStorageProvider);
    await storage.saveUserProfile(mockUser);
    
    state = state.copyWith(
      isAuthenticated: true,
      hasCompletedQuestionnaire: !storage.isFirstTime(),
      user: mockUser,
    );
  }

  Future<void> completeQuestionnaire(UserProfile updatedProfile) async {
    final storage = ref.read(localStorageProvider);
    await storage.saveUserProfile(updatedProfile);
    await storage.setFirstTimeCompleted();
    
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

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});
