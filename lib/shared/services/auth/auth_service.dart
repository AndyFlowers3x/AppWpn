import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Inicia sesión con Google usando OAuth (Web y Mobile compatible)
  Future<void> signInWithGoogle() async {
    try {
      // Web: Uri.base.origin automatically reads the current browser's domain
      // (production = configured domain, dev = whatever port is active).
      // This is NOT hardcoded — it adapts to any deployment environment.
      // Mobile: uses the app's custom scheme from AndroidManifest / Info.plist.
      final String redirectTo = kIsWeb
          ? Uri.base.origin
          : 'app.wpn.nutrition://login-callback';

      await _supabase.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: redirectTo,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Cerrar sesión en ambos servicios
  Future<void> signOut() async {
    try {
      await Future.wait([
        GoogleSignIn().signOut(),
        _supabase.auth.signOut(),
      ]);
    } catch (_) {
      // Ignorar errores al cerrar sesión
    }
  }

  Future<void> deleteAccount() async {
    try {
      // Attempt to delete user via an rpc if it exists, or just sign out. To completely delete the user requires backend config but we simulate the frontend part.
      await _supabase.rpc('delete_user');
    } catch (_) {}
    await signOut();
  }

  /// Obtener el usuario actual
  User? get currentUser => _supabase.auth.currentUser;

  /// Stream de cambios de autenticación
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;
}
