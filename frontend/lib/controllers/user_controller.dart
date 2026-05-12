import 'package:pfe_app/models/user_model.dart';
import 'package:pfe_app/services/api_service.dart';
import 'dart:convert';

class UserController { //controller mta3 user li fih les fonctions mta3 getAllUsers, deleteUser, createUser, w updateUser bech nesta3milhom fi les screens mta3 user
  static final UserController instance = UserController._();
  UserController._();

  Future<List<UserModel>> getAllUsers() async { //fonction mta3 getAllUsers, tasta3mil ApiService bech taamel get request lel endpoint /users w traja3 liste mta3 UserModel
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

  Future<bool> deleteUser(int id) async { //fonction mta3 deleteUser, tasta3mil ApiService bech taamel delete request lel endpoint /users/{id} w traja3 true ki ykoun user mas7ou w false ki ykoun fashl
    try {
      final response = await ApiService.delete('/users/$id');
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting user: $e');
      return false;
    }
  }

  Future<bool> createUser(Map<String, dynamic> data) async { //fonction mta3 createUser, tasta3mil ApiService bech taamel post request lel endpoint /users w traja3 true ki ykoun user m3ayen w false ki ykoun fashl
    try {
      // Mocking for now as typical user creation might go through auth or admin specific endpoint
      final response = await ApiService.post('/users', data);
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateUser(int id, Map<String, dynamic> data) async { //fonction mta3 updateUser, tasta3mil ApiService bech taamel put request lel endpoint /users/{id} w traja3 true ki ykoun user m3ayen w false ki ykoun fashl
    try {
      final response = await ApiService.put('/users/$id', data);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
