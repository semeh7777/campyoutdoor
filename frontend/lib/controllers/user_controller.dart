import 'package:pfe_app/models/user_model.dart';
import 'package:pfe_app/services/api_service.dart';
import 'dart:convert';

class UserController {
  static final UserController instance = UserController._();
  UserController._();

  Future<List<UserModel>> getAllUsers() async {
    try {
      final response = await ApiService.get('/users');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => UserModel.fromJson(json)).toList();
      }
    } catch (e) {
      print('Error fetching users: $e');
    }
    return [];
  }

  Future<bool> deleteUser(int id) async {
    try {
      final response = await ApiService.delete('/users/$id');
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting user: $e');
      return false;
    }
  }

  Future<bool> createUser(Map<String, dynamic> data) async {
    try {
      // Mocking for now as typical user creation might go through auth or admin specific endpoint
      final response = await ApiService.post('/users', data);
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateUser(int id, Map<String, dynamic> data) async {
    try {
      final response = await ApiService.put('/users/$id', data);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
