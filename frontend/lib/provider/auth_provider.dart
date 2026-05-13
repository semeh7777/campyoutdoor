import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  UserModel? _user;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get error => _error;

  AuthProvider() {
    _loadUser();
  }

  Future<void> _loadUser() async {
    _isLoading = true;
    notifyListeners();

    final isLoggedIn = await AuthService.isLoggedIn();
    if (isLoggedIn) {
      final userData = await AuthService.getCurrentUser();
      if (userData['id'] != null) {
        _user = UserModel(
          id: int.parse(userData['id'].toString()),
          name: userData['nom'] ?? userData['name'] ?? 'Utilisateur',
          email: userData['email'] ?? '',
          role: userData['role'] ?? '',
          siteId: userData['site_id'] != null ? int.parse(userData['site_id'].toString()) : null,
          sortieId: userData['sortie_id'] != null ? int.parse(userData['sortie_id'].toString()) : null,
        );
        _isAuthenticated = true;
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await AuthService.login(email, password);
    if (result['success']) {
      await _loadUser();
    } else {
      _error = result['message'];
    }

    _isLoading = false;
    notifyListeners();
    return result;
  }

  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final success = await AuthService.register(name, email, password);
    if (!success) {
      _error = "L'inscription a échoué. Veuillez vérifier vos informations.";
    }

    _isLoading = false;
    notifyListeners();
    return success;
  }

  Future<void> logout() async {
    await AuthService.logout();
    _user = null;
    _isAuthenticated = false;
    notifyListeners();
  }

  Future<bool> forgotPassword(String email) async {
    _isLoading = true;
    notifyListeners();
    final success = await AuthService.forgotPassword(email);
    _isLoading = false;
    notifyListeners();
    return success;
  }
}
