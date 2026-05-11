import 'package:pfe_app/services/auth_service.dart';

class AuthController {
  AuthController._();
  static final AuthController instance = AuthController._();

  Future<Map<String, dynamic>> login(String email, String password) async {
    return await AuthService.login(email, password);
  }

  Future<void> logout() async {
    await AuthService.logout();
  }

  Future<bool> register(Map<String, dynamic> userData) async {
    return await AuthService.register(
      userData['name'] ?? userData['nom'],
      userData['email'],
      userData['password'],
    );
  }

  Future<bool> forgotPassword(String email) async {
    return await AuthService.forgotPassword(email);
  }
}
