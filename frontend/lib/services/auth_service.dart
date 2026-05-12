import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

class AuthService { //service mta3 authentication li fih les fonctions mta3 login, register, logout, getCurrentUser, isLoggedIn, w forgotPassword bech nesta3milhom fi les screens mta3 login, register, w profile. Fiha zeda stockage mta3 token w informations mta3 user fi shared_preferences bech nesta3milhom fi les requetes lel api w fi les screens bech n'affichiw informations mta3 user.
  static Future<Map<String, dynamic>> login(String email, String password) async { //fonction mta3 login, tasta3mil ApiService bech taamel login w traja3 response mta3ha
    try {
      final response = await ApiService.post('/auth/login', {
        'email': email,
        'password': password,
      });

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        // Stockage des informations de l'utilisateur et du token dans SharedPreferences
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

  static Future<bool> register(String name, String email, String password) async { //fonction mta3 register, tasta3mil ApiService bech taamel register w traja3 true ki ykoun register naja7 w false ki ykoun fashl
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

  static Future<void> logout() async { //fonction mta3 logout, tasta3mil ApiService bech taamel logout w tmas7 token w user
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_id');
    await prefs.remove('user_name');
    await prefs.remove('user_email');
    await prefs.remove('user_role');
    await prefs.remove('assigned_site_id');
    await prefs.remove('assigned_sortie_id');
  }

  static Future<Map<String, String?>> getCurrentUser() async { //fonction mta3 getCurrentUser, tasta3mil SharedPreferences bech traja3 informations mta3 user li mawjoudin fiha (id, name, email, role, site_id, sortie_id) w traja3hom fi map. Ki ykoun fama erreur wala mawjoudch user, traja3 map fer4a.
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

  static Future<bool> isLoggedIn() async { //fonction mta3 isLoggedIn, tasta3mil SharedPreferences bech tchecki ken fama token mta3 authentication w traja3 true ki ykoun mawjouda w false ki ykoun mawjoudch
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('auth_token');
  }

  static Future<bool> forgotPassword(String email) async { //fonction mta3 forgot password, tasta3mil ApiService bech taamel forgot password w traja3 true ki ykoun email envoyé w false ki ykoun fashl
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
