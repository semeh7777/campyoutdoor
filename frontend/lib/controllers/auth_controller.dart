import 'package:pfe_app/services/auth_service.dart';

/// Contrôleur d'authentification.
/// Encapsule la logique métier d'auth (login, register, logout).
class AuthController {
  AuthController._();

  // ─── Singleton ────────────────────────────────────────────────────────────
  static final AuthController instance = AuthController._();

  // ─── Login ────────────────────────────────────────────────────────────────

  /// Connecte l'utilisateur. Retourne true si succès.
  Future<bool> login(String email, String password) async {
    if (email.trim().isEmpty || password.isEmpty) return false;
    return await AuthService.login(email.trim(), password);
  }

  // ─── Register ─────────────────────────────────────────────────────────────

  /// Inscrit un nouvel utilisateur. Retourne true si succès.
  Future<bool> register(String name, String email, String password) async {
    if (name.trim().isEmpty || email.trim().isEmpty || password.isEmpty) {
      return false;
    }
    return await AuthService.register(name.trim(), email.trim(), password);
  }

  // ─── Logout ───────────────────────────────────────────────────────────────

  /// Déconnecte l'utilisateur courant.
  Future<void> logout() async {
    await AuthService.logout();
  }

  // ─── Current User ─────────────────────────────────────────────────────────

  /// Retourne les infos de l'utilisateur courant depuis SharedPreferences.
  Future<Map<String, String?>> getCurrentUser() async {
    return await AuthService.getCurrentUser();
  }

  /// Vérifie si l'utilisateur est connecté.
  Future<bool> isLoggedIn() async {
    return await AuthService.isLoggedIn();
  }

  // ─── Forgot Password ──────────────────────────────────────────────────────

  /// Envoie un email de réinitialisation de mot de passe.
  Future<bool> forgotPassword(String email) async {
    if (email.trim().isEmpty) return false;
    return await AuthService.forgotPassword(email.trim());
  }
}
