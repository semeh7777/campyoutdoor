import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

class AuthService {
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await ApiService.post('/auth/login', {
        'email': email,
        'password': password,
      });

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        
        await prefs.setString('auth_token', data['token']);
        await prefs.setString('user_id', data['user']['id'].toString());
        await prefs.setString('user_name', data['user']['nom']);
        await prefs.setString('user_email', data['user']['email']);
        await prefs.setString('user_role', data['user']['role']);
        
        if (data['user']['site_id'] != null) {
          await prefs.setString('assigned_site_id', data['user']['site_id'].toString());
        } else {
          await prefs.remove('assigned_site_id');
        }
        
        if (data['user']['sortie_id'] != null) {
          await prefs.setString('assigned_sortie_id', data['user']['sortie_id'].toString());
        } else {
          await prefs.remove('assigned_sortie_id');
        }
        
        return {'success': true};
      }
      return {'success': false, 'message': data['message'] ?? "Email ou mot de passe invalide"};
    } catch (e) {
      print('Login error: $e');
      return {'success': false, 'message': "Impossible de se connecter au serveur"};
    }
  }

  static Future<bool> register(String name, String email, String password) async {
    try {
      final response = await ApiService.post('/auth/register', {
        'nom': name,
        'email': email,
        'password': password,
      });

      if (response.statusCode == 201) {
        return true;
      }
      return false;
    } catch (e) {
      print('Register error: $e');
      return false;
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_id');
    await prefs.remove('user_name');
    await prefs.remove('user_email');
    await prefs.remove('user_role');
    await prefs.remove('assigned_site_id');
    await prefs.remove('assigned_sortie_id');
  }

  static Future<Map<String, String?>> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'id': prefs.getString('user_id'),
      'name': prefs.getString('user_name'),
      'email': prefs.getString('user_email'),
      'role': prefs.getString('user_role'),
      'site_id': prefs.getString('assigned_site_id'),
      'sortie_id': prefs.getString('assigned_sortie_id'),
    };
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('auth_token');
  }

  static Future<bool> forgotPassword(String email) async {
    try {
      final response = await ApiService.post('/auth/forgot-password', {
        'email': email,
      });
      return response.statusCode == 200;
    } catch (e) {
      print('Forgot password error: $e');
      return false;
    }
  }
}
